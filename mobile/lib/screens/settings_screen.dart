/// شاشة الإعدادات: رابط الخادم + مفتاح API (تخزين آمن)، اللغة، الوضع التجريبي.
/// Settings screen: server URL + API key (secure storage), language, demo mode.
/// No secrets are ever hard-coded; the key lives only in secure storage.
/// Original code.
library;

import 'package:flutter/material.dart';

import '../services/api_client.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.api,
    required this.arabic,
    required this.onLanguageChanged,
  });

  final ApiClient api;
  final bool arabic;
  final ValueChanged<bool> onLanguageChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  final _keyController = TextEditingController();
  bool _demoMode = true;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _urlController.text = widget.api.baseUrl;
    _demoMode = widget.api.isDemoMode;
    // ملاحظة أمنية: لا نعرض المفتاح المحفوظ أبداً — الحقل فارغ يعني
    // "أبقِ المفتاح الحالي"، وإدخال قيمة يستبدله.
    // Security note: the saved key is never displayed — an empty field
    // means "keep the current key"; typing a value replaces it.
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ar = widget.arabic;
    await widget.api.saveSettings(
      baseUrl: _urlController.text,
      apiKey: _keyController.text.trim(),
      demoMode: _demoMode,
    );
    // إذا أُدخل مفتاح جديد، امسح الحقل فوراً من الذاكرة المعروضة.
    _keyController.clear();
    if (mounted) {
      setState(() => _saved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ar ? 'تم حفظ الإعدادات' : 'Settings saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          ar ? 'الخادم' : 'Server',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          title: Text(ar ? 'الوضع التجريبي' : 'Demo Mode'),
          subtitle: Text(ar
              ? 'عند التفعيل: قوالب وتشغيل محاكاة محلياً دون خادم ودون إرسال حقيقي.'
              : 'When on: local mock templates and runs, no server, nothing really sent.'),
          value: _demoMode,
          onChanged: (v) => setState(() {
            _demoMode = v;
            _saved = false;
          }),
        ),
        TextField(
          controller: _urlController,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          enabled: !_demoMode,
          decoration: InputDecoration(
            labelText: ar ? 'رابط الخادم' : 'Server base URL',
            hintText: 'https://automate.example.com',
            helperText: ar
                ? 'رابط خادم Abdfaith Automate الخاص بك، بدون / في النهاية.'
                : 'Your Abdfaith Automate server URL, without a trailing /.',
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _keyController,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          textDirection: TextDirection.ltr,
          enabled: !_demoMode,
          decoration: InputDecoration(
            labelText: ar ? 'مفتاح API (اختياري)' : 'API key (optional)',
            hintText: ar
                ? 'اتركه فارغاً للإبقاء على المفتاح الحالي'
                : 'Leave empty to keep the current key',
            helperText: ar
                ? 'يُحفظ في التخزين الآمن للجهاز فقط، ولا يُعرض أبداً.'
                : 'Stored only in the device secure storage, never displayed.',
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _save,
          child: Text(ar ? 'حفظ الإعدادات' : 'Save settings'),
        ),
        if (_saved)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              ar
                  ? 'تم الحفظ. أعد فتح شاشة القوالب لرؤية التغيير.'
                  : 'Saved. Reopen the Templates tab to see the change.',
              style: const TextStyle(color: Colors.green),
            ),
          ),
        const SizedBox(height: 24),
        Text(
          ar ? 'اللغة' : 'Language',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        RadioListTile<bool>(
          title: const Text('العربية'),
          value: true,
          groupValue: ar,
          onChanged: (v) => widget.onLanguageChanged(true),
        ),
        RadioListTile<bool>(
          title: const Text('English'),
          value: false,
          groupValue: ar,
          onChanged: (v) => widget.onLanguageChanged(false),
        ),
        const SizedBox(height: 24),
        Text(
          ar ? 'حول التطبيق' : 'About',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          ar
              ? 'Abdfaith Automate v0.1.0 — أتمتة واتساب وتيليجرام أولاً لغير المطوّرين وأصحاب الأعمال الصغيرة. عربي أولاً (RTL).'
              : 'Abdfaith Automate v0.1.0 — WhatsApp / Telegram-first automation for non-developers and small businesses. Arabic-first (RTL).',
        ),
        const SizedBox(height: 8),
        const Text(
          'MIT — © 2026 Abd Faith / abdfaith85',
          textDirection: TextDirection.ltr,
        ),
      ],
    );
  }
}

