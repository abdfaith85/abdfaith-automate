/**
 * whatsapp.ts — WhatsApp Business Cloud API (Meta).
 * Stub with the real call shape: validates env keys, builds the real
 * request, and (in this starter) logs it instead of sending.
 * To go live, replace the TODO block with the fetch() call below it.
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
      `WhatsApp: missing environment variable ${name}. ` +
        `Copy .env.example to .env and fill it in.`,
    );
  }
  return value;
}

export async function sendWhatsAppMessage(
  to: string,
  text: string,
  options: { dryRun?: boolean } = {},
): Promise<IntegrationResult> {
  if (!to) throw new Error("WhatsApp: recipient phone number (to) is required.");
  if (!text) throw new Error("WhatsApp: message text is required.");

  const phoneId = options.dryRun
    ? "dry-run"
    : requireEnv("WHATSAPP_PHONE_ID");
  const token = options.dryRun ? "dry-run" : requireEnv("WHATSAPP_TOKEN");

  const payload = {
    messaging_product: "whatsapp",
    recipient_type: "individual",
    to,
    type: "text",
    text: { preview_url: false, body: text },
  };

  if (options.dryRun) {
    return {
      ok: true,
      message: `[dry-run] WhatsApp to ${to}: ${text.slice(0, 80)}${text.length > 80 ? "…" : ""}`,
      detail: { phoneId, payload },
    };
  }

  // TODO (live mode): uncomment to send for real.
  // const res = await fetch(
  //   `https://graph.facebook.com/v21.0/${phoneId}/messages`,
  //   {
  //     method: "POST",
  //     headers: {
  //       Authorization: `Bearer ${token}`,
  //       "Content-Type": "application/json",
  //     },
  //     body: JSON.stringify(payload),
  //   },
  // );
  // if (!res.ok) throw new Error(`WhatsApp API error ${res.status}: ${await res.text()}`);
  // const data = await res.json();
  // return { ok: true, message: `WhatsApp sent to ${to}`, detail: data };

  // Starter behaviour: same request, simulated delivery.
  void token;
  return {
    ok: true,
    message: `WhatsApp (simulated) to ${to}: ${text.slice(0, 80)}${text.length > 80 ? "…" : ""}`,
    detail: { phoneId, payload, note: "Set LIVE_MODE to send for real." },
  };
}
