// The checks of the website:  node --test site/check.mjs
// One language, while translating:  node site/check.mjs it
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, readdirSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { build, here, sentences, SITE, table } from './build.mjs';
import { LANGUAGES } from './languages.mjs';

const wanted = sentences();
const others = LANGUAGES.filter(({ dir }) => dir !== '');
// What a translation must keep as it is: values, tags, addresses and code.
const fixed = (text) => [...text.matchAll(/\{\w+\}|<[^>]*>|https?:\/\/[^\s<"：，。]*[\w/]|SKILL\.md|skills\/uttermade\b/g)].map(([part]) => part).sort();

function problems(language) {
  const words = table(language);
  const found = [];
  for (const text of wanted) {
    const said = words[text];
    if (typeof said !== 'string' || said.trim() === '') { found.push(`missing: ${text}`); continue; }
    if (fixed(said).join(' ') !== fixed(text).join(' ')) found.push(`tags, values or addresses differ: ${text}`);
    if (/[—|]|\[\[|\]\]/.test(said)) found.push(`has a character that is not allowed (— | [[ ]]): ${text}`);
    if (/<code>/.test(text) && [...text.matchAll(/<code>(.*?)<\/code>/g)].some(([code]) => !said.includes(code))) found.push(`the code changed: ${text}`);
    if (language.code === 'de' && /[„‚‘]/.test(said)) found.push(`the font has no „: write »…«: ${text}`);
  }
  for (const text of Object.keys(words)) if (!wanted.includes(text)) found.push(`no longer used: ${text}`);
  return found;
}

const only = LANGUAGES.find(({ code }) => code === process.argv[2]);
if (only) {
  const found = problems(only);
  console.log(found.length === 0 ? `${only.name}: all ${wanted.length} sentences are there.` : found.join('\n'));
  process.exitCode = found.length === 0 ? 0 : 1;
} else {
  for (const language of others) test(`${language.name} says everything`, () => assert.deepEqual(problems(language), []));

  const out = mkdtempSync(join(tmpdir(), 'uttermade-site-'));
  build(out);
  const files = readdirSync(out, { recursive: true }).map((path) => path.replaceAll('\\', '/'));
  const pages = files.filter((path) => path.endsWith('.html'));
  const read = (path) => readFileSync(join(out, path), 'utf8');
  // As the host does it: /start is start.html, and /it/ is it/index.html.
  const serves = (path) => existsSync(join(out, path.endsWith('/') ? `${path}index.html` : path)) && (path.endsWith('/') || /\.\w+$/.test(path)) || existsSync(join(out, `${path}.html`));
  test.after(() => rmSync(out, { recursive: true, force: true }));

  test('every page is there in every language, and nothing is left to fill in', () => {
    assert.equal(pages.length, 5 * LANGUAGES.length);
    // The data for search engines ends with real brackets.
    for (const page of pages) assert.doesNotMatch(read(page).replace(/<script type="application[\s\S]*?<\/script>/g, ''), /\[\[|\]\]|\{\{|\}\}|undefined/, page);
  });
  test('every link, picture and script inside the site exists, and every #place too', () => {
    for (const page of pages) {
      const html = read(page);
      const places = [...html.matchAll(/(?:href|src)="(\/[^"]*)"/g)].map(([, path]) => path);
      for (const [, set] of html.matchAll(/srcset="([^"]*)"/g)) places.push(...set.split(',').map((one) => one.trim().split(' ')[0]));
      for (const place of places) {
        const [path, id] = place.split('#');
        assert.ok(serves(path), `${page} leads to ${path}, which does not exist`);
        if (id) assert.match(read(path.endsWith('/') ? `${path}index.html` : `${path}.html`), new RegExp(`id="${id}"`), `${page}: ${place}`);
      }
    }
  });
  test('a page leads to pages in its own language, except in the menu of languages', () => {
    for (const { dir } of others) {
      const html = read(`${dir}/index.html`).replace(/<ul><li><a href="[^"]*" hreflang[\s\S]*?<\/ul>/, '');
      for (const [, path] of html.matchAll(/<a [^>]*href="(\/[^"]*)"/g)) assert.ok(path.startsWith(`/${dir}/`), `${dir}: ${path}`);
    }
  });
  test('search engines find every language of every page from every other', () => {
    const map = read('sitemap.xml');
    for (const page of pages.filter((path) => !path.endsWith('404.html'))) {
      const html = read(page);
      const [, own] = /rel="canonical" href="([^"]*)"/.exec(html);
      const all = [...html.matchAll(/hreflang="([^"]*)" href="(https[^"]*)"/g)];
      assert.equal(all.length, LANGUAGES.length + 1, page);
      assert.ok(all.some(([, , url]) => url === own), `${page} does not name itself`);
      assert.ok(serves(own.slice(SITE.length)), own);
      assert.ok(map.includes(`<loc>${own}</loc>`), `${own} is not in the site map`);
      assert.ok(existsSync(join(out, /property="og:image" content="[^"]*?(\/img\/[^"]*)"/.exec(html)[1])), `${page} has no picture to share`);
      for (const [, data] of html.matchAll(/<script type="application\/(?:ld\+)?json"[^>]*>([\s\S]*?)<\/script>/g)) JSON.parse(data);
      assert.match(html, /"@type":"(?:FAQPage|HowTo|BreadcrumbList)"/, page);
    }
    for (const page of pages.filter((path) => path.endsWith('404.html'))) assert.match(read(page), /name="robots" content="noindex"/);
  });
  test('titles and descriptions fit where they are shown', () => {
    for (const page of pages) {
      const html = read(page);
      const wide = /^(?:ja|zh-cn)\//.test(page) ? 0.55 : 1;
      const [, title] = /<title>([^<]*)/.exec(html);
      const [, description] = /name="description" content="([^"]*)/.exec(html);
      assert.ok(title.length <= 75 * wide, `${page}: the title has ${title.length} characters`);
      assert.ok(description.length <= 185 * wide, `${page}: the description has ${description.length} characters`);
    }
  });
  test('the first page is for people who do not program', () => {
    const words = read('index.html').replace(/<(script|style)[\s\S]*?<\/\1>/g, '').replace(/<[^>]*>/g, ' ');
    assert.doesNotMatch(words, /\b(?:terminal|command|repository|npx|CLI|POSIX|Markdown|TypeScript|React|SQLite|commit|deploy|framework|plugin|skill)s?\b/i);
  });
  test('the message of step 3 takes the place of a copied idea, so step 4 has room to give it back', () => {
    for (const { dir } of LANGUAGES) {
      const steps = read(join(dir, 'start.html')).split('<li><h2>').slice(1, 5);
      assert.deepEqual(steps.map((step) => step.includes('data-copy')), [false, false, true, false]);
      assert.deepEqual(steps.map((step) => step.includes('data-idea')), [false, false, false, true]);
    }
  });
  test('the pictures that things/make.py makes are there, and no other is left over', () => {
    const made = [...readFileSync(join(here, 'things/make.py'), 'utf8').matchAll(/'([\w-]+)': \(\d+, \(([\d, ]+)\)\)/g)].flatMap(([, scene, widths]) => widths.split(',').filter((one) => one.trim()).map((width) => `${scene}-${width.trim()}.webp`));
    const pictures = readdirSync(join(here, 'public/img')).filter((name) => name.endsWith('.webp'));
    const used = [...pages.map(read), read('styles.css')].join(' ');
    for (const name of made) assert.ok(pictures.includes(name), `${name} is missing`);
    for (const name of pictures) assert.ok(used.includes(name), `${name} is not used`);
  });
  test('assistants find the pages as text', () => {
    for (const { dir } of LANGUAGES) for (const name of ['index.md', 'start.md', 'programmers.md', 'privacy.md']) assert.ok(read(join(dir, name)).length > 400);
    for (const [, path] of `${read('llms.txt')}${read('llms-full.txt')}`.matchAll(/https:\/\/uttermade\.design(\/[^)\s]*)/g)) assert.ok(serves(path.split('#')[0]), path);
    assert.ok(read('llms-full.txt').includes('Say what you need.'));
    assert.doesNotMatch(read('llms-full.txt'), /<\/?(?:div|p|li|span)\b/);
  });
}
