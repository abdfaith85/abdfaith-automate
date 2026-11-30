# Abdfaith Automate — أتمتة بصرية للجميع

> **أتمتة واتساب وتيليجرام أولاً، بدون كود، وبدون خوادم.**
> قوالب جاهزة بالعربية والإنجليزية لأصحاب الأعمال الصغيرة — اختر قالباً، اربط حساباتك، وشغّله.

> **WhatsApp / Telegram-first visual automation for non-developers.**
> Hosted, template-first, Arabic + English. Pick a template, connect your accounts, run it — no servers, no code.

---

## ما هذا؟ | What is it?

**Abdfaith Automate** هو أداة أتمتة مبسّطة صُممت لغير المطوّرين وأصحاب الأعمال الصغيرة في العالم العربي وخارجه.

بدلاً من بناء سير عمل من الصفر، تبدأ من **قالب جاهز** — مثلاً: عندما يملأ عميل نموذجاً، أرسل له رسالة واتساب ترحيبية، وسجّل بياناته في Google Sheets، وأرسل نسخة إلى بريدك.

كل قالب يتكوّن من خطوات واضحة:

```
المُحفِّز (Trigger)  →  خطوة 1  →  خطوة 2  →  خطوة 3
مثال: طلب جديد      →  واتساب   →  Sheets   →  Gmail
```

**Abdfaith Automate** is a simplified automation tool built for non-developers and small businesses, in the Arab world and beyond.

Instead of building a workflow from scratch, you start from a **ready-made template** — for example: when a customer fills a form, send them a WhatsApp welcome message, log their details in Google Sheets, and email a copy to yourself.

Every template is a clear sequence of steps:

```
Trigger  →  Step 1  →  Step 2  →  Step 3
Example: new order  →  WhatsApp  →  Sheets  →  Gmail
```

## لماذا أبسط من أدوات الأتمتة التقليدية؟ | Why simpler than traditional tools

| المشكلة الشائعة | الحل هنا |
|---|---|
| منحنى تعلّم حاد، وعقد كثيرة، ومنطق برمجي | قوالب جاهزة بخطوات مكتوبة بلغة بشرية، عربي + إنجليزي |
| تثبيت ذاتي: Docker، خادم، تحديثات، نسخ احتياطي | مستضاف — لا شيء لتثبيته أو صيانته |
| خطط سحابية باهظة للاستخدام الصغير | نموذج بسيط: قالب واحد = مهمة واحدة واضحة |
| قيود ترخيص تمنع إعادة البيع كخدمة | صُمم ليكون منتجاً مستضافاً واضح الترخيص منذ البداية |
| واجهة إنجليزية فقط | عربي أولاً، مع إنجليزي كامل |

| Common problem | The answer here |
|---|---|
| Steep learning curve, dozens of nodes, programming logic | Ready templates with human-language steps, Arabic + English |
| Self-hosting: Docker, a server, updates, backups | Hosted — nothing to install or maintain |
| Expensive cloud plans for small use | Simple model: one template = one clear job |
| Licences that forbid reselling as a service | Designed from day one as a hosted product with a clear licence |
| English-only interface | Arabic-first, with full English |

> ملاحظة: هذا المشروع مستوحى من الفجوة في السوق، وليس نسخة من أي أداة موجودة.
> كل الكود والأسماء والعلامة والتصميم أصلية 100%.
>
> Note: this project is inspired by a gap in the market, not a copy of any existing tool.
> All code, names, branding and design are 100% original.

## الميزات | Features

- **10 قوالب جاهزة** — التقاط العملاء، إشعارات الطلبات، تذكير بالفواتير، جدولة المنشورات، رسائل الترحيب، تذكير بالمواعيد، السلال المتروكة، طلب التقييم، تقرير المبيعات اليومي، وفرز الدعم.
- **5 تكاملات** — WhatsApp، Telegram، Google Sheets، Gmail، Stripe.
- **عربي + إنجليزي** — كل قالب وكل خطوة لها نص عربي وإنجليزي.
- **محرّك بسيط** — `src/engine.ts` يشغّل أي قالب خطوة بخطوة، مع سجل واضح لكل خطوة.
- **وضع تجريبي (Dry-run)** — جرّب أي قالب دون إرسال رسالة حقيقية.
- **مفاتيح من البيئة فقط** — لا أسرار مكتوبة في الكود أبداً. انسخ `config.example.json` و `.env.example` واملأ مفاتيحك.
- **قوالب JSON** — أضف قالباً جديداً بملف JSON واحد، دون تعديل الكود.

- **10 ready templates** — lead capture, order notifications, invoice reminders, social scheduling, welcome messages, appointment reminders, abandoned carts, review requests, daily sales reports, support triage.
- **5 integrations** — WhatsApp, Telegram, Google Sheets, Gmail, Stripe.
- **Arabic + English** — every template and every step has Arabic and English text.
- **A simple engine** — `src/engine.ts` runs any template step by step, with a clear log for each step.
- **Dry-run mode** — try any template without sending a real message.
- **Keys from the environment only** — no secrets hard-coded, ever. Copy `config.example.json` and `.env.example` and fill in your own keys.
- **JSON templates** — add a new template with a single JSON file, no code changes.

## القوالب العشرة | The 10 templates

