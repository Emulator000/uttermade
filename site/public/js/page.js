// The small behaviours of the pages. Everything can be read without them.
// Only the rota and the game need them.
import { say } from './words.js';

async function copyText(text) {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    return false;
  }
}

function copies(button) {
  const label = button.textContent;
  button.addEventListener('click', async () => {
    const code = button.parentElement.querySelector('code');
    const copied = await copyText(code.textContent);
    if (!copied) getSelection().selectAllChildren(code);
    button.textContent = copied ? say('Copied') : say('Selected');
    setTimeout(() => { button.textContent = label; }, 2500);
  });
}
for (const button of document.querySelectorAll('[data-copy]')) copies(button);

// The idea from the first page. The message of "Start here" takes its place in
// the clipboard, so this tab keeps it, and nothing else does, until step 4.
const idea = {
  keep(wish) { try { sessionStorage.setItem('uttermade-idea', wish); return true; } catch { return false; } },
  kept() { try { return sessionStorage.getItem('uttermade-idea'); } catch { return null; } },
  message: (wish) => say('Start a new project with Uttermade. This is what I wish existed: {wish}', { wish }),
};
const step = document.querySelector('[data-idea]');
function giveBack() {
  const wish = idea.kept();
  if (!wish) return;
  document.querySelector('#idea')?.remove();
  const box = document.createElement('div');
  const words = document.createElement('p');
  const line = document.createElement('div');
  const code = document.createElement('code');
  const button = document.createElement('button');
  box.id = 'idea';
  words.textContent = say('This is the idea you wrote on the first page. Copy it, paste it into the chat and send it. This tab keeps it until you close it.');
  line.className = 'line message';
  code.textContent = idea.message(wish);
  button.type = 'button';
  button.className = 'go';
  button.textContent = say('Copy my idea');
  copies(button);
  line.append(code, button);
  box.append(words, line);
  step.after(box);
}
if (step) {
  giveBack();
  // Coming back with the browser's arrows shows the page as it was left.
  addEventListener('pageshow', ({ persisted }) => { if (persisted) giveBack(); });
}

// On a phone, the page can be sent to the computer.
const send = document.querySelector('[data-share]');
if (send && navigator.share) {
  send.hidden = false;
  send.addEventListener('click', () => { navigator.share({ title: document.title, url: location.href }).catch(() => { /* closed without sending */ }); });
}

const card = document.querySelector('#card');
card?.addEventListener('submit', async (event) => {
  event.preventDefault();
  const field = card.querySelector('#wish');
  const says = card.querySelector('#card-says');
  const wish = field.value.trim();
  if (wish === '') {
    says.textContent = say('It is still empty. One sentence is enough.');
    field.focus();
    return;
  }
  const kept = idea.keep(wish);
  const copied = await copyText(idea.message(wish));
  if (copied) {
    says.textContent = kept
      ? say('Copied. If your AI agent is ready, paste it into the chat. If not, you’ll find it again in step 4 of “Start here”.')
      : say('Copied. When your AI agent is ready, paste it into the chat.');
  } else {
    field.select();
    says.textContent = say('Your browser did not let us copy it. It is selected, so copy it by hand.');
  }
});

// The languages: the menu closes when you press elsewhere, and a page in a
// language your browser does not ask for offers the one it does, once.
const menu = document.querySelector('.langs');
addEventListener('click', (event) => { if (!menu.contains(event.target)) menu.open = false; });
menu.addEventListener('keydown', (event) => {
  if (event.key !== 'Escape' || !menu.open) return;
  menu.open = false;
  menu.querySelector('summary').focus();
});
const remember = {
  get() { try { return localStorage.getItem('uttermade-language'); } catch { return null; } },
  set() { try { localStorage.setItem('uttermade-language', 'chosen'); } catch { /* it asks again next time */ } },
};
for (const link of menu.querySelectorAll('a')) link.addEventListener('click', () => remember.set());
const offers = JSON.parse(document.querySelector('#offers')?.textContent ?? '[]');
const base = (code) => code.toLowerCase().split('-')[0];
const wanted = navigator.languages.map(base).find((code) => code === base(document.documentElement.lang) || offers.some((one) => base(one.code) === code));
const offer = offers.find((one) => base(one.code) === wanted);
if (offer && !remember.get()) {
  const box = document.createElement('aside');
  const words = document.createElement('p');
  const go = document.createElement('a');
  const stay = document.createElement('button');
  box.className = 'offer';
  box.lang = offer.code;
  box.dir = offer.dir;
  words.textContent = offer.text;
  go.className = 'go';
  go.href = offer.href;
  go.textContent = offer.go;
  go.addEventListener('click', () => remember.set());
  stay.type = 'button';
  stay.className = 'plain';
  stay.textContent = offer.stay;
  stay.addEventListener('click', () => { remember.set(); box.remove(); });
  box.append(words, go, stay);
  document.body.append(box);
}

// A bubble is as wide as its longest line, not as wide as the line could be.
const bubbles = [...document.querySelectorAll('.things span, .panel > p, .shown p, .asks li')];
function tighten() {
  for (const bubble of bubbles) bubble.style.width = '';
  const text = document.createRange();
  const sizes = bubbles.map((bubble) => {
    text.selectNodeContents(bubble);
    const lines = [...text.getClientRects()].filter(({ width }) => width > 1);
    const { paddingLeft, paddingRight, display } = getComputedStyle(bubble);
    return lines.length < 2 || display === 'grid' ? '' : `${Math.ceil(Math.max(...lines.map(({ right }) => right)) - Math.min(...lines.map(({ left }) => left)) + parseFloat(paddingLeft) + parseFloat(paddingRight)) + 1}px`;
  });
  bubbles.forEach((bubble, index) => { bubble.style.width = sizes[index]; });
}
if (bubbles.length > 0) {
  document.fonts.ready.then(tighten);
  let wide = innerWidth;
  addEventListener('resize', () => { if (innerWidth !== wide) { wide = innerWidth; tighten(); } });
}

// The table: the stylesheet shows the app of the chosen sentence.
const table = document.querySelector('.table');
if (table) {
  const [{ startKeeper }, { startRota }, { startApps }] = await Promise.all([import('./keeper.js'), import('./rota.js'), import('./apps.js')]);
  startRota(table.querySelector('#rota'));
  startApps(table);
  const wake = startKeeper(() => table.querySelector('[value="game"]').checked);
  table.addEventListener('change', wake);
}

// The first drawing is done without any gradual change; from here on they are allowed.
requestAnimationFrame(() => requestAnimationFrame(() => document.documentElement.classList.add('ready')));
