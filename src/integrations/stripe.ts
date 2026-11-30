/**
 * stripe.ts — Stripe (payments & invoices).
 * Stub with the real call shape: validates the secret key and returns
 * simulated data in this starter. Never log the key.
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
      `Stripe: missing environment variable ${name}. ` +
        `Copy .env.example to .env and fill it in.`,
    );
  }
  return value;
}

export interface PaymentSummary {
  id: string;
  amount: number;
  currency: string;
  customerEmail?: string;
  status: string;
}

export async function getRecentPayments(
  limit = 5,
  options: { dryRun?: boolean } = {},
): Promise<IntegrationResult> {
  if (!options.dryRun) requireEnv("STRIPE_SECRET_KEY");

  // TODO (live mode): use the Stripe SDK / API:
  //   GET https://api.stripe.com/v1/payment_intents?limit={limit}
  //   with Authorization: Bearer <STRIPE_SECRET_KEY>
  // and map the response to PaymentSummary[].

  const sample: PaymentSummary[] = [
    { id: "pi_sample_1", amount: 2500, currency: "usd", customerEmail: "customer@example.com", status: "succeeded" },
  ];
  return {
    ok: true,
    message: options.dryRun
      ? `[dry-run] Stripe: ${sample.length} recent payment(s) (simulated)`
      : `Stripe (simulated): ${sample.length} recent payment(s)`,
    detail: { payments: sample.slice(0, limit), note: "Set LIVE_MODE to read for real." },
  };
}

export async function getInvoiceStatus(
  invoiceId: string,
  options: { dryRun?: boolean } = {},
): Promise<IntegrationResult> {
  if (!invoiceId) throw new Error("Stripe: invoiceId is required.");
  if (!options.dryRun) requireEnv("STRIPE_SECRET_KEY");

  // TODO (live mode): GET https://api.stripe.com/v1/invoices/{invoiceId}
  // with Authorization: Bearer <STRIPE_SECRET_KEY>.

  return {
    ok: true,
    message: `Stripe invoice ${invoiceId}: status "open" (simulated)`,
    detail: { invoiceId, status: "open", amountDue: 0, note: "Set LIVE_MODE to read for real." },
  };
}
