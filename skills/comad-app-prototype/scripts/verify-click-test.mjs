#!/usr/bin/env node
/* verify-click-test.mjs <prototype.html> [--tab "<selector>"] [--screen "<selector>"] [--shot out.png]
   comad-app-prototype 의 3항 click-test (헤드리스 Chromium, playwright 글로벌 절대경로 import):
     1) 진입     — 페이지 로드, console error 0, 본문이 비어 있지 않음
     2) 탭 전환  — 탭 요소를 차례로 클릭해 활성 화면이 실제로 바뀌는지 (DOM 상태 diff)
     3) 주석     — annotation 요소가 1개 이상 렌더되는지 (없으면 WARN, 실패 아님)
   규약(기본 셀렉터): 탭 = [data-tab] | .tab | nav button ; 화면 = [data-screen] | .screen ;
                    주석 = [data-annotation] | .annotation
   exit 0 = PASS, 1 = FAIL. 결과는 JSON 한 줄 + 사람용 요약. */
import { chromium } from 'playwright';
import { resolve } from 'node:path';
import { existsSync } from 'node:fs';

const args = process.argv.slice(2);
const file = args.find(a => !a.startsWith('--'));
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args[i + 1] : d; };
if (!file || !existsSync(file)) { console.error('usage: verify-click-test.mjs <prototype.html> [--tab sel] [--screen sel] [--shot out.png]'); process.exit(1); }
const TAB = opt('--tab', '[data-tab], .tab, nav button');
const SCREEN = opt('--screen', '[data-screen], .screen');
const ANNO = opt('--annotation', '[data-annotation], .annotation');
const SHOT = opt('--shot', null);

const result = { file, entry: 'FAIL', tabs: 'SKIP', annotations: 'WARN', errors: [], detail: {} };
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
page.on('console', m => { if (m.type() === 'error') result.errors.push(m.text()); });
page.on('pageerror', e => result.errors.push(String(e)));
try {
  await page.goto('file://' + resolve(file), { waitUntil: 'load' });
  await page.waitForTimeout(300);
  const bodyLen = (await page.evaluate(() => document.body.innerText.trim().length));
  result.detail.bodyChars = bodyLen;
  result.entry = (bodyLen > 0 && result.errors.length === 0) ? 'PASS' : 'FAIL';

  // 활성 화면 시그니처: 보이는 screen 들의 id/class + 활성 탭 class
  const signature = async () => page.evaluate((s) => {
    const vis = [...document.querySelectorAll(s)].filter(el => { const r = el.getBoundingClientRect(); const cs = getComputedStyle(el); return r.width > 0 && r.height > 0 && cs.visibility !== 'hidden' && cs.opacity !== '0'; });
    const key = el => el.dataset.screen || el.dataset.tab || el.id || (el.innerText || '').trim().slice(0, 80) || el.className;
    return vis.map(key).join('|') + '::' + [...document.querySelectorAll('[aria-selected="true"], .active, .is-active')].map(key).join('|');
  }, SCREEN);

  const tabs = await page.$$(TAB);
  result.detail.tabCount = tabs.length;
  if (tabs.length >= 2) {
    const sigs = new Set([await signature()]);
    let changed = 0;
    for (const t of tabs) {
      try { await t.click({ timeout: 2000 }); await page.waitForTimeout(250); } catch (e) { result.errors.push('tab click failed: ' + e.message); continue; }
      const s = await signature(); if (!sigs.has(s)) changed++; sigs.add(s);
    }
    result.detail.tabTransitions = changed;
    result.tabs = changed >= 1 ? 'PASS' : 'FAIL';
  } else if (tabs.length === 1) { result.tabs = 'SKIP'; result.detail.note = 'single tab — 전환 검사 생략'; }

  const annos = await page.$$(ANNO);
  result.detail.annotationCount = annos.length;
  result.annotations = annos.length > 0 ? 'PASS' : 'WARN';
  if (SHOT) { await page.screenshot({ path: SHOT, fullPage: true }); result.detail.screenshot = SHOT; }
} catch (e) { result.errors.push(String(e)); }
await browser.close();
const fail = result.entry !== 'PASS' || result.tabs === 'FAIL' || result.errors.length > 0;
console.log(JSON.stringify(result));
console.log(`entry=${result.entry} tabs=${result.tabs} annotations=${result.annotations} errors=${result.errors.length} → ${fail ? 'FAIL' : 'PASS'}`);
process.exit(fail ? 1 : 0);
