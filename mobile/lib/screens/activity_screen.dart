/// شاشة النشاط: سجل التشغيل المحفوظ محلياً على الجهاز.
/// Activity screen: run history stored locally on the device.
/// Original code.
library;

import 'package:flutter/material.dart';

import '../models/run_log.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({
    super.key,
    required this.logs,
    required this.arabic,
    required this.onClearLogs,
  });

  final List<RunLog> logs;
  final bool arabic;
  final VoidCallback onClearLogs;

  String _formatTime(DateTime t) {
    final d = t.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    if (logs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            ar
                ? 'لا توجد عمليات تشغيل بعد.\nشغّل قالباً من شاشة القوالب وستظهر نتيجته هنا.'
                : 'No runs yet.\nRun a template from the Templates tab and its result will appear here.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(ar ? 'مسح السجل؟' : 'Clear history?'),
                  content: Text(ar
                      ? 'سيتم حذف كل سجل التشغيل المحفوظ على هذا الجهاز.'
                      : 'All run history stored on this device will be deleted.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(ar ? 'إلغاء' : 'Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(ar ? 'مسح' : 'Clear'),
                    ),
                  ],
                ),
              );
              if (ok == true) onClearLogs();
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(ar ? 'مسح السجل' : 'Clear history'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, i) {
              final log = logs[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: Icon(
                    log.ok ? Icons.check_circle : Icons.error,
                    color: log.ok ? Colors.green : Colors.red,
                  ),
                  title: Text(log.name(ar)),
                  subtitle: Text(
                    '${_formatTime(log.ranAt)} • ${log.successCount}/${log.stepCount} ${ar ? 'خطوات ناجحة' : 'steps ok'}'
                    '${log.dryRun ? (ar ? ' • تجريبي' : ' • dry-run') : ''}',
                  ),
                  trailing: log.error != null
                      ? const Icon(Icons.warning_amber, color: Colors.red)
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

