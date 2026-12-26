type TranslateResult = {
  text: string;
  manual: boolean;
  warning?: string;
};

export async function resolveArabicField(
  english: string | null | undefined,
  arabic: string | null | undefined,
): Promise<TranslateResult> {
  const typed = typeof arabic === "string" ? arabic.trim() : "";
  if (typed) {
    return { text: typed, manual: true };
  }

  const source = (english ?? "").trim();
  if (!source) {
    return { text: "", manual: false };
  }

  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return {
      text: source,
      manual: false,
      warning: "Arabic translation skipped because GEMINI_API_KEY is not set",
    };
  }

  try {
    const translated = await translateEnglishToArabic(source, apiKey);
    if (!translated) {
      return {
        text: source,
        manual: false,
        warning: "Arabic translation failed; English was saved in the Arabic field",
      };
    }
    return { text: translated, manual: false };
  } catch {
    return {
      text: source,
      manual: false,
      warning: "Arabic translation failed; English was saved in the Arabic field",
    };
  }
}

async function translateEnglishToArabic(text: string, apiKey: string) {
  const models = ["gemini-2.0-flash", "gemini-1.5-flash"];
  for (const model of models) {
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                {
                  text: `Translate the following restaurant-menu English text into Arabic. Return only the Arabic translation with no quotes or extra commentary.\n\n${text}`,
                },
              ],
            },
          ],
        }),
      },
    );
    if (!response.ok) continue;
    const data = (await response.json()) as {
      candidates?: { content?: { parts?: { text?: string }[] } }[];
    };
    const translated = data.candidates?.[0]?.content?.parts?.[0]?.text?.trim();
    if (translated) return translated;
  }
  return null;
}

export function collectWarnings(...warnings: Array<string | undefined>) {
  const unique = [...new Set(warnings.filter(Boolean))] as string[];
  return unique.length ? unique.join(" ") : undefined;
}
