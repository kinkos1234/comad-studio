#!/usr/bin/env node
/* export-png.mjs <input.html> [out.png] [--width 1440] [--height 900] [--full] [--scale 2] [--pdf out.pdf]
   HTML 인포그래픽을 헤드리스 Chromium 으로 PNG(+선택 PDF) 스냅. 웹폰트 로드(document.fonts.ready) 후 캡처.
   playwright 는 상위 skills 디렉터리에 설치. */
import { chromium } from 'playwright';
import { resolve } from 'node:path';
import { existsSync } from 'node:fs';

const args = process.argv.slice(2);
const pos = args.filter((a, i) => !a.startsWith('--') && !(i > 0 && args[i - 1].startsWith('--') && args[i - 1] !== '--full'));
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };
const input = pos[0];
if (!input || !existsSync(input)) { console.error('usage: export-png.mjs <input.html> [out.png] [--width N] [--height N] [--full] [--scale N] [--pdf out.pdf]'); process.exit(1); }
const out = pos[1] || input.replace(/\.html?$/i, '') + '.png';
const width = +opt('--width', 1440), height = +opt('--height', 900), scale = +opt('--scale', 2);
const full = args.includes('--full'); const pdf = opt('--pdf', null);

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: scale });
const errors = [];
page.on('console', m => { if (m.type() === 'error') errors.push(m.text()); });
await page.goto('file://' + resolve(input), { waitUntil: 'networkidle' });
await page.evaluate(() => document.fonts?.ready);
await page.waitForTimeout(200);
await page.screenshot({ path: out, fullPage: full });
if (pdf) await page.pdf({ path: pdf, width: `${width}px`, height: `${height}px`, printBackground: true });
await browser.close();
console.log(JSON.stringify({ input, png: out, pdf, width, height, scale, full, consoleErrors: errors.length }));
if (errors.length) { console.error('console errors:\n' + errors.join('\n')); process.exit(2); }
