// Three small apps in the phone: the house, the repairs and the choir. The
// page holds what they show at first; here they answer when they are touched.
import { say } from './words.js';

export function startApps(table) {
  // The house: whoever asks first for the free week has it.
  const week = table.querySelector('.house .free');
  const news = table.querySelector('.house [role="status"]');
  const free = [week.querySelector('span').textContent, news.textContent];
  week.querySelector('button').addEventListener('click', ({ target }) => {
    const mine = week.classList.toggle('mine');
    week.querySelector('span').textContent = mine ? say('You') : free[0];
    target.textContent = mine ? say('Cancel booking') : say('Book this week');
    news.textContent = mine ? say('All four weeks are booked.') : free[1];
  });

  // The repairs: a touch moves a bike to its next state.
  const states = [say('Fixed'), say('Being repaired'), say('Part ordered')];
  const bikes = [...table.querySelectorAll('.bikes li')];
  for (const bike of bikes) {
    bike.querySelector('button').addEventListener('click', ({ target }) => {
      bike.dataset.state = String((Number(bike.dataset.state) + 2) % 3);
      target.textContent = states[Number(bike.dataset.state)];
      table.querySelector('.bikes .sum').textContent = say('Ready: {n}', { n: bikes.filter(({ dataset }) => dataset.state === '0').length });
    });
  }

  // The choir: four voices around the conductor, a dot for each person.
  const picture = table.querySelector('.choir svg');
  const advice = table.querySelector('.choir > p');
  const voices = [['soprano', 8, 7], ['alto', 7, 6], ['tenor', 5, 2], ['bass', 4, 4]];
  const rows = [[92, 6], [142, 8], [192, 10]];
  const seats = rows.flatMap(([far, n]) => Array.from({ length: n }, (_, i) => ({ far, turn: i / (n - 1) }))).sort((a, b) => a.turn - b.turn || a.far - b.far);
  let next = 0;
  for (const [voice, total, coming] of voices) {
    const count = table.querySelector(`.choir div.${voice} dd`);
    const dots = Array.from({ length: total }, (_, i) => {
      const { far, turn } = seats[next];
      next += 1;
      const dot = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
      const angle = Math.PI * (1.04 - 1.08 * turn);
      dot.setAttribute('cx', (150 + Math.cos(angle) * far * 0.72).toFixed(1));
      dot.setAttribute('cy', (212 - Math.sin(angle) * far).toFixed(1));
      dot.setAttribute('r', '12');
      dot.setAttribute('class', `${voice}${i < coming ? ' in' : ''}`);
      dot.addEventListener('click', () => {
        dot.classList.toggle('in');
        const here = dots.filter((one) => one.classList.contains('in')).length;
        count.textContent = say('{n} of {total}', { n: here, total });
        if (voice === 'tenor') advice.hidden = here === total;
      });
      return dot;
    });
    picture.append(...dots);
  }
}
