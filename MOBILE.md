# تطبيقات الجوال — Mobile apps (Android + iOS)

> تطبيق Flutter واحد في `mobile/` يبني نسختي أندرويد و iOS من Abdfaith Automate — نفس القوالب العشرة والتكاملات الخمسة، وواجهة عربية أولاً (RTL).
>
> One Flutter app in `mobile/` builds both Android and iOS versions of Abdfaith Automate — the same 10 templates and 5 integrations, with an Arabic-first (RTL) UI.

## ما الموجود | What exists

| الملف / المجلد | الوصف |
|---|---|
| `mobile/pubspec.yaml` | Flutter 3.22+ / Dart 3.4+، اعتماديات: `http` و `shared_preferences` و `flutter_secure_storage` |
| `mobile/lib/main.dart` | نقطة الدخول: لغة عربية افتراضياً، RTL، تنقّل سفلي (القوالب / التكاملات / النشاط / الإعدادات) |
| `mobile/lib/models/automation_template.dart` | القالب والخطوة والمُحفِّز ونتيجة التشغيل — مطابقة لأنواع `src/types.ts` |
| `mobile/lib/models/integration.dart` | التكاملات الخمسة وحالاتها |
| `mobile/lib/models/run_log.dart` | سجل تشغيل محفوظ محلياً على الجهاز |
| `mobile/lib/services/api_client.dart` | عميل الخادم + الوضع التجريبي (القوالب العشرة محلياً) |
| `mobile/lib/screens/templates_screen.dart` | القوالب العشرة بأسمائها العربية + بحث |
| `mobile/lib/screens/template_detail_screen.dart` | الخطوات + بيانات التشغيل + تشغيل / تجربة دون إرسال |
| `mobile/lib/screens/integrations_screen.dart` | التكاملات الخمسة وحالاتها |
| `mobile/lib/screens/activity_screen.dart` | سجل التشغيل المحلي + مسح السجل |
| `mobile/lib/screens/settings_screen.dart` | رابط الخادم + مفتاح API + اللغة |
| `mobile/android/` | `AndroidManifest.xml` و `app/build.gradle` و `build.gradle` و `settings.gradle` و `MainActivity.kt` — الحزمة `com.abdfaith.automate`، حد أدنى Android 5.0 (API 21) |
| `mobile/ios/` | `Runner/Info.plist` و `Runner/AppDelegate.swift` و `Runner.xcodeproj/project.pbxproj` و `Podfile` و `Runner.xcworkspace` — الحزمة `com.abdfaith.automate`، حد أدنى iOS 12.0 |
| `mobile/README.md` | دليل التطبيق الكامل (عربي ثم إنجليزي) |

## المتطلبات | Requirements

- **Flutter SDK 3.22+** (يحتوي Dart 3.4+) — `flutter doctor` للتحقق.
- **أندرويد:** Android Studio + Android SDK، و `local.properties` فيه `flutter.sdk` و `sdk.dir` (ينشئهما Flutter عند أول تشغيل). جهاز أو محاكي Android 5.0+ (API 21).
- **iOS:** macOS + Xcode 14+ + CocoaPods (`pod install` في `mobile/ios/`). جهاز iOS 12.0+ أو محاكي. النشر على App Store / TestFlight يحتاج حساب Apple Developer؛ التثبيت على جهازك الشخصي يعمل بتوقيع شخصي مجاني.

## البناء والتشغيل | Build & run

```bash
cd mobile
flutter pub get

# تشغيل على جهاز/محاكي متصل (الوضع التجريبي يعمل فوراً دون خادم)
flutter run

# أندرويد — APK للإصدار
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk

# أندرويد — App Bundle لمتجر Google Play
flutter build appbundle --release

# iOS — على macOS فقط
cd ios && pod install && cd ..
flutter build ios --release
# ثم افتح ios/Runner.xcworkspace في Xcode واختر جهازك ثم Run / Archive
```

## تكافؤ الميزات | Feature parity

| الميزة | الخادم (Node.js / CLI) | تطبيق الجوال |
|---|---|---|
| القوالب العشرة | `src/templates/*.json` | نفس العشرة، بأسمائها العربية والمُحفِّزات والخطوات نفسها |
| التكاملات الخمسة | `src/integrations/` (واتساب، تيليجرام، Sheets، Gmail، Stripe) | نفس الخمسة، مع حالة كل تكامل |
| تشغيل قالب | `run <id> [--data JSON]` | شاشة التفاصيل: حقول إدخال + زر تشغيل |
| تجربة دون إرسال | `run <id> --dry-run` | زر «تجربة دون إرسال» — نفس المسار، ولا يرسل شيئاً |
| سجل التشغيل | يُطبع في الطرفية فقط (v0.1.0) | محفوظ محلياً على الجهاز في شاشة النشاط، مع مسح السجل |
| اللغة | `--lang ar\|en` | عربي افتراضياً (RTL) + تبديل إلى الإنجليزية من الإعدادات |
| المفاتيح | من `.env` فقط | رابط الخادم + مفتاح API من الإعدادات؛ المفتاح في التخزين الآمن للجهاز فقط |

