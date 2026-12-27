// Builds the website into dist/: every page in every language, what is in
// public/ as it is, and the files that search engines and assistants read.
// Node 22 or later, and nothing to install:  node site/build.mjs
//
// In pages/, a sentence between double square brackets is translated. It may
// hold links and other small tags, and values: [[{n} of {total}|n=2,total=4]].
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { LANGUAGES } from './languages.mjs';
import { toMarkdown } from './markdown.mjs';

export const here = dirname(fileURLToPath(import.meta.url));
export const SITE = 'https://uttermade.design';
const REPOSITORY = 'https://github.com/Emulator000/uttermade';
const LISTING = 'https://claude.ai/customize/plugins/id/d160a854-5182-42b3-b1b1-ce87f4ee93aa%40anthropic-plugin-directory?via=directory';
const RAW = 'https://raw.githubusercontent.com/Emulator000/uttermade/main';

const PAGES = [
  {
    source: 'home', path: '/', file: 'index',
    title: 'Uttermade: make an app or game by talking to an AI',
    description: 'Describe your app or game in a chat. The AI does the programming. You try an early version and say what to change. Uttermade is free. The AI usually costs money.',
    colour: '#f8b94c',
  },
  {
    source: 'start', path: '/start', file: 'start',
    title: 'How to start making an app or game with Uttermade',
    description: 'Set up an AI agent on your computer, make an empty folder, ask the agent to install Uttermade and tell it about your app or game.',
    colour: '#1c46b8',
  },
  {
    source: 'programmers', path: '/programmers', file: 'programmers',
    title: 'How Uttermade works: a guide for programmers',
    description: 'Install Uttermade in Claude Code, Codex, Cursor or another coding agent. See the project layout, the tools used for apps and games and the ten commands.',
    colour: '#262b33',
  },
  {
    source: 'privacy', path: '/privacy', file: 'privacy',
    title: 'Privacy. Uttermade',
    description: 'What happens to what is yours, on this website and with Uttermade: no cookies, no trackers, and nothing is sent to us.',
    colour: '#6fcaa0',
  },
  {
    source: 'lost', path: null, file: '404',
    title: 'This page is not here. Uttermade',
    description: 'The page you asked for does not exist.',
    colour: '#f8b94c',
  },
];
const SHARE_ALT = 'Say what you need. Get an app. A phone shows a food bank rota. On the yellow table around it are a key, a tin of tomatoes, a bell, a tuning fork and a toy lighthouse.';
const OFFER = ['This page is also in English.', 'Read it in English', 'No, thank you'];

