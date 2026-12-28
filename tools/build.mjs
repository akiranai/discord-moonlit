#!/usr/bin/env node
// Builds dist/moonlit.theme.css: src/moonlit.css with the films of theme/petals/ written into the
// file itself, so the theme is one file.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const css = readFileSync(join(root, 'src/moonlit.css'), 'utf8').replace(/url\((petals):([\w.-]+)\)/g, (m, dir, name) =>
  `url("data:image/${name.split('.').pop()};base64,${readFileSync(join(root, 'theme', dir, name)).toString('base64')}")`);
mkdirSync(join(root, 'dist'), { recursive: true });
writeFileSync(join(root, 'dist/moonlit.theme.css'), css);
console.log(`dist/moonlit.theme.css written (${(css.length / 1048576).toFixed(1)} MB)`);
