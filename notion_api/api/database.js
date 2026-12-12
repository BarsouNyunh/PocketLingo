const NOTION_VERSION = "2022-06-28";
const DEFAULT_CATEGORIES_DB_ID = "4346c955-304f-817f-a1f9-f2d6a5882d62";
const DEFAULT_LESSONS_DB_ID = "4346c955-304f-81b1-a1f9-ee22b2e4a6db";
const DEFAULT_QUESTIONS_DB_ID = "4346c955-304f-81c3-8bea-dc6b37d2cec3";

function plainText(prop) {
  if (!prop) return "";
  const arr = prop.title || prop.rich_text || [];
  return arr.map((t) => t.plain_text || "").join("");
}

function selectValue(prop, fallback = "") {
  return prop?.select?.name || fallback;
}

async function queryAllPages(databaseId, token, body = {}) {
  const results = [];
  let cursor;
  do {
    const res = await fetch(`https://api.notion.com/v1/databases/${databaseId}/query`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Notion-Version": NOTION_VERSION,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ ...body, page_size: 100, ...(cursor ? { start_cursor: cursor } : {}) }),
    });
    if (!res.ok) {
      const errText = await res.text();
      throw new Error(`Notion API ${res.status}: ${errText}`);
    }
    const json = await res.json();
    results.push(...(json.results || []));
    cursor = json.has_more ? json.next_cursor : undefined;
  } while (cursor);
  return results;
}

function mapCategory(page) {
  const p = page.properties || {};
  let subcategories = [];
  const rawSubs = plainText(p["Sous-catégories JSON"]);
  if (rawSubs) {
    try {
      subcategories = JSON.parse(rawSubs);
    } catch {
      subcategories = [];
    }
  }
  return {
    id: plainText(p["Category ID"]),
    title: plainText(p["Titre"]),
    description: plainText(p["Description"]),
    icon: plainText(p["Icon"]) || "bookmark",
    color: plainText(p["Color"]) || "0xFF10B981",
    subcategories,
  };
}

function parseListField(prop) {
  const raw = plainText(prop).trim();
  if (!raw) return [];
  if (raw.startsWith("[")) {
    try {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) {
        return parsed.map((x) => String(x).trim()).filter(Boolean);
      }
    } catch {
      // Fallback to newline split if JSON syntax was edited informally in Notion
    }
  }
  return raw
    .split(/\r?\n/)
    .map((line) => line.replace(/^[-•*]\s*/, "").trim())
    .filter(Boolean);
}

function mapLesson(page) {
  const p = page.properties || {};
  return {
    id: plainText(p["Lesson ID"]) || page.id,
    title: plainText(p["Titre"]),
    categoryId: selectValue(p["Catégorie"]),
    subcategoryId: selectValue(p["Sous-catégorie"]) || null,
    level: selectValue(p["Niveau"], "B1–B2"),
    duration: plainText(p["Durée"]) || "3 min",
    objective: plainText(p["Objectif"]),
    rules: parseListField(p["Règles JSON"]),
    examples: parseListField(p["Exemples JSON"]),
    pitfalls: parseListField(p["Pièges JSON"]),
    order: typeof p["Ordre"]?.number === "number" ? p["Ordre"].number : 0,
  };
}

function mapQuestion(page) {
  const p = page.properties || {};
  const type = selectValue(p["Type"], "qcm");
  const base = {
    id: plainText(p["Code Question"]) || page.id,
    categoryId: selectValue(p["Catégorie"]),
    subcategoryId: selectValue(p["Sous-catégorie"]) || null,
    type,
    level: selectValue(p["Niveau"], "B1"),
    textSnippet: plainText(p["Texte à lire"]),
    prompt: plainText(p["Consigne"]),
    explanation: plainText(p["Explication"]),
  };

  if (type === "drag_drop") {
    const sentence = plainText(p["Phrase Drag & Drop"]);
    const rawWords = plainText(p["Mots Drag & Drop"]);
    const words = rawWords
      ? rawWords.split("|").map((w) => w.trim()).filter(Boolean)
      : sentence.split(/\s+/).filter(Boolean);
    return {
      ...base,
      words,
      correctSentence: sentence || words.join(" "),
    };
  }

  const options = [
    plainText(p["Option 1"]),
    plainText(p["Option 2"]),
    plainText(p["Option 3"]),
    plainText(p["Option 4"]),
  ].filter((o) => o.length > 0);

  const idx = typeof p["Index Réponse"]?.number === "number" ? p["Index Réponse"].number : 0;
  return {
    ...base,
    options,
    correctAnswerIndex: Math.min(Math.max(idx, 0), Math.max(options.length - 1, 0)),
  };
}

export default async function handler(req, res) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
  if (req.method === "OPTIONS") return res.status(204).end();

  const token = process.env.NOTION_TOKEN;
  if (!token) {
    return res.status(503).json({
      error: "NOTION_TOKEN environment variable is not configured on Vercel.",
    });
  }

  const categoriesDbId = process.env.NOTION_CATEGORIES_DB_ID || DEFAULT_CATEGORIES_DB_ID;
  const lessonsDbId = process.env.NOTION_LESSONS_DB_ID || DEFAULT_LESSONS_DB_ID;
  const questionsDbId = process.env.NOTION_QUESTIONS_DB_ID || DEFAULT_QUESTIONS_DB_ID;

  try {
    const [catPages, lessonPages, qPages] = await Promise.all([
      queryAllPages(categoriesDbId, token, {
        sorts: [{ property: "Ordre", direction: "ascending" }],
      }),
      queryAllPages(lessonsDbId, token, {
        filter: { property: "Actif", checkbox: { equals: true } },
        sorts: [{ property: "Ordre", direction: "ascending" }],
      }).catch(() => []),
      queryAllPages(questionsDbId, token, {
        filter: { property: "Actif", checkbox: { equals: true } },
      }),
    ]);

    const categories = catPages.map(mapCategory).filter((c) => c.id);
    const lessons = lessonPages.map(mapLesson).filter((l) => l.id && l.title);
    const questions = qPages.map(mapQuestion).filter((q) => q.categoryId);

    res.setHeader("Cache-Control", "public, s-maxage=60, stale-while-revalidate=300");
    return res.status(200).json({ categories, lessons, questions });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
}
