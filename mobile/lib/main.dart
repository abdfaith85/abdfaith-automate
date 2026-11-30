/// نقطة دخول التطبيق — عربي أولاً، RTL، مع تنقّل سفلي بأربع شاشات.
/// App entry point — Arabic-first, RTL, four-tab bottom navigation.
/// Original code.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/automation_template.dart';
import 'models/run_log.dart';
import 'screens/activity_screen.dart';
import 'screens/integrations_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/templates_screen.dart';
import 'services/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AbdfaithAutomateApp());
}

class AbdfaithAutomateApp extends StatefulWidget {
  const AbdfaithAutomateApp({super.key});

  @override
  State<AbdfaithAutomateApp> createState() => _AbdfaithAutomateAppState();
}

class _AbdfaithAutomateAppState extends State<AbdfaithAutomateApp> {
  final ApiClient _api = ApiClient();
  bool _arabic = true;
  bool _ready = false;
  List<RunLog> _logs = [];

  static const _logsKey = 'run_logs';
  static const _langKey = 'app_language';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _api.loadSettings();
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_langKey) ?? 'ar';
    final raw = prefs.getStringList(_logsKey) ?? const [];
    setState(() {
      _arabic = lang == 'ar';
      _logs = raw
          .map((e) => RunLog.fromJson(jsonDecode(e) as Map<String, dynamic>))
          .toList();
      _ready = true;
    });
  }

  Future<void> _setLanguage(bool arabic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, arabic ? 'ar' : 'en');
    setState(() => _arabic = arabic);
  }

  Future<void> _addLog(RunLog log) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _logs = [log, ..._logs]);
    await prefs.setStringList(
      _logsKey,
      _logs.map((l) => jsonEncode(l.toJson())).toList(),
    );
  }

  Future<void> _clearLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_logsKey);
    setState(() => _logs = []);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Abdfaith Automate',
      debugShowCheckedModeBanner: false,
      // عربي أولاً: الاتجاه RTL واللغة الافتراضية العربية.
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E7A5F),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: null, // خط النظام؛ يدعم العربية دون حزمة خطوط خارجية.
      ),
      home: _ready
          ? HomeShell(
              api: _api,
              arabic: _arabic,
              logs: _logs,
              onLanguageChanged: _setLanguage,
              onRunLogged: _addLog,
              onClearLogs: _clearLogs,
            )
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.api,
    required this.arabic,
    required this.logs,
    required this.onLanguageChanged,
    required this.onRunLogged,
    required this.onClearLogs,
  });

  final ApiClient api;
  final bool arabic;
  final List<RunLog> logs;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<RunLog> onRunLogged;
  final VoidCallback onClearLogs;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    final pages = [
      TemplatesScreen(
        api: widget.api,
        arabic: ar,
        onRunLogged: widget.onRunLogged,
      ),
      IntegrationsScreen(api: widget.api, arabic: ar),
      ActivityScreen(
        logs: widget.logs,
        arabic: ar,
        onClearLogs: widget.onClearLogs,
      ),
      SettingsScreen(
        api: widget.api,
        arabic: ar,
        onLanguageChanged: widget.onLanguageChanged,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(ar ? 'Abdfaith Automate — أتمتة' : 'Abdfaith Automate'),
        centerTitle: true,
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: ar ? 'القوالب' : 'Templates',
          ),
          NavigationDestination(
            icon: const Icon(Icons.link_outlined),
            selectedIcon: const Icon(Icons.link),
            label: ar ? 'التكاملات' : 'Integrations',
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: ar ? 'النشاط' : 'Activity',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: ar ? 'الإعدادات' : 'Settings',
          ),
        ],
      ),
    );
  }
}

/// بطاقة خطوة تشغيل مشتركة بين شاشة التفاصيل وشاشة النشاط.
class StepResultTile extends StatelessWidget {
  const StepResultTile({super.key, required this.step, required this.arabic});

  final StepResult step;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        step.ok ? Icons.check_circle : Icons.error,
        color: step.ok ? Colors.green : Colors.red,
      ),
      title: Text(step.message),
      subtitle: Text(
        '${step.integration.name} • ${step.action}',
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

