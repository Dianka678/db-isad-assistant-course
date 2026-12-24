import { randomBytes } from 'node:crypto';
import { writeFileSync } from 'node:fs';

const file = new URL('../.env', import.meta.url);
try {
  writeFileSync(file, `DB_PASSWORD=${randomBytes(24).toString('hex')}\n`, { flag: 'wx', mode: 0o600 });
  console.log('Локальный пароль сохранён в .env');
} catch (error) {
  if (error.code !== 'EEXIST') throw error;
  console.log('Используется существующий .env');
}
