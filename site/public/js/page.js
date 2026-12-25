// The small behaviours of the pages. Everything can be read without them.
// Only the two examples need them.
import { say } from './words.js';

async function copyText(text) {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    return false;
  }
}

// Installing: choose an agent, copy its line.
const install = document.querySelector('#install');
if (install) {
  const line = install.querySelector('#install-line');
  const says = install.querySelector('#install-says');
  const help = says.querySelector('a');
  const agent = install.querySelector('select');
  const chosen = () => agent.selectedOptions[0].dataset;
  const tell = (start) => { says.replaceChildren(`${start}${chosen().where} `, help); };
  // Short words stay whole, so that a line never breaks inside an option.
  const words = (text) => text.split(' ').flatMap((word, index) => {
    const span = document.createElement('span');
    span.textContent = word;
    if (word.length < 24) span.className = 'word';
    return index > 0 ? [' ', span] : [span];
  });
  const choose = () => { line.replaceChildren(...words(chosen().line)); tell(''); };
  install.addEventListener('change', choose);
  choose(); // browsers may restore an earlier choice when the page is loaded again
  install.addEventListener('submit', async (event) => {
    event.preventDefault();
    const copied = await copyText(line.textContent);
    if (!copied) getSelection().selectAllChildren(line);
    tell(`${copied ? say('Copied.') : say('Selected, so copy it by hand.')} `);
  });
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
    says.textContent = say('Copied. Open an empty folder with your agent, and paste it into the chat.');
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

// The room: what is said and which light is on are up to the stylesheet.
const room = document.querySelector('#room');
if (room) {
  const [{ startKeeper }, { startRota }] = await Promise.all([import('./keeper.js'), import('./rota.js')]);
  const shows = [startKeeper(), startRota()];
  const step = () => Number(room.querySelector('[name="step"]:checked').value);
  room.addEventListener('change', (event) => {
    if (event.target.name === 'step') for (const show of shows) show(step());
  });
  if (step() !== 1) for (const show of shows) show(step());

  // A breath of wind: a second picture of the same light, fetched when all is quiet.
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const small = matchMedia('(max-width: 37.5rem)');
  if (!calm.matches && !small.matches && !navigator.connection?.saveData) {
    const day = room.querySelector('.scene .day');
    const blow = () => { breeze.srcset = day.srcset.replaceAll('room-day', 'room-wind'); };
    const breeze = new Image();
    breeze.className = 'breeze';
    breeze.sizes = day.sizes;
    breeze.alt = '';
    breeze.addEventListener('load', () => day.parentElement.after(breeze), { once: true });
    if (document.readyState === 'complete') blow();
    else addEventListener('load', blow, { once: true });
  }
}

// The first drawing is done without any gradual change; from here on they are allowed.
requestAnimationFrame(() => requestAnimationFrame(() => document.documentElement.classList.add('ready')));
