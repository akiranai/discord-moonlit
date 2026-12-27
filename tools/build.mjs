#!/usr/bin/env node
// Builds dist/moonlit.theme.css: src/moonlit.css with the pictures (theme/night/, and the stars of
// theme/sky/ made by tools/bake-sky.mjs) written into the file itself, so the theme is one file.
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const types = { svg: 'image/svg+xml', webp: 'image/webp' };
const css = readFileSync(join(root, 'src/moonlit.css'), 'utf8').replace(/url\((sky|night):([\w.-]+)\)/g, (m, dir, name) =>
  `url("data:${types[name.split('.').pop()]};base64,${readFileSync(join(root, 'theme', dir, name)).toString('base64')}")`);
writeFileSync(join(root, 'dist/moonlit.theme.css'), css);
console.log(`dist/moonlit.theme.css written (${Math.round(css.length / 1024)} KB)`);
