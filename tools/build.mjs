#!/usr/bin/env node
// Builds dist/: the theme file, and beside it the folder moonlit/ with the two films it shows.
import { copyFileSync, mkdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const used = [...new Set([...readFileSync(join(root, 'src/moonlit.css'), 'utf8').matchAll(/url\(moonlit\/([\w.-]+)\)/g)].map((m) => m[1]))];
mkdirSync(join(root, 'dist/moonlit'), { recursive: true });
copyFileSync(join(root, 'src/moonlit.css'), join(root, 'dist/moonlit.theme.css'));
for (const f of used) copyFileSync(join(root, 'theme/petals', f), join(root, 'dist/moonlit', f));
console.log('dist/ written: moonlit.theme.css,', used.map((f) => `moonlit/${f} (${Math.round(statSync(join(root, 'dist/moonlit', f)).size / 1024)} KB)`).join(', '));
