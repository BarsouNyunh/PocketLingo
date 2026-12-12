const NOTION_VERSION = "2022-06-28";
const DEFAULT_QUESTIONS_DB_ID = "4346c955-304f-81c3-8bea-dc6b37d2cec3";

export default async function handler(req, res) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  const token = process.env.NOTION_TOKEN;
  const questionsDbId = process.env.NOTION_QUESTIONS_DB_ID || DEFAULT_QUESTIONS_DB_ID;

  let version = "notion-unconfigured";
  if (token) {
    try {
      const r = await fetch(`https://api.notion.com/v1/databases/${questionsDbId}/query`, {
        method: "POST",
        headers: {
          Authorization: `Bearer ${token}`,
          "Notion-Version": NOTION_VERSION,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          page_size: 1,
          sorts: [{ timestamp: "last_edited_time", direction: "descending" }],
        }),
      });
      if (r.ok) {
        const data = await r.json();
        version = data.results?.[0]?.last_edited_time || new Date().toISOString();
      }
    } catch {
      version = "notion-error";
    }
  }

  res.setHeader("Cache-Control", "public, s-maxage=30, stale-while-revalidate=120");
  return res.status(200).json({
    database_version: version,
    source: "notion",
    database_path: "/data/database.json",
  });
}
