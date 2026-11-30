/**
 * sheets.ts — Google Sheets (service account).
 * Stub with the real call shape: validates env keys and the row shape,
 * and (in this starter) logs the row instead of writing it.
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
      `Sheets: missing environment variable ${name}. ` +
        `Copy .env.example to .env and fill it in.`,
    );
  }
  return value;
}

export async function appendRow(
  values: (string | number)[],
  options: { dryRun?: boolean; sheet?: string; spreadsheetId?: string } = {},
): Promise<IntegrationResult> {
  if (!values.length) throw new Error("Sheets: row values are required.");
  const sheet = options.sheet ?? "Leads";
  const spreadsheetId = options.dryRun
    ? "dry-run"
    : (options.spreadsheetId ?? requireEnv("GOOGLE_SHEETS_ID"));

  if (options.dryRun) {
    return {
      ok: true,
      message: `[dry-run] Sheets append to "${sheet}": ${values.join(" | ")}`,
      detail: { spreadsheetId, sheet, values },
    };
  }

  // TODO (live mode): authenticate with the service account from
  // GOOGLE_SERVICE_ACCOUNT_JSON, then POST to
  // https://sheets.googleapis.com/v4/spreadsheets/{spreadsheetId}/values/{sheet}!A1:append
  // with { values: [values] } and valueInputOption=USER_ENTERED.

  return {
    ok: true,
    message: `Sheets (simulated) append to "${sheet}": ${values.join(" | ")}`,
    detail: { spreadsheetId, sheet, values, note: "Set LIVE_MODE to write for real." },
  };
}

export async function readRows(options: { dryRun?: boolean } = {}): Promise<IntegrationResult> {
  if (options.dryRun) {
    return { ok: true, message: "[dry-run] Sheets read: 0 rows (simulated)", detail: { rows: [] } };
  }
  requireEnv("GOOGLE_SHEETS_ID");
  // TODO (live mode): GET the sheet values via the Sheets API.
  return { ok: true, message: "Sheets (simulated) read: 0 rows", detail: { rows: [] } };
}
