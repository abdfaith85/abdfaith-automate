/** Shared types for Abdfaith Automate. Original design. */

export type IntegrationName =
  | "whatsapp"
  | "telegram"
  | "sheets"
  | "gmail"
  | "stripe";

export type Language = "ar" | "en";

/** One step inside a template. Extra fields are action parameters. */
export interface TemplateStep {
  id: string;
  integration: IntegrationName;
  action: string;
  /** Human-readable label, Arabic first. */
  label_ar: string;
  label_en: string;
  /** Message / subject / body templates — {{placeholders}} are rendered. */
  message_ar?: string;
  message_en?: string;
  subject_ar?: string;
  subject_en?: string;
  /** Free-form action parameters, e.g. sheet name, columns, delay. */
  params?: Record<string, unknown>;
}

export interface TemplateTrigger {
  type: string;
  description_ar: string;
  description_en: string;
  /** e.g. "09:00" for scheduled, "1h" for delayed triggers. */
  schedule?: string;
}

export interface AutomationTemplate {
  id: string;
  name_ar: string;
  name_en: string;
  description_ar: string;
  description_en: string;
  category: string;
  /** Integrations this template uses, in step order. */
  integrations: IntegrationName[];
  trigger: TemplateTrigger;
  steps: TemplateStep[];
}

export interface RunOptions {
  dryRun?: boolean;
  lang?: Language;
}

export interface StepResult {
  stepId: string;
  integration: IntegrationName;
  action: string;
  ok: boolean;
  message: string;
  detail?: unknown;
}

export interface RunResult {
  templateId: string;
  ok: boolean;
  dryRun: boolean;
  lang: Language;
  steps: StepResult[];
  startedAt: string;
  finishedAt: string;
  error?: string;
}

/** Arbitrary input data for a run, e.g. { name, phone, amount }. */
export type RunData = Record<string, string | number | boolean>;
