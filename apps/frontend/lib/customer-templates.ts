import { parseMenuTemplateId, type MenuTemplateId } from "@/lib/menu-template";

export const CUSTOMER_TEMPLATES = [
  {
    id: "classic",
    name: "Original",
    folder: "original",
  },
  {
    id: "luxury-editorial",
    name: "Luxury Editorial",
    folder: "luxury-editorial",
  },
] as const;

export const DEFAULT_CUSTOMER_TEMPLATE_ID: MenuTemplateId = "classic";
export const APPLIED_CUSTOMER_TEMPLATE_ID: MenuTemplateId = "classic";

export function getCustomerTemplate(id: string | null | undefined) {
  const templateId = parseMenuTemplateId(id);
  return CUSTOMER_TEMPLATES.find((template) => template.id === templateId) ?? CUSTOMER_TEMPLATES[0];
}

export function resolveAppliedCustomerTemplate(id: string | null | undefined): MenuTemplateId {
  const requested = parseMenuTemplateId(id);
  if (requested === "luxury-editorial") return "luxury-editorial";
  return APPLIED_CUSTOMER_TEMPLATE_ID;
}
