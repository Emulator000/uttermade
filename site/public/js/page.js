// The small behaviours of the pages. Everything can be read without them.
// Only the two examples need them.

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
    tell(copied ? 'Copied. ' : 'Selected, so copy it by hand. ');
  });
}

for (const button of document.querySelectorAll('[data-copy]')) {
  button.addEventListener('click', async () => {
    const code = button.parentElement.querySelector('code');
    const copied = await copyText(code.textContent);
    if (!copied) getSelection().selectAllChildren(code);
    button.textContent = copied ? 'Copied' : 'Selected';
    setTimeout(() => { button.textContent = 'Copy'; }, 2500);
  });
}

const card = document.querySelector('#card');
card?.addEventListener('submit', async (event) => {
  event.preventDefault();
  const field = card.querySelector('#wish');
  const says = card.querySelector('#card-says');
  const wish = field.value.trim();
  if (wish === '') {
    says.textContent = 'It is still empty. One sentence is enough.';
    field.focus();
    return;
  }
  const copied = await copyText(`Start a new project with Uttermade. This is what I wish existed: ${wish}`);
  if (copied) {
    says.textContent = 'Copied. Open an empty folder with your agent, and paste it there.';
  } else {
    field.select();
    says.textContent = 'Your browser did not let us copy it. It is selected, so copy it by hand.';
  }
});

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