const read = (...path) => readFileSync(join(here, ...path), 'utf8');
export const table = (language) => (language.dir === '' ? {} : JSON.parse(read('words', `${language.code}.json`)));
const escape = (text) => text.replace(/&(?!\w+;|#\d+;)/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const json = (value) => JSON.stringify(value).replace(/</g, '\\u003c');
export const address = (language, path) => (language.dir === '' ? path : `/${language.dir}${path}`);

/** Every sentence the scripts say: say('…'). */
export function scriptWords() {
  const found = new Set();
  for (const name of readdirSync(join(here, 'public/js'))) {
    for (const [, text] of read('public/js', name).matchAll(/\bsay\('((?:[^'\\]|\\.)*)'/g)) found.add(text.replace(/\\(.)/g, '$1'));
  }
  return [...found];
}

/** Makes one page. `asked` collects the sentences it needed. */
function render(page, language, words, asked = new Set()) {
  const say = (text) => { asked.add(text); return words[text] ?? text; };
  const fill = (html) => html.replace(/\[\[([\s\S]*?)\]\]/g, (_, inside) => {
    const [text, values = ''] = inside.split('|');
    const given = Object.fromEntries(values.split(',').filter(Boolean).map((pair) => pair.split('=')));
    return say(text).replace(/\{(\w+)\}/g, (all, name) => (name in given ? (/^\d/.test(given[name]) ? given[name] : say(given[name])) : all));
  });
  const title = say(page.title);
  const description = say(page.description);
  const url = page.path && `${SITE}${address(language, page.path)}`;
  const to = (other) => address(other, page.path ?? '/');
  const main = fill(read('pages', `${page.source}.html`))
    .replaceAll('{{here}}', (url ?? '').replace('https://', ''))
    // A long address may break after a slash, and nowhere else.
    .replace(/(<div class="line message"><code>)([\s\S]*?)(<\/code>)/g, (_, before, text, after) => before + text.replace(/(?<=\w)\/(?=\w)/g, '/<wbr>') + after)
    // The blocks are read in the direction of the page. The other pictures are turned round by the stylesheet.
    .replaceAll('/img/blocks-', language.rtl ? '/img/blocks-rtl-' : '/img/blocks-');

  const head = page.path === null ? ['<meta name="robots" content="noindex">'] : [
    `<link rel="canonical" href="${url}">`,
    ...LANGUAGES.map((other) => `<link rel="alternate" hreflang="${other.code}" href="${SITE}${to(other)}">`),
    `<link rel="alternate" hreflang="x-default" href="${SITE}${page.path}">`,
    `<link rel="alternate" type="text/markdown" href="${address(language, `/${page.file}.md`)}">`,
    `<meta property="og:title" content="${escape(title)}">`,
    `<meta property="og:description" content="${escape(description)}">`,
    '<meta property="og:type" content="website">',
    '<meta property="og:site_name" content="Uttermade">',
    `<meta property="og:url" content="${url}">`,
    `<meta property="og:locale" content="${language.og}">`,
    ...LANGUAGES.filter((other) => other !== language).map((other) => `<meta property="og:locale:alternate" content="${other.og}">`),
    `<meta property="og:image" content="${SITE}${share(language)}">`,
    '<meta property="og:image:width" content="1200">',
    '<meta property="og:image:height" content="630">',
    `<meta property="og:image:alt" content="${escape(say(SHARE_ALT))}">`,
    '<meta name="twitter:card" content="summary_large_image">',
  ];

  // Nothing here runs: the policy in _headers allows scripts only from files.
  const data = [];
  const spoken = Object.fromEntries(scriptWords().map((text) => [text, say(text)]).filter(([text, said]) => text !== said));
  if (Object.keys(spoken).length > 0) data.push(`<script type="application/json" id="words">${json(spoken)}</script>`);
  if (page.path !== null) {
    const offers = LANGUAGES.filter((other) => other !== language).map((other) => {
      const theirs = table(other);
      const [text, go, stay] = OFFER.map((sentence) => { asked.add(sentence); return theirs[sentence] ?? sentence; });
      return { code: other.code, dir: other.rtl ? 'rtl' : 'ltr', href: to(other), text, go, stay };
    });
    data.push(`<script type="application/json" id="offers">${json(offers)}</script>`);
    data.push(`<script type="application/ld+json">${json({ '@context': 'https://schema.org', '@graph': facts(page, language, { title, description, url, main, say }) })}</script>`);
  }

  const values = {
    lang: language.code, dir: language.rtl ? ' dir="rtl"' : '', title: escape(title), description: escape(description),
    head: head.join('\n'), data: data.join('\n'), name: language.name, short: language.short,
    page: page.source, colour: page.colour,
    onStart: page.source === 'start' ? ' aria-current="page"' : '', onProgrammers: page.source === 'programmers' ? ' aria-current="page"' : '', onPrivacy: page.source === 'privacy' ? ' aria-current="page"' : '',
    languages: LANGUAGES.map((other) => `<li><a href="${to(other)}" hreflang="${other.code}" lang="${other.code}"${other === language ? ' aria-current="true"' : ''}>${other.name}</a></li>`).join(''),
    main,
  };
  const html = fill(read('pages', 'frame.html'))
    .replace(/\{\{(\w+)\}\}/g, (_, name) => values[name])
    // The pages link to one another as in English; here they stay in their language.
    .replace(/(<a (?:class="[\w ]+" )?href=")(\/(?:start|programmers|privacy)?(?:#[\w-]+)?)(")(?! hreflang)/g, (_, before, path, after) => `${before}${address(language, path)}${after}`);
  return { html, main, title, description, url };
}

const share = (language) => (language.dir === '' ? '/img/share.jpg' : `/img/share-${language.dir}.jpg`);
const plain = (html) => html.replace(/<\/p>\s*<p>/g, ' ').replace(/<[^>]*>/g, '').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&').replace(/\s+/g, ' ').trim();

/** What a search engine or an assistant can read as data. Everything here is also written on the page. */
function facts(page, language, { title, description, url, main, say }) {
  const site = { '@type': 'WebSite', '@id': `${SITE}/#site`, name: 'Uttermade', url: `${SITE}/` };
  const web = { '@type': 'WebPage', '@id': url, url, name: title, description, inLanguage: language.code, isPartOf: { '@id': site['@id'] } };
  if (page.source === 'start') {
    const steps = [...main.matchAll(/<li><h2>([\s\S]*?)<\/h2><div>([\s\S]*?)<\/div><\/li>/g)];
    return [site, web,
      { '@type': 'BreadcrumbList', itemListElement: [{ '@type': 'ListItem', position: 1, name: 'Uttermade', item: `${SITE}${address(language, '/')}` }, { '@type': 'ListItem', position: 2, name: say('Start here'), item: url }] },
      { '@type': 'HowTo', name: title, description, inLanguage: language.code, step: steps.map(([, name, text], index) => ({ '@type': 'HowToStep', position: index + 1, name: plain(name), text: plain(text.replace(/<button[\s\S]*?<\/button>/g, ' ')) })) }];
  }
  if (page.source === 'programmers' || page.source === 'privacy') {
    return [site, web, { '@type': 'BreadcrumbList', itemListElement: [{ '@type': 'ListItem', position: 1, name: 'Uttermade', item: `${SITE}${address(language, '/')}` }, { '@type': 'ListItem', position: 2, name: say(page.source === 'privacy' ? 'Privacy' : 'For people who program'), item: url }] }];
  }
  const questions = [...main.matchAll(/<details[^>]*><summary>([\s\S]*?)<\/summary><div>([\s\S]*?)<\/div><\/details>/g)];
  return [site, web,
    {
      '@type': 'SoftwareApplication', '@id': `${SITE}/#uttermade`, name: 'Uttermade', url: `${SITE}/`, description,
      author: { '@type': 'Person', name: 'Emulator000', url: 'https://github.com/Emulator000' },
      applicationCategory: 'DeveloperApplication', operatingSystem: 'Windows, macOS, Linux', isAccessibleForFree: true,
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'EUR' }, license: 'https://www.apache.org/licenses/LICENSE-2.0',
      image: `${SITE}${share(language)}`, downloadUrl: `${REPOSITORY}/releases/latest`, sameAs: [REPOSITORY],
    },
    { '@type': 'FAQPage', inLanguage: language.code, mainEntity: questions.map(([, question, answer]) => ({ '@type': 'Question', name: plain(question), acceptedAnswer: { '@type': 'Answer', text: plain(answer) } })) }];
}

/** Every English sentence a translation must hold. */
export function sentences() {
  const asked = new Set();
  for (const page of PAGES) render(page, LANGUAGES[0], {}, asked);
  return [...asked];
}

export function build(out = join(here, 'dist')) {
  rmSync(out, { recursive: true, force: true });
  cpSync(join(here, 'public'), out, { recursive: true });
  const write = (path, text) => { mkdirSync(dirname(join(out, path)), { recursive: true }); writeFileSync(join(out, path), text); };
  const english = {};
  const addresses = [];
  for (const language of LANGUAGES) {
    const words = table(language);
    for (const page of PAGES) {
      const made = render(page, language, words);
      write(address(language, `/${page.file}.html`), made.html);
      if (page.path === null) continue;
      const text = `# ${made.title}\n\n> ${made.description}\n\n${toMarkdown(made.main, (path) => (path.startsWith('/') ? `${SITE}${/^\/(start|programmers|privacy)?(#|$)/.test(path) ? address(language, path) : path}` : path))}\n`;
      write(address(language, `/${page.file}.md`), text);
      if (language.dir === '') english[page.source] = { ...made, text };
      addresses.push(`<url><loc>${made.url}</loc>${LANGUAGES.map((other) => `<xhtml:link rel="alternate" hreflang="${other.code}" href="${SITE}${address(other, page.path)}"/>`).join('')}<xhtml:link rel="alternate" hreflang="x-default" href="${SITE}${page.path}"/></url>`);
    }
  }
  write('sitemap.xml', `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">\n${addresses.join('\n')}\n</urlset>\n`);
  write('robots.txt', `User-agent: *\nAllow: /\n\nSitemap: ${SITE}/sitemap.xml\n`);
  write('_redirects', LANGUAGES.filter(({ code, dir }) => dir !== '' && code !== dir).map(({ code, dir }) => `/${code}/* /${dir}/:splat 301\n/${code} /${dir}/ 301\n`).join(''));

  const about = `# Uttermade

> Uttermade is a free, open source skill (Apache-2.0) for AI coding agents such as Claude Code, Codex, Cursor and Gemini CLI. It gives the agent a method, so that a person who does not program can go from an idea to a real app or a complete game by talking.

The agent asks one plain question at a time, shows something early, and grows it in small steps that the person tries and approves. It asks for a yes before it spends money, puts anything online, touches private information, does anything that concerns the law, or does anything that cannot be undone. The result is an ordinary folder that belongs to the person and works without Uttermade.

- Apps: used in a browser, on computers and phones, made with React, TypeScript and SQLite.
- Games: any genre, in 2D or 3D, made with DriftEngine and TypeScript.
- Not for: a bank, or a service for millions of people. The AI agent it runs on has its own price.
- Made by Emulator000 (https://github.com/Emulator000), an independent developer.

## Install

- Claude Code: \`/plugin install uttermade --marketplace Emulator000/uttermade\`
- Codex, Cursor, Gemini CLI and others: \`npx skills add Emulator000/uttermade\`
- In Claude's directory: ${LISTING} (a small plugin that begins the conversation, for people who do not program)
- By hand: copy the folder \`skills/uttermade\` of ${REPOSITORY} to the place where the agent keeps its skills.
- It does not update by itself. To update it, follow ${RAW}/skills/uttermade/reference/upgrade.md, after a yes from the person.
`;
  write('llms.txt', `${about}
## Pages

- [What it is](${SITE}/index.md): ${english.home.description}
- [Start here](${SITE}/start.md): ${english.start.description}
- [For people who program](${SITE}/programmers.md): ${english.programmers.description}
- [Privacy](${SITE}/privacy.md): ${english.privacy.description}
- [Everything in one file](${SITE}/llms-full.txt): all the pages, and why Uttermade is made this way.

## Source

- [Repository](${REPOSITORY}): the skill, its documents and this website.
- [README](${RAW}/README.md): what it is and how to use it.
- [The skill](${RAW}/skills/uttermade/SKILL.md): the file an agent reads first.
- [Why it is made this way](${RAW}/docs/rationale.md)
- [What is new](${RAW}/CHANGELOG.md)
- [Report a problem](${REPOSITORY}/issues)

## Optional

- The same pages in other languages: ${LANGUAGES.slice(1).map(({ name, dir }) => `[${name}](${SITE}/${dir}/index.md)`).join(', ')}.
`);
  const rationale = readFileSync(join(here, '../docs/rationale.md'), 'utf8').replace(/\]\((?!https?:|#)([^)]+)\)/g, (_, path) => `](${new URL(path, `${REPOSITORY}/blob/main/docs/`).href})`);
  write('llms-full.txt', [about, `${english.home.text}\nSource: ${SITE}/\n`, `${english.start.text}\nSource: ${SITE}/start\n`, `${english.programmers.text}\nSource: ${SITE}/programmers\n`, `${english.privacy.text}\nSource: ${SITE}/privacy\n`, `${rationale}\nSource: ${REPOSITORY}/blob/main/docs/rationale.md\n`].join('\n---\n\n'));
  return { out, pages: addresses.length };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  if (process.argv[2] === '--sentences') console.log(JSON.stringify(Object.fromEntries(sentences().map((text) => [text, ''])), null, 1));
  else {
    const missing = LANGUAGES.filter(({ dir, code }) => dir !== '' && !existsSync(join(here, 'words', `${code}.json`)));
    if (missing.length > 0) throw new Error(`No words yet for: ${missing.map(({ name }) => name).join(', ')}`);
    const { out, pages } = build();
    console.log(`${pages} pages in ${LANGUAGES.length} languages, in ${out}`);
  }
}
