/**
 * telegram.ts — Telegram Bot API.
 * Stub with the real call shape: validates env keys, builds the real
 * request, and (in this starter) logs it instead of sending.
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
      `Telegram: missing environment variable ${name}. ` +
        `Copy .env.example to .env and fill it in.`,
    );
  }
  return value;
}

export async function sendTelegramMessage(
  text: string,
  options: { dryRun?: boolean; chatId?: string } = {},
): Promise<IntegrationResult> {
  if (!text) throw new Error("Telegram: message text is required.");

  const chatId = options.chatId ?? process.env.TELEGRAM_CHAT_ID ?? "";
  const token = options.dryRun ? "dry-run" : requireEnv("TELEGRAM_BOT_TOKEN");
  if (!options.dryRun && !chatId) {
    throw new Error("Telegram: missing environment variable TELEGRAM_CHAT_ID.");
  }

  const payload = { chat_id: chatId || "dry-run", text };

  if (options.dryRun) {
    return {
      ok: true,
      message: `[dry-run] Telegram: ${text.slice(0, 80)}${text.length > 80 ? "…" : ""}`,
      detail: { payload },
    };
  }

  // TODO (live mode): uncomment to send for real.
  // const res = await fetch(`https://api.telegram.org/bot${token}/sendMessage`, {
  //   method: "POST",
  //   headers: { "Content-Type": "application/json" },
  //   body: JSON.stringify(payload),
  // });
  // if (!res.ok) throw new Error(`Telegram API error ${res.status}: ${await res.text()}`);
  // const data = await res.json();
  // return { ok: true, message: "Telegram message sent", detail: data };

  void token;
  return {
    ok: true,
    message: `Telegram (simulated): ${text.slice(0, 80)}${text.length > 80 ? "…" : ""}`,
    detail: { payload, note: "Set LIVE_MODE to send for real." },
  };
}
