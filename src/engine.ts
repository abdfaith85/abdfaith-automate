/**
 * engine.ts — runs a template step by step.
 *
 * Flow: load template -> render {{placeholders}} with the run data ->
 * dispatch each step to its integration -> collect a per-step result.
 * Stops on the first failed step and reports it clearly.
 */
import { loadTemplate } from "./templates";
import type {
  AutomationTemplate,
  RunData,
  RunOptions,
  RunResult,
  StepResult,
  TemplateStep,
} from "./types";
import { sendEmail } from "./integrations/gmail";
import { appendRow, readRows } from "./integrations/sheets";
import { getInvoiceStatus, getRecentPayments } from "./integrations/stripe";
import { sendTelegramMessage } from "./integrations/telegram";
import { sendWhatsAppMessage } from "./integrations/whatsapp";

/** Replace {{name}} / {{phone}} / {{amount}} … with values from `data`. */
export function renderText(
  template: string | undefined,
  data: RunData,
): string {
  if (!template) return "";
  return template.replace(/\{\{\s*([a-zA-Z0-9_]+)\s*\}\}/g, (_match, key) => {
    const value = data[key];
    return value === undefined || value === null ? `{{${key}}}` : String(value);
  });
}

function pickText(
  step: TemplateStep,
  field: "message" | "subject",
  lang: "ar" | "en",
  data: RunData,
): string {
  const key = `${field}_${lang}` as "message_ar" | "message_en" | "subject_ar" | "subject_en";
  const fallbackKey = `${field}_${lang === "ar" ? "en" : "ar"}` as typeof key;
  return renderText(step[key] ?? step[fallbackKey], data);
}

async function runStep(
  step: TemplateStep,
  data: RunData,
  options: Required<RunOptions>,
): Promise<StepResult> {
  const base = { stepId: step.id, integration: step.integration, action: step.action };
  const lang = options.lang;
  const dryRun = options.dryRun;

  try {
    switch (step.integration) {
      case "whatsapp": {
        const to = String(data.phone ?? data.to ?? "");
        const text = pickText(step, "message", lang, data);
        const res = await sendWhatsAppMessage(to, text, { dryRun });
        return { ...base, ok: res.ok, message: res.message, detail: res.detail };
      }
      case "telegram": {
        const text = pickText(step, "message", lang, data);
        const res = await sendTelegramMessage(text, { dryRun });
        return { ...base, ok: res.ok, message: res.message, detail: res.detail };
      }
      case "sheets": {
        if (step.action === "append_row") {
          const columns = (step.params?.columns as string[] | undefined) ?? [];
          const values = columns.map((col) => String(data[col] ?? ""));
          const res = await appendRow(values, { dryRun, sheet: step.params?.sheet as string | undefined });
          return { ...base, ok: res.ok, message: res.message, detail: res.detail };
        }
        const res = await readRows({ dryRun });
        return { ...base, ok: res.ok, message: res.message, detail: res.detail };
      }
      case "gmail": {
        // Recipient: the customer (data.email), the owner (data.notifyEmail
        // or step.params.to, e.g. "{{notifyEmail}}"), or GMAIL_USER.
        const rawParamTo =
          typeof step.params?.to === "string"
            ? renderText(step.params.to, data)
            : "";
        // An unresolved {{placeholder}} means "no explicit recipient".
        const paramTo = rawParamTo.includes("{{") ? "" : rawParamTo;
        const to = String(
          paramTo || data.notifyEmail || data.email || process.env.GMAIL_USER || "",
        );
        const subject = pickText(step, "subject", lang, data);
        const body = pickText(step, "message", lang, data);
        const res = await sendEmail(to, subject, body, { dryRun });
        return { ...base, ok: res.ok, message: res.message, detail: res.detail };
      }
      case "stripe": {
        if (step.action === "get_invoice_status") {
          const res = await getInvoiceStatus(String(data.invoiceId ?? ""), { dryRun });
          return { ...base, ok: res.ok, message: res.message, detail: res.detail };
        }
        const res = await getRecentPayments(5, { dryRun });
        return { ...base, ok: res.ok, message: res.message, detail: res.detail };
      }
      default:
        return { ...base, ok: false, message: `Unknown integration: ${step.integration}` };
    }
  } catch (error) {
    return {
      ...base,
      ok: false,
      message: error instanceof Error ? error.message : String(error),
    };
  }
}

export async function runTemplate(
  template: AutomationTemplate,
  data: RunData = {},
  options: RunOptions = {},
): Promise<RunResult> {
  const opts: Required<RunOptions> = {
    dryRun: options.dryRun ?? false,
    lang: options.lang ?? "ar",
  };
  const startedAt = new Date().toISOString();
  const steps: StepResult[] = [];

  for (const step of template.steps) {
    const result = await runStep(step, data, opts);
    steps.push(result);
    if (!result.ok) {
      return {
        templateId: template.id,
        ok: false,
        dryRun: opts.dryRun,
        lang: opts.lang,
        steps,
        startedAt,
        finishedAt: new Date().toISOString(),
        error: `Step ${step.id} failed: ${result.message}`,
      };
    }
  }

  return {
    templateId: template.id,
    ok: true,
    dryRun: opts.dryRun,
    lang: opts.lang,
    steps,
    startedAt,
    finishedAt: new Date().toISOString(),
  };
}

/** Convenience: load by id, then run. */
export async function runTemplateById(
  templateId: string,
  data: RunData = {},
  options: RunOptions = {},
): Promise<RunResult> {
  const template = loadTemplate(templateId);
  return runTemplate(template, data, options);
}
