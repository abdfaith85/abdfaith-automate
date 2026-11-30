/// سجل تشغيل محفوظ محلياً على الجهاز (شاشة النشاط).
/// One locally stored run-history entry (Activity screen). Original code.

import 'automation_template.dart';

class RunLog {
  const RunLog({
    required this.id,
    required this.templateId,
    required this.templateNameAr,
    required this.templateNameEn,
    required this.ok,
    required this.dryRun,
    required this.ranAt,
    required this.stepCount,
    required this.successCount,
    this.error,
  });

  factory RunLog.fromResult(RunResult result, AutomationTemplate template) {
    return RunLog(
      id:
          '${result.templateId}-${result.startedAt}-${DateTime.now().millisecondsSinceEpoch}',
      templateId: result.templateId,
      templateNameAr: template.nameAr,
      templateNameEn: template.nameEn,
      ok: result.ok,
      dryRun: result.dryRun,
      ranAt: DateTime.tryParse(result.startedAt) ?? DateTime.now(),
      stepCount: result.steps.length,
      successCount: result.steps.where((s) => s.ok).length,
      error: result.error,
    );
  }

  factory RunLog.fromJson(Map<String, dynamic> json) {
    return RunLog(
      id: json['id'] as String? ?? '',
      templateId: json['templateId'] as String? ?? '',
      templateNameAr: json['templateNameAr'] as String? ?? '',
      templateNameEn: json['templateNameEn'] as String? ?? '',
      ok: json['ok'] as bool? ?? false,
      dryRun: json['dryRun'] as bool? ?? false,
      ranAt: DateTime.tryParse(json['ranAt'] as String? ?? '') ??
          DateTime.now(),
      stepCount: json['stepCount'] as int? ?? 0,
      successCount: json['successCount'] as int? ?? 0,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'templateNameAr': templateNameAr,
        'templateNameEn': templateNameEn,
        'ok': ok,
        'dryRun': dryRun,
        'ranAt': ranAt.toIso8601String(),
        'stepCount': stepCount,
        'successCount': successCount,
        if (error != null) 'error': error,
      };

  String name(bool arabic) => arabic ? templateNameAr : templateNameEn;

  final String id;
  final String templateId;
  final String templateNameAr;
  final String templateNameEn;
  final bool ok;
  final bool dryRun;
  final DateTime ranAt;
  final int stepCount;
  final int successCount;
  final String? error;
}

