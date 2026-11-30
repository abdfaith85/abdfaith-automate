/// شاشة القوالب: القوالب العشرة بأسمائها العربية، مع بحث بسيط.
/// Templates screen: the 10 templates with Arabic names, plus search.
/// Original code.
library;

import 'package:flutter/material.dart';

import '../models/automation_template.dart';
import '../models/run_log.dart';
import '../services/api_client.dart';
import 'template_detail_screen.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({
    super.key,
    required this.api,
    required this.arabic,
    required this.onRunLogged,
  });

  final ApiClient api;
  final bool arabic;
  final ValueChanged<RunLog> onRunLogged;

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  List<AutomationTemplate>? _templates;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.api.listTemplates();
      if (mounted) setState(() => _templates = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ar ? 'تعذّر تحميل القوالب' : 'Could not load templates'),
              const SizedBox(height: 8),
              Text(_error!, textDirection: TextDirection.ltr),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  setState(() => _error = null);
                  _load();
                },
                child: Text(ar ? 'إعادة المحاولة' : 'Retry'),
              ),
            ],
          ),
        ),
      );
    }
    final templates = _templates;
    if (templates == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final filtered = _query.isEmpty
        ? templates
        : templates
            .where((t) =>
                t.nameAr.contains(_query) ||
                t.nameEn.toLowerCase().contains(_query.toLowerCase()))
            .toList();
    return Column(
      children: [
        if (widget.api.isDemoMode)
          Container(
            width: double.infinity,
            color: Colors.amber.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              ar
                  ? 'الوضع التجريبي: لا خادم متصل — التشغيل محاكاة ولا يرسل شيئاً حقيقياً. أضف رابط الخادم من الإعدادات.'
                  : 'Demo Mode: no server connected — runs are simulated and send nothing real. Add your server URL in Settings.',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              hintText: ar ? 'ابحث عن قالب…' : 'Search templates…',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, i) {
              final t = filtered[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      t.integrations
                          .map((e) => e.name[0].toUpperCase())
                          .join(),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  title: Text(t.name(ar)),
                  subtitle: Text(
                    '${t.trigger.description(ar)}\n${t.integrations.map((e) => e.name).join(' ← ')}',
                    textDirection: TextDirection.ltr,
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TemplateDetailScreen(
                          template: t,
                          api: widget.api,
                          arabic: ar,
                          onRunLogged: widget.onRunLogged,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

