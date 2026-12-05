#!/usr/bin/env node
// Generates one Tana custom.css fragment per theme from ../themes.js
// Output: themes/<id>.css  +  themes/index.tsv (id \t mode \t name)
'use strict';
const fs = require('fs'), path = require('path');
const { THEMES } = require(path.join(__dirname, '..', 'themes.js'));
const out = path.join(__dirname, 'themes');
fs.mkdirSync(out, { recursive: true });
const index = [];
for (const t of Object.values(THEMES)) {
  const sel = t.mode === 'light' ? 'html.isLightMode' : 'html.isDarkMode';
  const vars = Object.entries(t.vars || {});
  let css = `/* Tana theme: ${t.name} (${t.mode}) — generated from tana-themer/themes.js */\n`;
  if (!vars.length) css += `/* Tana default — no overrides */\n`;
  else css += `${sel} {\n${vars.map(([k, v]) => `  ${k}: ${v};`).join('\n')}\n}\n`;
  fs.writeFileSync(path.join(out, `${t.id}.css`), css);
  index.push([t.id, t.mode, t.name].join('\t'));
}
fs.writeFileSync(path.join(out, 'index.tsv'), index.join('\n') + '\n');
console.log(`Wrote ${index.length} themes to ${out}`);