| # | القالب | Template | المُحفِّز |
|---|---|---|---|
| 1 | `lead-capture-whatsapp` | التقاط العملاء عبر واتساب | نموذج جديد |
| 2 | `order-notification` | إشعار طلب جديد | طلب جديد |
| 3 | `invoice-reminder` | تذكير بفاتورة | فاتورة مستحقة |
| 4 | `social-post-scheduler` | جدولة منشورات اجتماعية | وقت مجدول |
| 5 | `welcome-message` | رسالة ترحيب | عميل جديد |
| 6 | `appointment-reminder` | تذكير بموعد | موعد بعد 24 ساعة |
| 7 | `abandoned-cart` | سلة متروكة | سلة بلا إتمام بعد ساعة |
| 8 | `review-request` | طلب تقييم | طلب مكتمل |
| 9 | `daily-sales-report` | تقرير المبيعات اليومي | كل يوم 09:00 |
| 10 | `support-triage` | فرز رسائل الدعم | رسالة دعم جديدة |

## البدء السريع | Quick start

```bash
# 1. ثبّت الاعتماديات
npm install

# 2. انسخ ملف الإعدادات واملأ مفاتيحك (لا ترفع الملف الحقيقي أبداً)
cp config.example.json config.json
cp .env.example .env
# عدّل config.json و .env بمفاتيحك الخاصة

# 3. اعرض القوالب
npm run dev -- list

# 4. جرّب قالباً دون إرسال شيء حقيقي
npm run dev -- run welcome-message --dry-run

# 5. شغّل قالباً ببيانات حقيقية
npm run dev -- run lead-capture-whatsapp --data '{"name":"سارة","phone":"+962700000000","source":"Instagram"}'

# 6. بناء نسخة الإنتاج
npm run build
npm start -- run order-notification --dry-run
```

### المتغيرات المطلوبة | Required environment variables

| المتغير | الاستخدام |
|---|---|
| `WHATSAPP_TOKEN` / `WHATSAPP_PHONE_ID` | إرسال واتساب |
| `TELEGRAM_BOT_TOKEN` / `TELEGRAM_CHAT_ID` | إرسال تيليجرام |
| `GOOGLE_SHEETS_ID` / `GOOGLE_SERVICE_ACCOUNT_JSON` | الكتابة في Sheets |
| `GMAIL_USER` / `GMAIL_APP_PASSWORD` | إرسال Gmail |
| `STRIPE_SECRET_KEY` | قراءة المدفوعات والفواتير |

> لا تضع أي مفتاح في الكود أو في `config.json`. المفاتيح في `.env` فقط، وهو مستثنى في `.gitignore`.

## كيف يعمل قالب؟ | How a template works

مثال — `src/templates/welcome-message.json` (مختصر):

```json
{
  "id": "welcome-message",
  "name_ar": "رسالة ترحيب",
  "name_en": "Welcome message",
  "trigger": { "type": "new_customer", "description_ar": "عند تسجيل عميل جديد" },
  "steps": [
    { "id": "step-1", "integration": "whatsapp", "action": "send_message",
      "message_ar": "أهلاً {{name}}! شكراً لانضمامك إلينا 🌿" },
    { "id": "step-2", "integration": "sheets", "action": "append_row" },
    { "id": "step-3", "integration": "gmail", "action": "send_email" }
  ]
}
```

يقرأ المحرّك القالب، يستبدل `{{name}}` و `{{phone}}` … ببيانات التشغيل، ثم ينفّذ الخطوات بالترتيب ويطبع نتيجة كل خطوة.

## بنية المشروع | Project structure

```
abdfaith-automate/
├── src/
│   ├── index.ts            # واجهة سطر الأوامر (list / run)
│   ├── engine.ts           # محرّك تشغيل القوالب
│   ├── types.ts            # الأنواع المشتركة
│   ├── templates/          # القوالب العشرة (JSON) + index.ts للتحميل
│   └── integrations/       # whatsapp / telegram / sheets / gmail / stripe
├── config.example.json
├── package.json
├── tsconfig.json
├── ARCHITECTURE.md
└── LICENSE
```

راجع `ARCHITECTURE.md` لشرح التصميم.

## خارطة الطريق | Roadmap

- [ ] **v0.2** — واجهة ويب بصرية بسيطة (اسحب وأفلت) لعرض القوالب وتعديلها
- [ ] **v0.2** — سجل تشغيل محفوظ + إعادة تشغيل فاشلة بنقرة
- [ ] **v0.3** — تكاملات إضافية: Instagram، Slack، Notion
- [ ] **v0.3** — جدولة حقيقية (cron) لقالب `daily-sales-report` و `social-post-scheduler`
- [ ] **v0.4** — حسابات فرق، وصلاحيات، وقوالب مشتركة
- [ ] **v1.0** — استضافة مُدارة كاملة مع فوترة

## المساهمة | Contributing

هذا مشروع أولي. المرحلة الحالية: قالب جديد = ملف JSON جديد في `src/templates/` + سطر في `src/templates/index.ts`، مع نص عربي وإنجليزي لكل خطوة. لا تُدخل أسراراً أو مفاتيح في أي طلب مساهمة.

## الترخيص | License

MIT — © 2026 Abd Faith / abdfaith85. راجع `LICENSE`.
