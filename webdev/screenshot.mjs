#!/usr/bin/env node
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import fs from 'node:fs';

const url = process.argv[2] || 'http://127.0.0.1:8090';
const outPrefix = process.argv[3] || path.join('webdev', 'workspace', 'preview');
const useBrave = process.argv.includes('--brave');

const bundleRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const searchPaths = [
  path.join(process.cwd(), 'package.json'),
  path.join(bundleRoot, 'bin', 'webdev-tools', 'package.json'),
];

let chromium;
for (const pkgPath of searchPaths) {
  if (fs.existsSync(pkgPath)) {
    try {
      const req = createRequire(pkgPath);
      ({ chromium } = req('playwright'));
      if (chromium) break;
    } catch {}
  }
}

if (!chromium) {
  console.error('[ERR] playwright module not found in project or bin/webdev-tools/node_modules.');
  process.exit(1);
}

const launchOpts = { headless: true };
if (useBrave) {
  const braveBin = process.env.BRAVE_PATH;
  if (!braveBin || !fs.existsSync(braveBin)) {
    console.error('[ERR] --brave requested, but BRAVE_PATH is missing.');
    process.exit(1);
  }
  launchOpts.executablePath = braveBin;
  launchOpts.args = ['--no-first-run', '--disable-gpu'];
}

const browser = await chromium.launch(launchOpts);
try {
  const desktop = await browser.newPage({ viewport: { width: 1440, height: 900 } });
  await desktop.goto(url, { waitUntil: 'networkidle', timeout: 30000 });
  const desktopPath = `${outPrefix}-desktop.png`;
  await desktop.screenshot({ path: desktopPath, fullPage: true });

  const mobile = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true });
  await mobile.goto(url, { waitUntil: 'networkidle', timeout: 30000 });
  const mobilePath = `${outPrefix}-mobile.png`;
  await mobile.screenshot({ path: mobilePath, fullPage: true });

  console.log(JSON.stringify({ engine: useBrave ? 'brave' : 'chromium', desktop: desktopPath, mobile: mobilePath }));
} finally {
  await browser.close();
}