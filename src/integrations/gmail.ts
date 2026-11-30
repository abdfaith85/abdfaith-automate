/**
 * gmail.ts — Gmail (SMTP with an app password).
 * Stub with the real call shape: validates env keys and the message,
 * and (in this starter) logs it instead of sending.
 * No secrets are hard-coded here — keys come from process.env only.
 */

export interface IntegrationResult {
  ok: boolean;
  message: string;
  detail?: unknown;
}

function requireEnv(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(
      `Gmail: missing environment variable ${name}. ` +
        `Copy .env.example to .env and fill it in.`,
    );
  }
  return value;
}

export async function sendEmail(
  to: string,
  subject: string,
  body: string,
  options: { dryRun?: boolean } = {},
): Promise<IntegrationResult> {
  if (!to) throw new Error("Gmail: recipient email (to) is required.");
  if (!subject) throw new Error("Gmail: email subject is required.");

  const user = options.dryRun ? "dry-run" : requireEnv("GMAIL_USER");
  if (!options.dryRun) requireEnv("GMAIL_APP_PASSWORD");

  if (options.dryRun) {
    return {
      ok: true,
      message: `[dry-run] Email to ${to}: "${subject}"`,
      detail: { from: user, to, subject, body: body.slice(0, 200) },
    };
  }

  // TODO (live mode): send via SMTP (e.g. nodemailer) to smtp.gmail.com:465
  // using GMAIL_USER + GMAIL_APP_PASSWORD (an app password, never the
  // normal account password).

  return {
    ok: true,
    message: `Email (simulated) to ${to}: "${subject}"`,
    detail: { from: user, to, subject, note: "Set LIVE_MODE to send for real." },
  };
}
