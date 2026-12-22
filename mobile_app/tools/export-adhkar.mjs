import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const toolDirectory = path.dirname(fileURLToPath(import.meta.url));
const appRoot = path.resolve(toolDirectory, '..');
const inputPath = path.resolve(appRoot, '..', 'data.js');
const outputPath = path.resolve(appRoot, 'assets', 'data', 'adhkar.json');

const source = fs.readFileSync(inputPath, 'utf8');
const sandbox = { window: Object.create(null) };

vm.createContext(sandbox);
new vm.Script(source, { filename: inputPath }).runInContext(sandbox, {
  timeout: 1000,
});

const items = sandbox.window.ADHKAR;
if (!Array.isArray(items)) {
  throw new Error('ADHKAR must be an array.');
}

const allowedCategories = new Set([
  'morning',
  'evening',
  'sleep',
  'travel',
  'daily',
  'prayer',
  'general',
]);
const ids = new Set();

for (const [index, item] of items.entries()) {
  if (!item || typeof item !== 'object') {
    throw new Error(`Invalid item at index ${index}.`);
  }
  if (typeof item.id !== 'string' || !item.id.trim()) {
    throw new Error(`Invalid id at index ${index}.`);
  }
  if (ids.has(item.id)) {
    throw new Error(`Duplicate id: ${item.id}`);
  }
  ids.add(item.id);

  if (
    !Array.isArray(item.categories) ||
    item.categories.length === 0 ||
    item.categories.some((category) => !allowedCategories.has(category))
  ) {
    throw new Error(`Invalid categories: ${item.id}`);
  }

  for (const field of ['title', 'text', 'source']) {
    if (typeof item[field] !== 'string' || !item[field].trim()) {
      throw new Error(`Invalid ${field}: ${item.id}`);
    }
  }

  if (!Number.isInteger(item.target) || item.target < 1) {
    throw new Error(`Invalid target: ${item.id}`);
  }
  if (item.instruction !== undefined && typeof item.instruction !== 'string') {
    throw new Error(`Invalid instruction: ${item.id}`);
  }
}

const document = {
  schemaVersion: 1,
  locale: 'ar',
  items,
};

fs.mkdirSync(path.dirname(outputPath), { recursive: true });
fs.writeFileSync(outputPath, `${JSON.stringify(document, null, 2)}\n`, 'utf8');

const decoded = JSON.parse(fs.readFileSync(outputPath, 'utf8'));
if (JSON.stringify(decoded) !== JSON.stringify(document)) {
  throw new Error('JSON round-trip verification failed.');
}

console.log(`Exported ${items.length} items without data loss.`);
