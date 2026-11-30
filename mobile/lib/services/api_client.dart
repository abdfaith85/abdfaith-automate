/// عميل الاتصال بخادم الأتمتة + الوضع التجريبي المحلي.
/// Talks to the automation server; Demo Mode with local mock runs when no
/// server is configured. Original code.
///
/// عقد الخادم الحي (Server API contract — implement on the Node.js server):
///   GET  {baseUrl}/api/templates            -> AutomationTemplate[]
///   GET  {baseUrl}/api/integrations         -> Integration[]
///   POST {baseUrl}/api/run/{templateId}
///        body: {"data": {...}, "dryRun": true, "lang": "ar"}
///        -> RunResult
///   Header: Authorization: Bearer <apiKey> (when an API key is set).
///
/// ملاحظة: خادم Node.js الحالي (v0.1.0) يقدّم واجهة سطر أوامر فقط
/// (list / run) ولا يقدّم HTTP بعد — لذا يعمل التطبيق افتراضياً في
/// الوضع التجريبي حتى يُضاف هذا العقد إلى الخادم. انظر MOBILE.md.
/// Note: the current Node.js server (v0.1.0) is CLI-only and has no HTTP
/// API yet, so the app defaults to Demo Mode until this contract is added
/// to the server. See MOBILE.md.
///
/// لا مفاتيح مكتوبة في الكود أبداً: رابط الخادم والمفتاح يُدخلان في
/// الإعدادات ويُحفظ المفتاح في التخزين الآمن للجهاز.
/// No keys are hard-coded: the server URL and API key are entered in
/// Settings; the key is kept in the device secure storage.
library;

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/automation_template.dart';
import '../models/integration.dart';

