#!/usr/bin/env node
/**
 * index.ts — CLI for Abdfaith Automate.
 *
 *   npm run dev -- list
 *   npm run dev -- run <template-id> [--data '{"name":"سارة"}'] [--dry-run] [--lang ar|en]
 *
 * No secrets are read here; integrations read their own env keys.
 */
import { runTemplateById } from "./engine";
import { listTemplates, loadTemplate } from "./templates";
import type { Language, RunData } from "./types";

function usage(): void {
  console.log(`
Abdfaith Automate — أتمتة بصرية للجميع

Usage:
  abdfaith-automate list
  abdfaith-automate run <template-id> [--data '{"name":"سارة","phone":"+962..."}'] [--dry-run] [--lang ar|en]

Examples:
  npm run dev -- list
  npm run dev -- run welcome-message --dry-run
  npm run dev -- run lead-capture-whatsapp --data '{"name":"سارة","phone":"+962700000000","source":"Instagram"}'
`);
}

function parseArgs(argv: string[]): {
  command: string;
  templateId?: string;
  data: RunData;
  dryRun: boolean;
  lang: Language;
} {
  const [command = "", templateId] = argv;
  let data: RunData = {};
  let dryRun = false;
  let lang: Language = "ar";

  for (let i = 2; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === "--dry-run") dryRun = true;
    else if (arg === "--data" && argv[i + 1]) {
      try {
        data = JSON.parse(argv[++i]) as RunData;
      } catch {
        console.error("Error: --data must be valid JSON.");
        process.exit(1);
      }
    } else if (arg === "--lang" && argv[i + 1]) {
      const value = argv[++i];
      if (value === "ar" || value === "en") lang = value;
      else {
        console.error('Error: --lang must be "ar" or "en".');
        process.exit(1);
      }
    }
  }
  return { command, templateId, data, dryRun, lang };
}

async function main(): Promise<void> {
  const args = process.argv.slice(2);
  if (args.length === 0 || args[0] === "--help" || args[0] === "-h") {
    usage();
    return;
  }

  const { command, templateId, data, dryRun, lang } = parseArgs(args);

  if (command === "list") {
    const templates = listTemplates();
    console.log(`\n${templates.length} templates — القوالب:\n`);
    for (const t of templates) {
      console.log(`  ${t.id}`);
      console.log(`    ${t.name_ar} / ${t.name_en}`);
      console.log(`    ${t.description_ar}`);
      console.log(`    Trigger: ${t.trigger.description_en} | Steps: ${t.steps.length} | ${t.integrations.join(", ")}\n`);
    }
    return;
  }

  if (command === "run") {
    const id = templateId;
    if (!id) {
      console.error("Error: provide a template id. Run `list` to see them.");
      process.exit(1);
    }
    const template = loadTemplate(id);
    console.log(
      `\nRunning: ${template.name_ar} / ${template.name_en}${dryRun ? "  [dry-run — nothing will be sent]" : ""}\n`,
    );
    const result = await runTemplateById(id, data, { dryRun, lang });
    for (const step of result.steps) {
      console.log(`  ${step.ok ? "✓" : "✗"} ${step.stepId} (${step.integration}.${step.action}) — ${step.message}`);
    }
    console.log(result.ok ? "\n✓ Done — تم بنجاح.\n" : `\n✗ Failed: ${result.error}\n`);
    process.exit(result.ok ? 0 : 1);
  }

  console.error(`Unknown command: ${command}`);
  usage();
  process.exit(1);
}

main().catch((error) => {
  console.error("Error:", error instanceof Error ? error.message : error);
  process.exit(1);
});
