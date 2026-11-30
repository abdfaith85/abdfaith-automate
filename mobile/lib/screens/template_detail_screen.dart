/// شاشة تفاصيل القالب: عرض الخطوات، إدخال بيانات التشغيل،
/// تشغيل حقيقي أو تجريبي (dry-run)، وعرض نتيجة كل خطوة.
/// Template detail: steps, run inputs, real run / dry-run, per-step results.
/// Original code.
library;

import 'package:flutter/material.dart';

import '../main.dart' show StepResultTile;
import '../models/automation_template.dart';
import '../models/run_log.dart';
import '../services/api_client.dart';

class TemplateDetailScreen extends StatefulWidget {
  const TemplateDetailScreen({
    super.key,
    required this.template,
    required this.api,
    required this.arabic,
    required this.onRunLogged,
  });

  final AutomationTemplate template;
  final ApiClient api;
  final bool arabic;
  final ValueChanged<RunLog> onRunLogged;

  @override
  State<TemplateDetailScreen> createState() => _TemplateDetailScreenState();
}

class _TemplateDetailScreenState extends State<TemplateDetailScreen> {
  final Map<String, TextEditingController> _controllers = {};
  RunResult? _lastResult;
  bool _running = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final field in widget.template.inputFields) {
      _controllers[field] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _fieldLabel(String field, bool ar) {
    return switch (field) {
      'name' => ar ? 'اسم العميل' : 'Customer name',
      'phone' => ar ? 'رقم الهاتف (مع رمز الدولة)' : 'Phone (with country code)',
      'email' => ar ? 'البريد الإلكتروني' : 'Email',
      'amount' => ar ? 'المبلغ' : 'Amount',
      'invoiceId' => ar ? 'رقم الفاتورة' : 'Invoice ID',
      _ => field,
    };
  }

  TextInputType _fieldKeyboard(String field) {
    return switch (field) {
      'phone' => TextInputType.phone,
      'email' => TextInputType.emailAddress,
      'amount' => TextInputType.number,
      _ => TextInputType.text,
    };
  }

  Future<void> _run(bool dryRun) async {
    final ar = widget.arabic;
    setState(() {
      _running = true;
      _error = null;
      _lastResult = null;
    });
    try {
      final data = <String, dynamic>{
        for (final e in _controllers.entries) e.key: e.value.text.trim(),
      };
      final result = await widget.api.runTemplate(
        widget.template.id,
        data,
        dryRun: dryRun,
        lang: ar ? 'ar' : 'en',
      );
      widget.onRunLogged(RunLog.fromResult(result, widget.template));
      if (mounted) setState(() => _lastResult = result);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    final t = widget.template;
    return Scaffold(
      appBar: AppBar(title: Text(t.name(ar))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.description(ar), style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Chip(
            label: Text(
              ar ? 'المُحفِّز: ${t.trigger.description(ar)}' : 'Trigger: ${t.trigger.description(ar)}',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ar ? 'خطوات القالب' : 'Template steps',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ...t.steps.asMap().entries.map((e) => ListTile(
                leading: CircleAvatar(child: Text('${e.key + 1}')),
                title: Text(e.value.label(ar)),
                subtitle: Text(
                  '${e.value.integration.name} • ${e.value.action}',
                  textDirection: TextDirection.ltr,
                ),
              )),
          const SizedBox(height: 16),
          Text(
            ar ? 'بيانات التشغيل' : 'Run data',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ..._controllers.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: e.value,
                  keyboardType: _fieldKeyboard(e.key),
                  textDirection:
                      e.key == 'phone' ? TextDirection.ltr : null,
                  decoration: InputDecoration(
                    labelText: _fieldLabel(e.key, ar),
                    border: const OutlineInputBorder(),
                  ),
                ),
              )),
          if (_controllers.isEmpty)
            Text(ar
                ? 'هذا القالب لا يحتاج بيانات إدخال.'
                : 'This template needs no input data.'),
          const SizedBox(height: 8),
          if (_running) const Center(child: CircularProgressIndicator()),
          if (!_running)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _run(false),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(ar ? 'تشغيل' : 'Run'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _run(true),
                    icon: const Icon(Icons.preview),
                    label: Text(ar ? 'تجربة دون إرسال' : 'Dry-run'),
                  ),
                ),
              ],
            ),
          if (widget.api.isDemoMode)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                ar
                    ? 'تنبيه: أنت في الوضع التجريبي — لن يُرسل أي شيء حقيقي.'
                    : 'Note: you are in Demo Mode — nothing real will be sent.',
                style: TextStyle(color: Colors.orange.shade800),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red),
                textDirection: TextDirection.ltr,
              ),
            ),
          if (_lastResult != null) ...[
            const SizedBox(height: 16),
            Text(
              _lastResult!.dryRun
                  ? (ar ? 'نتيجة التجربة' : 'Dry-run result')
                  : (ar ? 'نتيجة التشغيل' : 'Run result'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              color: _lastResult!.ok
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: Column(
                children: _lastResult!.steps
                    .map((s) => StepResultTile(step: s, arabic: ar))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

