# تطبيق Abdfaith Automate للجوال — Abdfaith Automate Mobile

> **عربي أولاً (RTL) — واتساب وتيليجرام أولاً، بدون كود.**
> تطبيق Flutter واحد يبني نسختي **أندرويد و iOS** — نفس القوالب العشرة والتكاملات الخمسة في خادم Abdfaith Automate.

> **Arabic-first (RTL) — WhatsApp / Telegram-first, no code.**
> One Flutter app building both **Android and iOS** — the same 10 templates and 5 integrations as the Abdfaith Automate server.

---

## الميزات | Features

- **القوالب العشرة** — التقاط العملاء عبر واتساب، إشعار طلب جديد، تذكير بفاتورة، جدولة منشورات اجتماعية، رسالة ترحيب، تذكير بموعد، سلة متروكة، طلب تقييم، تقرير المبيعات اليومي، فرز رسائل الدعم — بأسمائها العربية.
- **التكاملات الخمسة** — واتساب، تيليجرام، جداول جوجل، جيميل، سترايب — مع حالة كل تكامل (متصل / غير متصل / تجريبي).
- **تشغيل + تجربة دون إرسال (dry-run)** — من شاشة تفاصيل القالب، مع نتيجة كل خطوة.
- **سجل النشاط** — كل عملية تشغيل محفوظة محلياً على الجهاز، مع مسح السجل.
- **الوضع التجريبي (Demo Mode)** — يعمل دون خادم: قوالب وتشغيل محاكاة محلياً، ولا يرسل أي شيء حقيقي.
- **الإعدادات** — رابط الخادم + مفتاح API (يُحفظ في التخزين الآمن للجهاز فقط، ولا يُعرض أبداً)، والتبديل بين العربية والإنجليزية.
- **عربي أولاً، RTL** — الواجهة عربية افتراضياً واتجاهها من اليمين لليسار، مع إنجليزي كامل.

- **The 10 templates** — lead capture via WhatsApp, order notification, invoice reminder, social post scheduler, welcome message, appointment reminder, abandoned cart, review request, daily sales report, support triage — with Arabic names.
- **The 5 integrations** — WhatsApp, Telegram, Google Sheets, Gmail, Stripe — each with its status (connected / not connected / demo).
- **Run + dry-run** — from the template detail screen, with a per-step result.
- **Activity history** — every run stored locally on the device, with clear-history.
- **Demo Mode** — works with no server: local mock templates and runs, nothing really sent.
- **Settings** — server URL + API key (kept in device secure storage only, never displayed), Arabic/English switch.
- **Arabic-first, RTL** — Arabic by default, right-to-left, with full English.

## البنية | Structure

```
mobile/
├── pubspec.yaml                 # Flutter 3.22+ / Dart 3.4+
├── lib/
│   ├── main.dart                # نقطة الدخول: RTL عربي، تنقّل سفلي بأربع شاشات
│   ├── models/
│   │   ├── automation_template.dart  # القالب + الخطوة + نتيجة التشغيل (مطابقة لـ src/types.ts)
│   │   ├── integration.dart          # التكاملات الخمسة وحالاتها
│   │   └── run_log.dart              # سجل تشغيل محفوظ محلياً
│   ├── services/
│   │   └── api_client.dart      # عميل الخادم + الوضع التجريبي (القوالب العشرة محلياً)
│   └── screens/
│       ├── templates_screen.dart       # القوالب العشرة + بحث
│       ├── template_detail_screen.dart # الخطوات + بيانات التشغيل + تشغيل / تجربة
│       ├── integrations_screen.dart    # التكاملات الخمسة وحالاتها
│       ├── activity_screen.dart        # سجل التشغيل
│       └── settings_screen.dart        # الخادم + المفتاح + اللغة
├── android/                     # AndroidManifest.xml + build.gradle + MainActivity.kt
└── ios/                         # Info.plist + AppDelegate.swift + Runner.xcodeproj
```

## المتطلبات | Requirements

| | أندرويد | iOS |
|---|---|---|
| **الأدوات** | Flutter SDK 3.22+ ، Android Studio، Android SDK (API 21+) | Flutter SDK 3.22+ ، Xcode 14+ على macOS، CocoaPods |
| **الجهاز** | Android 5.0 (API 21) فأعلى | iOS 12.0 فأعلى |
| **الحسابات** | لا شيء للنموذج التجريبي | حساب Apple Developer للنشر على App Store / TestFlight فقط — التثبيت على جهازك يعمل بدونه (توقيع شخصي) |

## البناء والتشغيل | Build & run

```bash
cd mobile
flutter pub get

# تشغيل تجريبي على جهاز/محاكي متصل (يعمل فوراً دون خادم — الوضع التجريبي)
flutter run

# أندرويد: حزمة APK للإصدار
flutter build apk --release
# الملف: build/app/outputs/flutter-apk/app-release.apk

# أندرويد: حزمة App Bundle لمتجر Google Play
flutter build appbundle --release

# iOS: على macOS فقط
cd ios && pod install && cd ..
flutter build ios --release
# ثم افتح ios/Runner.xcworkspace في Xcode واختر جهازك ثم Run / Archive
```

## الاتصال بالخادم | Connecting to the server

1. افتح **الإعدادات** في التطبيق.
2. أوقف **الوضع التجريبي**.
3. أدخل **رابط الخادم** (مثال: `https://automate.example.com`) و **مفتاح API** إن وُجد.
4. احفظ — يُحفظ المفتاح في التخزين الآمن للجهاز فقط.

> ملاحظة: خادم Node.js الحالي (v0.1.0) يقدّم واجهة سطر أوامر فقط (`list` / `run`) ولا يقدّم HTTP بعد. عقد الـ API المتوقع موثّق في `lib/services/api_client.dart` وفي `../MOBILE.md` — أضِف نقاط النهاية `GET /api/templates` و `GET /api/integrations` و `POST /api/run/:id` إلى الخادم ليعمل الاتصال الحي. حتى ذلك الحين، الوضع التجريبي هو الافتراضي.

> Note: the current Node.js server (v0.1.0) is CLI-only (`list` / `run`) and has no HTTP API yet. The expected API contract is documented in `lib/services/api_client.dart` and in `../MOBILE.md` — add `GET /api/templates`, `GET /api/integrations`, and `POST /api/run/:id` to the server to enable live mode. Until then, Demo Mode is the default.

## الأمان | Security

- **لا مفاتيح مكتوبة في الكود أبداً.** رابط الخادم والمفتاح يُدخلان في الإعدادات فقط؛ المفتاح يُحفظ في التخزين الآمن (`flutter_secure_storage`) ولا يُعرض في الواجهة.
- مفاتيح التكاملات (واتساب، تيليجرام، …) تبقى على الخادم في `.env` — التطبيق لا يراها ولا يخزّنها.

## الترخيص | License

MIT — © 2026 Abd Faith / abdfaith85. راجع `../LICENSE`.

