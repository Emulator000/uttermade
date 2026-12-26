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

for (const button of document.querySelectorAll('[data-copy]')) {
  button.addEventListener('click', async () => {
    const code = button.parentElement.querySelector('code');
    const copied = await copyText(code.textContent);
    if (!copied) getSelection().selectAllChildren(code);
    button.textContent = copied ? say('Copied') : say('Selected');
    setTimeout(() => { button.textContent = say('Copy'); }, 2500);
  });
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
  const copied = await copyText(say('Start a new project with Uttermade. This is what I wish existed: {wish}', { wish }));
  if (copied) {
    says.textContent = say('Copied. When your AI agent is ready, paste it into the chat.');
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