class ApiClient {
  ApiClient({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  static const _baseUrlKey = 'server_base_url';
  static const _apiKeyKey = 'server_api_key';
  static const _demoModeKey = 'demo_mode';

  final http.Client _http;
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  String _baseUrl = '';
  String _apiKey = '';
  bool _demoMode = true;

  bool get isDemoMode => _demoMode || _baseUrl.isEmpty;
  String get baseUrl => _baseUrl;

  /// تحميل الإعدادات المحفوظة (يُستدعى مرة عند بدء التطبيق).
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = (prefs.getString(_baseUrlKey) ?? '').trim();
    _demoMode = prefs.getBool(_demoModeKey) ?? true;
    _apiKey = await _secure.read(key: _apiKeyKey) ?? '';
  }

  /// حفظ رابط الخادم والمفتاح. المفتاح يذهب للتخزين الآمن فقط.
  Future<void> saveSettings({
    required String baseUrl,
    required String apiKey,
    required bool demoMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    _demoMode = demoMode;
    await prefs.setString(_baseUrlKey, _baseUrl);
    await prefs.setBool(_demoModeKey, demoMode);
    if (apiKey.isEmpty) {
      await _secure.delete(key: _apiKeyKey);
      _apiKey = '';
    } else {
      await _secure.write(key: _apiKeyKey, value: apiKey);
      _apiKey = apiKey;
    }
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_apiKey.isNotEmpty) 'Authorization': 'Bearer $_apiKey',
      };

  /// القوالب العشرة — من الخادم إن كان متصلاً، وإلا من النسخة المحلية.
  Future<List<AutomationTemplate>> listTemplates() async {
    if (isDemoMode) return demoTemplates;
    final res = await _http
        .get(Uri.parse('$_baseUrl/api/templates'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('فشل تحميل القوالب (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list
        .map((e) => AutomationTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// التكاملات الخمسة وحالاتها.
  Future<List<Integration>> listIntegrations() async {
    if (isDemoMode) return Integration.builtinDemo();
    final res = await _http
        .get(Uri.parse('$_baseUrl/api/integrations'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('فشل تحميل التكاملات (${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list
        .map((e) => Integration.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// تشغيل قالب (حقيقي أو تجريبي dry-run).
  Future<RunResult> runTemplate(
    String templateId,
    Map<String, dynamic> data, {
    bool dryRun = false,
    String lang = 'ar',
  }) async {
    if (isDemoMode) return _mockRun(templateId, dryRun: dryRun, lang: lang);
    final res = await _http
        .post(
          Uri.parse('$_baseUrl/api/run/$templateId'),
          headers: _headers,
          body: jsonEncode({'data': data, 'dryRun': dryRun, 'lang': lang}),
        )
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      throw Exception('فشل التشغيل (${res.statusCode})');
    }
    return RunResult.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  /// تشغيل تجريبي محلي: نفس مسار الكود، يسجّل كل خطوة، ولا يرسل شيئاً.
  /// Local mock run: same code path, logs every step, sends nothing.
  Future<RunResult> _mockRun(
    String templateId, {
    required bool dryRun,
    required String lang,
  }) async {
    final template = demoTemplates.firstWhere(
      (t) => t.id == templateId,
      orElse: () => demoTemplates.first,
    );
    final started = DateTime.now();
    final steps = <StepResult>[];
    for (final step in template.steps) {
      // محاكاة زمن تنفيذ قصير لكل خطوة حتى يرى المستخدم التقدم.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      steps.add(StepResult(
        stepId: step.id,
        integration: step.integration,
        action: step.action,
        ok: true,
        message: dryRun
            ? 'تجريبي: لم يُرسل شيء — ${step.label(lang == 'ar')}'
            : 'تم (تجريبي): ${step.label(lang == 'ar')}',
      ));
    }
    final finished = DateTime.now();
    return RunResult(
      templateId: templateId,
      ok: true,
      dryRun: dryRun || true, // في الوضع التجريبي كل تشغيل تجريبي فعلياً
      lang: lang,
      steps: steps,
      startedAt: started.toIso8601String(),
      finishedAt: finished.toIso8601String(),
    );
  }

  /// القوالب العشرة — مطابقة لـ `src/templates/*.json` (الأسماء،
  /// المُحفِّزات، وترتيب الخطوات والتكاملات). للوضع التجريبي فقط.
  static final List<AutomationTemplate> demoTemplates = [
    _demoTemplate(
      id: 'lead-capture-whatsapp',
      nameAr: 'التقاط العملاء عبر واتساب',
      nameEn: 'Lead capture via WhatsApp',
      descAr: 'عندما يملأ عميل نموذجاً، أرسل له واتساب وسجّله في الجدول ونبّهك في تيليجرام.',
      descEn: 'When a customer fills a form, send them WhatsApp, log them in Sheets, and alert you on Telegram.',
      triggerAr: 'عند إرسال نموذج جديد (موقع، إعلان، أو رابط)',
      triggerEn: 'When a new form is submitted (website, ad, or link)',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'إرسال رسالة واتساب', 'Send WhatsApp message'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل العميل في الجدول', 'Log the lead in Sheets'),
        ('step-3', IntegrationName.telegram, 'send_message', 'تنبيه في تيليجرام', 'Alert on Telegram'),
      ],
    ),
    _demoTemplate(
      id: 'order-notification',
      nameAr: 'إشعار طلب جديد',
      nameEn: 'Order notification',
      descAr: 'عند إنشاء طلب جديد في المتجر، أبلغ العميل وسجّل الطلب وأرسل نسخة بالبريد.',
      descEn: 'When a new order is created, notify the customer, log the order, and email a copy.',
      triggerAr: 'عند إنشاء طلب جديد في المتجر',
      triggerEn: 'When a new order is created in the store',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'إرسال رسالة واتساب', 'Send WhatsApp message'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل الطلب في الجدول', 'Log the order in Sheets'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال بريد إلكتروني', 'Send an email'),
      ],
    ),
    _demoTemplate(
      id: 'invoice-reminder',
      nameAr: 'تذكير بفاتورة',
      nameEn: 'Invoice reminder',
      descAr: 'قبل استحقاق الفاتورة بثلاثة أيام، تحقق من حالتها وذكّر العميل عبر واتساب والبريد.',
      descEn: 'Three days before an invoice is due, check its status and remind the customer via WhatsApp and email.',
      triggerAr: 'قبل 3 أيام من استحقاق الفاتورة',
      triggerEn: '3 days before the invoice is due',
      steps: [
        ('step-1', IntegrationName.stripe, 'get_invoice_status', 'التحقق من حالة الفاتورة', 'Check invoice status'),
        ('step-2', IntegrationName.whatsapp, 'send_message', 'إرسال تذكير واتساب', 'Send WhatsApp reminder'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال تذكير بالبريد', 'Send email reminder'),
      ],
    ),
    _demoTemplate(
      id: 'social-post-scheduler',
      nameAr: 'جدولة منشورات اجتماعية',
      nameEn: 'Social post scheduler',
      descAr: 'في الوقت المجدول لكل منشور، أرسله إلى قناة تيليجرام وسجّله وأرسل نسخة بالبريد.',
      descEn: 'At each post’s scheduled time, send it to the Telegram channel, log it, and email a copy.',
      triggerAr: 'في الوقت المجدول لكل منشور',
      triggerEn: 'At each post’s scheduled time',
      steps: [
        ('step-1', IntegrationName.telegram, 'send_message', 'نشر المنشور في تيليجرام', 'Publish the post on Telegram'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل المنشور في الجدول', 'Log the post in Sheets'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال نسخة بالبريد', 'Email a copy'),
      ],
    ),
    _demoTemplate(
      id: 'welcome-message',
      nameAr: 'رسالة ترحيب',
      nameEn: 'Welcome message',
      descAr: 'عند تسجيل عميل جديد، رحّب به عبر واتساب وسجّله وأرسل نسخة إلى بريدك.',
      descEn: 'When a new customer signs up, welcome them on WhatsApp, log them, and email yourself a copy.',
      triggerAr: 'عند تسجيل عميل جديد',
      triggerEn: 'When a new customer signs up',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'إرسال رسالة ترحيب واتساب', 'Send WhatsApp welcome'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل العميل في الجدول', 'Log the customer in Sheets'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال نسخة بالبريد', 'Email a copy'),
      ],
    ),
    _demoTemplate(
      id: 'appointment-reminder',
      nameAr: 'تذكير بموعد',
      nameEn: 'Appointment reminder',
      descAr: 'قبل الموعد بـ 24 ساعة، ذكّر العميل عبر واتساب والبريد وسجّل التذكير.',
      descEn: '24 hours before an appointment, remind the customer via WhatsApp and email, and log the reminder.',
      triggerAr: 'قبل 24 ساعة من الموعد',
      triggerEn: '24 hours before the appointment',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'إرسال تذكير واتساب', 'Send WhatsApp reminder'),
        ('step-2', IntegrationName.gmail, 'send_email', 'إرسال تذكير بالبريد', 'Send email reminder'),
        ('step-3', IntegrationName.sheets, 'append_row', 'تسجيل التذكير في الجدول', 'Log the reminder in Sheets'),
      ],
    ),
    _demoTemplate(
      id: 'abandoned-cart',
      nameAr: 'سلة متروكة',
      nameEn: 'Abandoned cart',
      descAr: 'إذا ترك العميل سلة بلا إتمام بعد ساعة، ذكّره عبر واتساب وسجّل السلة ونبّهك.',
      descEn: 'If a customer leaves a cart unfinished for an hour, remind them on WhatsApp, log the cart, and alert you.',
      triggerAr: 'سلة بلا إتمام بعد ساعة واحدة',
      triggerEn: 'A cart left unfinished for one hour',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'إرسال تذكير واتساب', 'Send WhatsApp reminder'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل السلة في الجدول', 'Log the cart in Sheets'),
        ('step-3', IntegrationName.telegram, 'send_message', 'تنبيه في تيليجرام', 'Alert on Telegram'),
      ],
    ),
    _demoTemplate(
      id: 'review-request',
      nameAr: 'طلب تقييم',
      nameEn: 'Review request',
      descAr: 'عند اكتمال الطلب وتسليمه، اطلب من العميل تقييماً عبر واتساب وسجّل الطلب.',
      descEn: 'When an order is completed and delivered, ask the customer for a review on WhatsApp and log the order.',
      triggerAr: 'عند اكتمال الطلب وتسليمه',
      triggerEn: 'When an order is completed and delivered',
      steps: [
        ('step-1', IntegrationName.whatsapp, 'send_message', 'طلب التقييم عبر واتساب', 'Ask for a review on WhatsApp'),
        ('step-2', IntegrationName.sheets, 'append_row', 'تسجيل الطلب في الجدول', 'Log the order in Sheets'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال نسخة بالبريد', 'Email a copy'),
      ],
    ),
    _demoTemplate(
      id: 'daily-sales-report',
      nameAr: 'تقرير المبيعات اليومي',
      nameEn: 'Daily sales report',
      descAr: 'كل يوم الساعة 09:00، اجمع مدفوعات الأمس وأرسل التقرير عبر تيليجرام والبريد.',
      descEn: 'Every day at 09:00, collect yesterday’s payments and send the report via Telegram and email.',
      triggerAr: 'كل يوم الساعة 09:00',
      triggerEn: 'Every day at 09:00',
      steps: [
        ('step-1', IntegrationName.stripe, 'get_recent_payments', 'جمع المدفوعات الأخيرة', 'Collect recent payments'),
        ('step-2', IntegrationName.telegram, 'send_message', 'إرسال التقرير في تيليجرام', 'Send the report on Telegram'),
        ('step-3', IntegrationName.gmail, 'send_email', 'إرسال التقرير بالبريد', 'Email the report'),
      ],
    ),
    _demoTemplate(
      id: 'support-triage',
      nameAr: 'فرز رسائل الدعم',
      nameEn: 'Support triage',
      descAr: 'عند وصول رسالة دعم جديدة، سجّلها وحوّلها إلى تيليجرام وأرسل رداً أولياً عبر واتساب.',
      descEn: 'When a new support message arrives, log it, forward it to Telegram, and send a first reply on WhatsApp.',
      triggerAr: 'عند وصول رسالة دعم جديدة',
      triggerEn: 'When a new support message arrives',
      steps: [
        ('step-1', IntegrationName.sheets, 'append_row', 'تسجيل رسالة الدعم', 'Log the support message'),
        ('step-2', IntegrationName.telegram, 'send_message', 'تحويل الرسالة إلى تيليجرام', 'Forward to Telegram'),
        ('step-3', IntegrationName.whatsapp, 'send_message', 'إرسال رد أولي واتساب', 'Send a first WhatsApp reply'),
      ],
    ),
  ];

  static AutomationTemplate _demoTemplate({
    required String id,
    required String nameAr,
    required String nameEn,
    required String descAr,
    required String descEn,
    required String triggerAr,
    required String triggerEn,
    required List<(String, IntegrationName, String, String, String)> steps,
  }) {
    return AutomationTemplate(
      id: id,
      nameAr: nameAr,
      nameEn: nameEn,
      descriptionAr: descAr,
      descriptionEn: descEn,
      category: 'general',
      integrations: steps.map((s) => s.$2).toList(),
      trigger: TemplateTrigger(
        type: id,
        descriptionAr: triggerAr,
        descriptionEn: triggerEn,
      ),
      steps: steps
          .map((s) => TemplateStep(
                id: s.$1,
                integration: s.$2,
                action: s.$3,
                labelAr: s.$4,
                labelEn: s.$5,
              ))
          .toList(),
    );
  }
}