## عربي أولاً و RTL | Arabic-first & RTL notes

- اللغة الافتراضية عربية (`Locale('ar')`) والاتجاه RTL عبر `flutter_localizations`؛ كل النصوص عربية أولاً مع إنجليزي كامل.
- أسماء القوالب والتكاملات والخطوات هي نفسها في `src/templates/*.json` — لا ترجمة منفصلة قد تنحرف عن الخادم.
- حقول الهاتف والروابط تُعرض باتجاه LTR داخل الواجهة RTL حتى تُكتب الأرقام والروابط بشكل صحيح.
- خط النظام هو المستخدم (لا حزمة خطوط خارجية) — يدعم العربية على أندرويد و iOS دون إضافات.

## الاتصال بالخادم الحي | Live server connection

يعمل التطبيق افتراضياً في **الوضع التجريبي**: القوالب العشرة مضمّنة محلياً في `lib/services/api_client.dart` والتشغيل محاكاة — لا خادم ولا إرسال حقيقي. للاتصال الحي، أوقف الوضع التجريبي من الإعدادات وأدخل رابط خادمك.

**مهم:** خادم Node.js الحالي (v0.1.0) يقدّم واجهة سطر أوامر فقط (`list` / `run`) ولا يقدّم HTTP بعد — لذا لا يوجد خادم حي يتصل به التطبيق حتى تُضاف نقاط النهاية التالية إلى الخادم:

```
GET  {baseUrl}/api/templates
     -> AutomationTemplate[]  (نفس بنية src/types.ts)

GET  {baseUrl}/api/integrations
     -> Integration[]  [{ "id": "whatsapp", "name_ar": "واتساب", ...,
                          "status": "connected" | "not_connected" }]

POST {baseUrl}/api/run/{templateId}
     Header: Authorization: Bearer <apiKey>   (عند تعيين مفتاح)
     Body:   {"data": {...}, "dryRun": true, "lang": "ar"}
     -> RunResult  { "templateId", "ok", "dryRun", "lang",
                     "steps": [{ "stepId", "integration", "action", "ok", "message" }],
                     "startedAt", "finishedAt" }
```

أسهل تنفيذ: غلاف HTTP رفيع يستدعي `runTemplate()` و `listTemplates()` من `src/engine.ts` — المحرّك لا يحتاج تغييراً (انظر `ARCHITECTURE.md`).

## الأمان | Security

- لا مفاتيح مكتوبة في الكود أبداً — لا في التطبيق ولا في الخادم.
- مفتاح API يُدخل في الإعدادات ويُحفظ في التخزين الآمن للجهاز (`flutter_secure_storage`) ولا يُعرض في الواجهة أبداً (الحقل الفارغ يعني «أبقِ المفتاح الحالي»).
- مفاتيح التكاملات (واتساب، تيليجرام، …) تبقى على الخادم في `.env`؛ التطبيق لا يراها ولا يخزّنها.
- عند استخدام خادم محلي للتجربة (`http://localhost:…`)، يعمل التطبيق على أندرويد عبر `10.0.2.2` للمحاكي وعلى iOS عبر عنوان IP المحلي للجهاز — راجع إعدادات `NSAppTransportSecurity` في `ios/Runner/Info.plist` (الشبكة المحلية مسموحة، والتحميل العشوائي مغلق).

## الفجوات المعروفة | Known gaps

- **لم يُبنى هنا:** لا Flutter SDK على هذه الآلة، فلم يُنفَّذ `flutter pub get` ولا `flutter build` ولا `flutter analyze` — الملفات مكتوبة لتُبنى على آلة فيها Flutter (انظر الأوامر أعلاه).
- **لا خادم HTTP بعد:** الوضع الحي ينتظر إضافة نقاط النهاية أعلاه إلى خادم Node.js (انظر «الاتصال بالخادم الحي»).
- **لا أيقونة تطبيق مخصصة ولا شاشة بداية مرسومة بعد:** `AppIcon.appiconset` بنية فارغة (بدون ملفات صور) و `LaunchScreen.storyboard` لون خلفية فقط — أضف صور الأيقونة (1024×1024) وشعار البداية قبل النشر.
- **لا توقيع إصدار:** إعدادات `signingConfig` لأندرويد تستخدم `debug` افتراضياً، و `DEVELOPMENT_TEAM` فارغ في iOS — عيّن مفتاح التوقيع وفريق Apple قبل نشر إصدار.
- **لا جدولة ولا إشعارات دفع بعد:** التشغيل يدوي من التطبيق فقط؛ الجدولة (`daily-sales-report` و `social-post-scheduler`) ما زالت على خارطة الطريق في `README.md`.

