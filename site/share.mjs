// Takes the picture that is shown when somebody shares the site: the first
// screen of the page, once for each language, into public/img/. Run it after
// changing the first screen or its words:  node site/share.mjs [code…]
// With `apps` it takes the two pictures that stand in the phone when a browser
// runs no scripts:  node site/share.mjs apps
// It needs Chrome, Chromium or Edge; CHROME_PATH names one in an unusual place.
import { spawn } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { extname, join } from 'node:path';
import { address, build, here } from './build.mjs';
import { LANGUAGES } from './languages.mjs';

const PLACES = [process.env.CHROME_PATH, '/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', 'C:/Program Files/Google/Chrome/Application/chrome.exe', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'];
const TYPES = { '.html': 'text/html', '.css': 'text/css', '.js': 'text/javascript', '.svg': 'image/svg+xml', '.webp': 'image/webp', '.jpg': 'image/jpeg', '.png': 'image/png', '.woff2': 'font/woff2' };

/** Serves a built site as the host does. */
export async function serve(dir) {
  const server = createServer((request, response) => {
    const path = decodeURIComponent(new URL(request.url, 'http://site').pathname);
    const file = [path.endsWith('/') ? `${path}index.html` : path, `${path}.html`].map((one) => join(dir, one)).find((one) => one.startsWith(dir) && extname(one) && existsSync(one));
    response.writeHead(file ? 200 : 404, { 'content-type': TYPES[extname(file ?? '')] ?? 'text/plain' });
    response.end(file ? readFileSync(file) : '');
  });
  await new Promise((done) => { server.listen(0, '127.0.0.1', done); });
  return { url: `http://127.0.0.1:${server.address().port}`, close: () => server.close() };
}

/** Opens a browser without a window. `page` gives what is needed to take pictures. */
export async function browser() {
  const program = PLACES.find((one) => one && existsSync(one));
  if (!program) throw new Error('No browser found. Set CHROME_PATH to the full path of Chrome, Chromium or Edge.');
  const profile = mkdtempSync(join(tmpdir(), 'uttermade-browser-'));
  const child = spawn(program, ['--headless=new', '--no-first-run', '--hide-scrollbars', '--remote-debugging-port=0', `--user-data-dir=${profile}`, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
  const port = await new Promise((found, failed) => {
    let text = '';
    child.stderr.on('data', (part) => { text += part; const seen = /ws:\/\/127\.0\.0\.1:(\d+)/.exec(text); if (seen) found(seen[1]); });
    child.on('exit', () => failed(new Error('The browser stopped at once.')));
  });
  return {
    async page({ width, height, language, scale = 1, phone = false }) {
      const target = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
      const socket = new WebSocket(target.webSocketDebuggerUrl);
      await new Promise((open) => { socket.addEventListener('open', open, { once: true }); });
      let id = 0;
      const waiting = new Map();
      const heard = [];
      const messages = [];
      socket.addEventListener('message', ({ data }) => {
        const message = JSON.parse(data);
        if (message.id) { waiting.get(message.id)(message); waiting.delete(message.id); return; }
        if (message.method === 'Runtime.exceptionThrown') messages.push(message.params.exceptionDetails.exception?.description ?? message.params.exceptionDetails.text);
        if (message.method === 'Log.entryAdded' && message.params.entry.level === 'error') messages.push(`${message.params.entry.text} ${message.params.entry.url ?? ''}`);
        for (const one of heard.filter(({ method }) => method === message.method)) { heard.splice(heard.indexOf(one), 1); one.done(); }
      });
      const call = (method, params = {}) => new Promise((done, failed) => {
        id += 1;
        waiting.set(id, ({ result, error }) => (error ? failed(new Error(`${method}: ${error.message}`)) : done(result)));
        socket.send(JSON.stringify({ id, method, params }));
      });
      await call('Page.enable'); await call('Runtime.enable'); await call('Log.enable');
      await call('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: scale, mobile: phone });
      const { userAgent } = await call('Browser.getVersion');
      await call('Emulation.setUserAgentOverride', { userAgent, acceptLanguage: language });
      await call('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-reduced-motion', value: 'reduce' }] });
      const evaluate = async (expression) => {
        const { result, exceptionDetails } = await call('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
        if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
        return result.value;
      };
      return {
        messages, evaluate, call,
        async open(url) {
          const loaded = new Promise((done) => { heard.push({ method: 'Page.loadEventFired', done }); });
          await call('Page.navigate', { url });
          await loaded;
          await evaluate(`document.fonts.ready.then(() => new Promise((done) => { const look = () => document.documentElement.classList.contains('ready') ? setTimeout(done, 120) : setTimeout(look, 30); look(); }))`);
        },
        async picture(file, { whole = false, of } = {}) {
          const clip = of ? { ...(await evaluate(`(({ x, y, width, height }) => ({ x: x + scrollX, y: y + scrollY, width, height }))(document.querySelector('${of}').getBoundingClientRect())`)), scale: 1 } : whole ? await evaluate('({ x: 0, y: 0, width: innerWidth, height: document.documentElement.scrollHeight, scale: 1 })') : undefined;
          const format = { jpg: { format: 'jpeg', quality: 88 }, webp: { format: 'webp', quality: 88 } }[file.split('.').at(-1)] ?? { format: 'png' };
          const { data } = await call('Page.captureScreenshot', { ...format, ...(clip ? { clip, captureBeyondViewport: true } : {}) });
          writeFileSync(file, Buffer.from(data, 'base64'));
        },
        close: () => call('Page.close').catch(() => {}),
      };
    },
    async close() {
      const gone = new Promise((done) => { child.on('exit', done); });
      child.kill();
      await gone;
      // Its helpers may still be writing for a moment. What stays is in the temporary folder.
      try { rmSync(profile, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 }); } catch { /* the system cleans it */ }
    },
  };
}

if (process.argv[1]?.endsWith('share.mjs')) {
  const apps = process.argv[2] === 'apps';
  const chosen = apps ? [] : LANGUAGES.filter(({ code }) => process.argv.length < 3 || process.argv.slice(2).includes(code));
  const dir = mkdtempSync(join(tmpdir(), 'uttermade-site-'));
  build(dir);
  const site = await serve(dir);
  const chrome = await browser();
  try {
    if (apps) {
      const page = await chrome.page({ width: 1440, height: 900, scale: 2, language: 'en' });
      await page.open(`${site.url}/`);
      await page.picture(join(here, 'public/img/rota.webp'), { of: '.app.rota' });
      await page.evaluate(`document.querySelector('[value="game"]').click()`);
      await page.picture(join(here, 'public/img/keeper.webp'), { of: '#keeper' });
      await page.close();
    }
    for (const language of chosen) {
      const page = await chrome.page({ width: 1440, height: 756, scale: 1200 / 1440, language: language.code });
      await page.open(`${site.url}${address(language, '/')}`);
      const file = `share${language.dir === '' ? '' : `-${language.dir}`}.jpg`;
      await page.picture(join(here, 'public/img', file));
      console.log(file);
      await page.close();
    }
  } finally {
    await chrome.close();
    site.close();
    rmSync(dir, { recursive: true, force: true });
  }
}
