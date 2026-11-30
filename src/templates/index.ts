/** Template registry — loads the JSON templates in this folder. */
import type { AutomationTemplate } from "../types";
import abandonedCart from "./abandoned-cart.json";
import appointmentReminder from "./appointment-reminder.json";
import dailySalesReport from "./daily-sales-report.json";
import invoiceReminder from "./invoice-reminder.json";
import leadCaptureWhatsapp from "./lead-capture-whatsapp.json";
import orderNotification from "./order-notification.json";
import reviewRequest from "./review-request.json";
import socialPostScheduler from "./social-post-scheduler.json";
import supportTriage from "./support-triage.json";
import welcomeMessage from "./welcome-message.json";

const TEMPLATES: AutomationTemplate[] = [
  leadCaptureWhatsapp as AutomationTemplate,
  orderNotification as AutomationTemplate,
  invoiceReminder as AutomationTemplate,
  socialPostScheduler as AutomationTemplate,
  welcomeMessage as AutomationTemplate,
  appointmentReminder as AutomationTemplate,
  abandonedCart as AutomationTemplate,
  reviewRequest as AutomationTemplate,
  dailySalesReport as AutomationTemplate,
  supportTriage as AutomationTemplate,
];

export function listTemplates(): AutomationTemplate[] {
  return [...TEMPLATES];
}

export function loadTemplate(id: string): AutomationTemplate {
  const template = TEMPLATES.find((t) => t.id === id);
  if (!template) {
    throw new Error(
      `Unknown template: ${id}. Run "list" to see the available templates.`,
    );
  }
  return template;
}
