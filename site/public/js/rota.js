// The food bank example: a small rota that learns something at each step.
// Everything it says is worked out from who stands where, on which Saturday.
import { list, say } from './words.js';

const DRIVERS = ['Amina', 'Joe'];
const PEOPLE = ['Amina', 'Joe', 'Lena', 'Marco', 'Ines'];
const POSTS = [
  { id: 'door', name: say('The door'), needs: 2, missing: (n) => (n === 1 ? say('one more person at the door') : say('two people at the door')) },
  { id: 'sorting', name: say('Sorting'), needs: 2, missing: (n) => (n === 1 ? say('one more person to sort') : say('two people to sort')) },
  { id: 'van', name: say('The van'), needs: 1, missing: () => say('somebody to drive the van') },
];
// Names are written in the letters of the page's language.
const NAMES = { Amina: say('Amina'), Joe: say('Joe'), Lena: say('Lena'), Marco: say('Marco'), Ines: say('Ines') };
const saturdays = () => [
  { day: '4', place: new Map([['Joe', 'van'], ['Amina', 'door'], ['Ines', 'door'], ['Marco', 'sorting'], ['Lena', 'sorting']]) },
  { day: '11', place: new Map([['Joe', 'van'], ['Lena', 'door'], ['Ines', 'door'], ['Marco', 'sorting'], ['Amina', 'sorting']]) },
  { day: '18', place: new Map([['Lena', 'door'], ['Marco', 'sorting']]) },
  { day: '25', place: new Map() },
];
const canStand = (person, post) => post !== 'van' || DRIVERS.includes(person);
const at = (place, post) => PEOPLE.filter((person) => place.get(person) === post);
const short = (place, post) => Math.max(0, post.needs - at(place, post.id).length);
const missing = (place) => POSTS.flatMap((post) => {
  const n = short(place, post);
  return n > 0 ? [post.missing(n)] : [];
});
/** How many Saturdays in a row this person drives, up to this one. */
function drives(all, index, person) {
  let row = 0;
  while (index - row >= 0 && all[index - row].place.get(person) === 'van') row += 1;
  return row;
}

function make(tag, className, text) {
  const element = document.createElement(tag);
  if (className) element.className = className;
  if (text !== undefined) element.textContent = text;
  return element;
}

