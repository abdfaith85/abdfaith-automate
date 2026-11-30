/// نماذج القوالب — مطابقة لبنية `src/types.ts` في خادم Node.js.
/// Template models — mirror the `src/types.ts` shapes of the Node.js server.
/// Original code; no code copied from any other project.

/// أسماء التكاملات الخمسة.
/// The five integration names.
enum IntegrationName {
  whatsapp,
  telegram,
  sheets,
  gmail,
  stripe;

  static IntegrationName fromId(String id) {
    return IntegrationName.values.firstWhere(
      (v) => v.name == id,
      orElse: () => IntegrationName.whatsapp,
    );
  }
}

/// خطوة واحدة داخل قالب.
class TemplateStep {
  const TemplateStep({
    required this.id,
    required this.integration,
    required this.action,
    required this.labelAr,
    required this.labelEn,
    this.messageAr,
    this.messageEn,
    this.subjectAr,
    this.subjectEn,
    this.params,
  });

  factory TemplateStep.fromJson(Map<String, dynamic> json) {
    return TemplateStep(
      id: json['id'] as String? ?? '',
      integration:
          IntegrationName.fromId(json['integration'] as String? ?? ''),
      action: json['action'] as String? ?? '',
      labelAr: json['label_ar'] as String? ?? '',
      labelEn: json['label_en'] as String? ?? '',
      messageAr: json['message_ar'] as String?,
      messageEn: json['message_en'] as String?,
      subjectAr: json['subject_ar'] as String?,
      subjectEn: json['subject_en'] as String?,
      params: json['params'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'integration': integration.name,
        'action': action,
        'label_ar': labelAr,
        'label_en': labelEn,
        if (messageAr != null) 'message_ar': messageAr,
        if (messageEn != null) 'message_en': messageEn,
        if (subjectAr != null) 'subject_ar': subjectAr,
        if (subjectEn != null) 'subject_en': subjectEn,
        if (params != null) 'params': params,
      };

  String label(bool arabic) => arabic ? labelAr : labelEn;

  final String id;
  final IntegrationName integration;
  final String action;
  final String labelAr;
  final String labelEn;
  final String? messageAr;
  final String? messageEn;
  final String? subjectAr;
  final String? subjectEn;
  final Map<String, dynamic>? params;
}

/// مُحفِّز القالب (ما الذي يبدأ التشغيل؟).
class TemplateTrigger {
  const TemplateTrigger({
    required this.type,
    required this.descriptionAr,
    required this.descriptionEn,
    this.schedule,
  });

  factory TemplateTrigger.fromJson(Map<String, dynamic> json) {
    return TemplateTrigger(
      type: json['type'] as String? ?? '',
      descriptionAr: json['description_ar'] as String? ?? '',
      descriptionEn: json['description_en'] as String? ?? '',
      schedule: json['schedule'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
        if (schedule != null) 'schedule': schedule,
      };

  String description(bool arabic) =>
      arabic ? descriptionAr : descriptionEn;

  final String type;
  final String descriptionAr;
  final String descriptionEn;
  final String? schedule;
}

/// قالب أتمتة كامل: مُحفِّز واحد + خطوات مرتبة.
class AutomationTemplate {
  const AutomationTemplate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.category,
    required this.integrations,
    required this.trigger,
    required this.steps,
  });

  factory AutomationTemplate.fromJson(Map<String, dynamic> json) {
    return AutomationTemplate(
      id: json['id'] as String? ?? '',
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      descriptionAr: json['description_ar'] as String? ?? '',
      descriptionEn: json['description_en'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      integrations: (json['integrations'] as List<dynamic>? ?? const [])
          .map((e) => IntegrationName.fromId(e as String))
          .toList(),
      trigger: TemplateTrigger.fromJson(
        json['trigger'] as Map<String, dynamic>? ?? const {},
      ),
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((e) => TemplateStep.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_ar': nameAr,
        'name_en': nameEn,
        'description_ar': descriptionAr,
        'description_en': descriptionEn,
        'category': category,
        'integrations': integrations.map((e) => e.name).toList(),
        'trigger': trigger.toJson(),
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  String name(bool arabic) => arabic ? nameAr : nameEn;
  String description(bool arabic) =>
      arabic ? descriptionAr : descriptionEn;

  /// الحقول التي يملؤها المستخدم عند التشغيل، مستنتجة من الخطوات.
  /// Input fields for a run, derived from the template's steps.
  List<String> get inputFields {
    final fields = <String>{};
    for (final step in steps) {
      switch (step.integration) {
        case IntegrationName.whatsapp:
          fields.add('phone');
          fields.add('name');
          break;
        case IntegrationName.gmail:
          fields.add('email');
          break;
        case IntegrationName.stripe:
          fields.add('amount');
          fields.add('invoiceId');
          break;
        case IntegrationName.sheets:
          fields.add('name');
          break;
        case IntegrationName.telegram:
          break;
      }
    }
    return fields.toList();
  }

  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final String category;
  final List<IntegrationName> integrations;
  final TemplateTrigger trigger;
  final List<TemplateStep> steps;
}

/// نتيجة خطوة واحدة بعد التشغيل (مطابقة لـ StepResult في الخادم).
class StepResult {
  const StepResult({
    required this.stepId,
    required this.integration,
    required this.action,
    required this.ok,
    required this.message,
  });

  factory StepResult.fromJson(Map<String, dynamic> json) {
    return StepResult(
      stepId: json['stepId'] as String? ?? '',
      integration:
          IntegrationName.fromId(json['integration'] as String? ?? ''),
      action: json['action'] as String? ?? '',
      ok: json['ok'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'stepId': stepId,
        'integration': integration.name,
        'action': action,
        'ok': ok,
        'message': message,
      };

  final String stepId;
  final IntegrationName integration;
  final String action;
  final bool ok;
  final String message;
}

/// نتيجة تشغيل قالب كامل (مطابقة لـ RunResult في الخادم).
class RunResult {
  const RunResult({
    required this.templateId,
    required this.ok,
    required this.dryRun,
    required this.lang,
    required this.steps,
    required this.startedAt,
    required this.finishedAt,
    this.error,
  });

  factory RunResult.fromJson(Map<String, dynamic> json) {
    return RunResult(
      templateId: json['templateId'] as String? ?? '',
      ok: json['ok'] as bool? ?? false,
      dryRun: json['dryRun'] as bool? ?? false,
      lang: json['lang'] as String? ?? 'ar',
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .map((e) => StepResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      startedAt: json['startedAt'] as String? ?? '',
      finishedAt: json['finishedAt'] as String? ?? '',
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'templateId': templateId,
        'ok': ok,
        'dryRun': dryRun,
        'lang': lang,
        'steps': steps.map((s) => s.toJson()).toList(),
        'startedAt': startedAt,
        'finishedAt': finishedAt,
        if (error != null) 'error': error,
      };

  final String templateId;
  final bool ok;
  final bool dryRun;
  final String lang;
  final List<StepResult> steps;
  final String startedAt;
  final String finishedAt;
  final String? error;
}

