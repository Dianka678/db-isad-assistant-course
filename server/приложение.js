import pg from 'pg';
import { printRecommendations } from './учебные-профили.js';

const [command, ...words] = process.argv.slice(2);
const owner = 'demo-student';
const conversation = '00000000-0000-4000-8000-000000000002';

async function answer(db, term) {
  // Порядок по id разрешает ничью при одинаковом ранге.
  const { rows } = await db.query(`
    SELECT d.portal_file_id, d.material_id, d.version, d.title, ch.page, ch.content
    FROM chunks ch JOIN documents d ON d.id = ch.document_id
    WHERE ch.search @@ plainto_tsquery('russian', $1)
    ORDER BY ts_rank(ch.search, plainto_tsquery('russian', $1)) DESC, ch.id
    LIMIT 1`, [term]);
  if (!rows.length) {
    console.log('По этому запросу фрагментов нет.');
    return;
  }
  const source = rows[0];
  await db.query('CALL save_rag_answer($1,$2,$3,$4,$5,$6,$7)', [
    conversation, owner, term, source.content, 'search', 0, JSON.stringify(rows),
  ]);
  console.log(source.content);
  console.log(`[1] ${source.title}, версия ${source.version}, стр. ${source.page}`);
}

async function main() {
  if (command === 'recommend') return printRecommendations(words[0]);
  if (command !== 'ask' || !words.join(' ').trim()) {
    throw new Error('Команды: ask <поисковая фраза> | recommend <analyst|developer>');
  }
  const db = new pg.Client();
  await db.connect();
  try {
    await answer(db, words.join(' '));
  } finally {
    await db.end();
  }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