export function startRota() {
  const root = document.querySelector('#rota');
  const all = saturdays();
  let open = 2;
  let look = 1;

  const top = make('div', 'rota-top');
  const days = make('div', 'rota-days');
  days.setAttribute('role', 'group');
  days.setAttribute('aria-label', say('Saturdays in April'));
  // Where the month stands depends on the language: "18 April", but "4月18日".
  // A full stop belongs to the number: "18. April".
  const [before, rest] = say('{day} April', { day: '|' }).split('|').map((part) => part.trim());
  const stop = rest.startsWith('.') ? '.' : '';
  const after = rest.slice(stop.length).trim();
  const tabs = all.map(({ day }, index) => {
    const tab = make('button');
    const state = make('small');
    tab.type = 'button';
    const date = make('span', 'date');
    date.append(...(before ? [make('span', '', before)] : []), make('b', '', `${day}${stop}`), ...(after ? [make('span', '', after)] : []));
    tab.append(date, state);
    tab.addEventListener('click', () => { open = index; draw(); });
    days.append(tab);
    return { tab, state };
  });
  top.append(make('h3', '', say('Food bank rota')), days);

  // One row for each person, one column for each place.
  const board = make('div', 'board');
  const heads = make('div', 'board-row board-head');
  heads.append(make('span'));
  const seats = POSTS.map((post) => {
    const head = make('div');
    const count = make('small');
    head.append(make('b', '', post.name), count);
    heads.append(head);
    return { post, head, count };
  });
  heads.append(make('span', 'turns-head', say('April so far')));
  board.append(heads);

  const buttons = [];
  const turns = [];
  for (const person of PEOPLE) {
    const row = make('div', 'board-row');
    row.setAttribute('role', 'group');
    row.setAttribute('aria-label', NAMES[person]);
    const name = make('b', 'who-is', NAMES[person]);
    const soFar = make('small');
    name.append(soFar);
    row.append(name);
    for (const post of POSTS) {
      const button = make('button', 'seat');
      button.type = 'button';
      button.setAttribute('aria-label', `${NAMES[person]}, ${post.name}`);
      button.addEventListener('click', () => {
        const { place } = all[open];
        const there = place.get(person) === post.id;
        if (post.needs === 1) for (const other of at(place, post.id)) place.delete(other); // one seat: the last one asked takes it
        if (there) place.delete(person);
        else place.set(person, post.id);
        draw();
      });
      buttons.push({ button, person, post });
      row.append(button);
    }
    const turn = make('div', 'turns');
    const cells = make('span', 'cells');
    cells.setAttribute('aria-hidden', 'true');
    cells.append(...all.map(() => make('i')));
    const total = make('small');
    turn.append(cells, total);
    row.append(turn);
    turns.push({ person, cells: [...cells.children], total, soFar });
    board.append(row);
  }

  const end = make('div', 'rota-end');
  const words = make('div');
  const says = make('output');
  says.id = 'rota-says';
  const extra = make('p', 'extra');
  extra.id = 'rota-extra';
  extra.setAttribute('role', 'status');
  const copy = make('button', 'rota-copy', say('Copy the list'));
  copy.type = 'button';
  words.append(says, extra);
  end.append(words, copy);
  root.replaceChildren(top, board, end);

  copy.addEventListener('click', async () => {
    const { day, place } = all[open];
    const text = [
      say('Saturday {day} April', { day }),
      ...POSTS.map((post) => say('{place}: {people}', { place: post.name, people: at(place, post.id).map((person) => NAMES[person]).join(say(', ')) || say('nobody yet') })),
    ].join('\n');
    try {
      await navigator.clipboard.writeText(text);
      copy.textContent = say('Copied');
    } catch {
      copy.textContent = say('Could not copy');
    }
    setTimeout(() => { copy.textContent = say('Copy the list'); }, 2000);
  });

  function draw() {
    root.dataset.look = String(look);
    if (look > 0) { // from here on, only drivers take the van
      for (const { place } of all) for (const [person, post] of place) if (!canStand(person, post)) place.delete(person);
    }
    const { place, day } = all[open];
    board.setAttribute('aria-label', say('Saturday {day} April', { day }));
    tabs.forEach(({ tab, state }, index) => {
      const empty = POSTS.reduce((sum, post) => sum + short(all[index].place, post), 0);
      tab.setAttribute('aria-pressed', String(index === open));
      tab.classList.toggle('ready', empty === 0);
      state.textContent = empty === 0 ? say('Ready') : say('{n} missing', { n: empty });
    });
    for (const { post, head, count } of seats) {
      count.textContent = say('{n} of {total}', { n: at(place, post.id).length, total: post.needs });
      head.classList.toggle('full', short(place, post) === 0);
    }
    for (const { button, person, post } of buttons) {
      button.setAttribute('aria-pressed', String(place.get(person) === post.id));
      button.disabled = look > 0 && !canStand(person, post.id);
    }
    for (const { person, cells, total, soFar } of turns) {
      cells.forEach((cell, index) => { cell.className = all[index].place.get(person) ?? ''; });
      const n = all.filter((saturday) => saturday.place.has(person)).length;
      total.textContent = say('{n} of {total}', { n, total: all.length });
      soFar.textContent = total.textContent;
    }
    const wanted = missing(place);
    says.classList.toggle('done', wanted.length === 0);
    says.textContent = wanted.length === 0
      ? say('Saturday is ready.')
      : say('Still needed: {list}.', { list: list(wanted) });
    const tired = DRIVERS.find((person) => drives(all, open, person) >= 3);
    const names = tired && { name: NAMES[tired], other: NAMES[DRIVERS.find((person) => person !== tired)] };
    if (look !== 2 || !tired) extra.textContent = '';
    else if (drives(all, open, tired) === 3) extra.textContent = say('Three Saturdays in a row for {name}. {other} can drive too.', names);
    else extra.textContent = say('Four Saturdays in a row for {name}. {other} can drive too.', names);
  }

  draw();
  // The last moment opens on what it is about: Joe, on the van once more.
  let lent = false;
  return function show(value) {
    const { place } = all[2];
    if (value === 2 && at(place, 'van').length === 0) {
      place.set('Joe', 'van');
      open = 2;
      lent = true;
    } else if (lent && value !== 2) {
      if (place.get('Joe') === 'van') place.delete('Joe');
      lent = false;
    }
    look = value;
    draw();
  };
}
