/// نموذج التكامل الواحد من التكاملات الخمسة.
/// One of the five integrations. Original code.

import 'automation_template.dart';

/// حالة اتصال التكامل كما يبلّغ عنها الخادم (أو الوضع التجريبي).
enum IntegrationStatus {
  connected,
  notConnected,
  demo,
  unknown;

  String labelAr() {
    switch (this) {
      case IntegrationStatus.connected:
        return 'متصل';
      case IntegrationStatus.notConnected:
        return 'غير متصل';
      case IntegrationStatus.demo:
        return 'تجريبي';
      case IntegrationStatus.unknown:
        return 'غير معروف';
    }
  }

  String labelEn() {
    switch (this) {
      case IntegrationStatus.connected:
        return 'Connected';
      case IntegrationStatus.notConnected:
        return 'Not connected';
      case IntegrationStatus.demo:
        return 'Demo';
      case IntegrationStatus.unknown:
        return 'Unknown';
    }
  }
}

class Integration {
  const Integration({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.status,
    this.missingKeyHint,
  });

  factory Integration.fromJson(Map<String, dynamic> json) {
    return Integration(
      id: IntegrationName.fromId(json['id'] as String? ?? ''),
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      descriptionAr: json['description_ar'] as String? ?? '',
      descriptionEn: json['description_en'] as String? ?? '',
      status: switch (json['status'] as String? ?? 'unknown') {
        'connected' => IntegrationStatus.connected,
        'not_connected' => IntegrationStatus.notConnected,
        'demo' => IntegrationStatus.demo,
        _ => IntegrationStatus.unknown,
      },
      missingKeyHint: json['missingKeyHint'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id.name,
        'name_ar': nameAr,
        'name_en': nameEn,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
        'status': switch (status) {
          IntegrationStatus.connected => 'connected',
          IntegrationStatus.notConnected => 'not_connected',
          IntegrationStatus.demo => 'demo',
          IntegrationStatus.unknown => 'unknown',
        },
        if (missingKeyHint != null) 'missingKeyHint': missingKeyHint,
      };

  String name(bool arabic) => arabic ? nameAr : nameEn;
  String description(bool arabic) =>
      arabic ? descriptionAr : descriptionEn;

  /// القوالب العشرة كما هي معرّفة في `src/templates/*.json` — نفس
  /// الأسماء والمُحفِّزات والخطوات، لتظهر في الوضع التجريبي دون خادم.
  /// The five integrations, with the env key each one needs on the server.
  static List<Integration> builtinDemo() => const [
        Integration(
          id: IntegrationName.whatsapp,
          nameAr: 'واتساب',
          nameEn: 'WhatsApp',
          descriptionAr: 'إرسال رسائل واتساب للعملاء عبر WhatsApp Cloud API.',
          descriptionEn: 'Send WhatsApp messages to customers via the WhatsApp Cloud API.',
          status: IntegrationStatus.demo,
          missingKeyHint: 'WHATSAPP_TOKEN / WHATSAPP_PHONE_ID',
        ),
        Integration(
          id: IntegrationName.telegram,
          nameAr: 'تيليجرام',
          nameEn: 'Telegram',
          descriptionAr: 'إرسال رسائل وتنبيهات عبر بوت تيليجرام.',
          descriptionEn: 'Send messages and alerts via a Telegram bot.',
          status: IntegrationStatus.demo,
          missingKeyHint: 'TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID',
        ),
        Integration(
          id: IntegrationName.sheets,
          nameAr: 'جداول جوجل',
          nameEn: 'Google Sheets',
          descriptionAr: 'تسجيل بيانات العملاء والطلبات في جدول.',
          descriptionEn: 'Log customer and order data into a spreadsheet.',
          status: IntegrationStatus.demo,
          missingKeyHint: 'GOOGLE_SHEETS_ID / GOOGLE_SERVICE_ACCOUNT_JSON',
        ),
        Integration(
          id: IntegrationName.gmail,
          nameAr: 'جيميل',
          nameEn: 'Gmail',
          descriptionAr: 'إرسال رسائل بريد إلكتروني للعملاء أو لصاحب العمل.',
          descriptionEn: 'Send email to customers or to the business owner.',
          status: IntegrationStatus.demo,
          missingKeyHint: 'GMAIL_USER / GMAIL_APP_PASSWORD',
        ),
        Integration(
          id: IntegrationName.stripe,
          nameAr: 'سترايب',
          nameEn: 'Stripe',
          descriptionAr: 'قراءة المدفوعات وحالة الفواتير.',
          descriptionEn: 'Read payments and invoice status.',
          status: IntegrationStatus.demo,
          missingKeyHint: 'STRIPE_SECRET_KEY',
        ),
      ];

  final IntegrationName id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final IntegrationStatus status;

  /// اسم متغير البيئة الناقص على الخادم (يُعرض كتلميح فقط، لا قيمة سرية).
  /// The server env var this integration needs (hint only, never a secret).
  final String? missingKeyHint;
}

