# Architecture — Abdfaith Automate

Short note on how the starter is put together, and where it goes next.

## Principles

1. **Template-first, not node-first.** The user never builds a graph.
   A template is a fixed, reviewed sequence: one trigger + a short list of
   steps. That is the whole mental model.
2. **Arabic-first.** Every template, step and message has `*_ar` and `*_en`
   text. The engine picks the language from the run context (`lang: "ar"`).
3. **No secrets in code.** Integrations read credentials only from
   `process.env` (loaded from `.env` in a real deployment). Without a key
   they fail with a clear error naming the missing variable — they never
   fall back to a hard-coded value.
4. **Dry-run is a first-class mode.** `run --dry-run` executes the same
   code path, logs every step, and sends nothing. This is how a
   non-developer safely previews a template.

## Components

```
src/index.ts          CLI: `list` and `run <template-id> [--data JSON] [--dry-run] [--lang ar|en]`
src/engine.ts         Loads a template, renders {{placeholders}}, runs steps
                      in order, returns a per-step RunResult[].
src/types.ts          Template, TemplateStep, RunContext, RunResult, StepResult.
src/templates/*.json  The 10 templates. Data, not code.
src/templates/index.ts  Registry: id -> JSON file. Add a template here.
src/integrations/
  whatsapp.ts         sendMessage(to, text) via WhatsApp Cloud API (fetch).
  telegram.ts         sendMessage(chatId, text) via Bot API (fetch).
  sheets.ts           appendRow(spreadsheetId, sheet, values).
  gmail.ts            sendEmail(to, subject, body).
  stripe.ts           getRecentPayments(limit) / getInvoiceStatus(invoiceId).
```

All five integrations are **stubs with real call shapes**: they validate
their env keys, build the real request, and — in this starter — log the
request and return a simulated success instead of calling the live API.
Swap the `// TODO: live call` block in each file for the real `fetch`/SDK
call when wiring up production credentials. The engine does not need to
change.

## Data flow

```
template JSON ──► engine.runTemplate(id, data, { dryRun, lang })
                     │
                     ├─► render placeholders {{name}} {{phone}} {{amount}} …
                     ├─► step 1: dispatch by integration + action
                     │        whatsapp.sendMessage / telegram.sendMessage /
                     │        sheets.appendRow / gmail.sendEmail /
                     │        stripe.getRecentPayments …
                     ├─► step 2, 3, … (stop on first failure, report it)
                     └─► RunResult { ok, steps: StepResult[], startedAt, finishedAt }
```

## Adding a template

1. Create `src/templates/my-template.json` (copy `welcome-message.json`).
2. Give it an `id`, `name_ar` / `name_en`, a `trigger`, and 1–5 `steps`.
   Each step: `{ id, integration, action, message_ar?, message_en?, … }`.
3. Register it in `src/templates/index.ts`.
4. Run it: `npm run dev -- run my-template --dry-run`.

No engine or integration change is needed for a new template that only
reuses existing actions.

## Next steps (v0.2)

- Web UI that renders a template as cards (trigger → steps) instead of JSON.
- Persistent run log (file / SQLite) + retry of a failed run.
- Real scheduled triggers (cron) for `daily-sales-report` and
  `social-post-scheduler`.
- Real live calls in the five integrations behind a `LIVE_MODE` flag,
  keeping dry-run as the default.
