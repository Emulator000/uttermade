// The lighthouse example: one small game, played inside the phone.
import { say } from './words.js';

const HOME = 8;
const LOST = 3;
const TAU = Math.PI * 2;
const wrap = (angle) => Math.atan2(Math.sin(angle), Math.cos(angle));

/** The rules, with no drawing in them. */
function newNight(random) {
  return { random, time: 0, next: 0.4, beam: -Math.PI / 2, aim: -Math.PI / 2, ships: [], home: 0, lost: 0, over: '', made: 0 };
}

function addShip(night) {
  // Ships arrive from every side, a little spread out.
  const angle = night.made * 2.4 + night.random() * 1.1;
  night.made += 1;
  night.ships.push({ angle, far: 1.12, speed: 0.078 + night.random() * 0.02, seen: 0, away: false, sunk: 0, bob: night.random() * TAU });
}

function step(night, dt) {
  const events = [];
  night.time += dt;
  const turn = wrap(night.aim - night.beam);
  night.beam = wrap(night.beam + Math.sign(turn) * Math.min(Math.abs(turn), dt * 3.1));
  if (!night.over) {
    night.next -= dt;
    if (night.next <= 0) {
      addShip(night);
      night.next = Math.max(1.5, 3.1 - night.time * 0.035);
    }
  }
  for (const ship of night.ships) {
    if (ship.sunk > 0) { ship.sunk += dt; continue; }
    const lit = isLit(night, ship);
    if (!ship.away) {
      ship.seen = Math.max(0, ship.seen + (lit ? dt : -dt * 0.25));
      if (ship.seen > 0.8) {
        ship.away = true;
        night.home += 1;
        events.push('home');
      }
    }
    ship.far += (ship.away ? 0.2 : -ship.speed) * dt;
    if (ship.far < 0.2 && !ship.away) {
      ship.sunk = 0.01;
      night.lost += 1;
      events.push('lost');
    }
  }
  night.ships = night.ships.filter((ship) => ship.far < 1.3 && ship.sunk < 1.6);
  if (!night.over && night.lost >= LOST) { night.over = 'lost'; events.push('over'); }
  if (!night.over && night.home >= HOME) { night.over = 'won'; events.push('over'); }
  return events;
}

const isLit = (night, ship) =>
  Math.abs(wrap(ship.angle - night.beam)) < 0.21 && ship.far < 1.02;

/** What a careful player does: light the unseen ship that is closest. */
function careful(night) {
  const next = night.ships.filter((s) => !s.away && !s.sunk).sort((a, b) => a.far - b.far)[0];
  if (next) night.aim = next.angle;
}

export function startKeeper(chosen) {
  const canvas = document.querySelector('#keeper');
  const play = document.querySelector('#keeper-play');
  const says = document.querySelector('#keeper-says');
  const paint = canvas.getContext('2d');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const ray = document.createElement('canvas'); // the light of the lamp, before it is added to the night
  const SOFT = 4; // it has no sharp edges, so it is drawn this many times smaller
  let night;
  let playing = false;
  let visible = false;
  let last = 0;
  let running = 0;
  let keys = 0;
  let still = null; // the parts that do not move, drawn once
  let W = 600;
  let H = 900;

  // ---- places: ships move on an ellipse that fits the picture
  const centre = () => ({ x: W / 2, y: H * 0.56 });
  const at = (angle, far) => ({ x: W / 2 + Math.cos(angle) * far * W * 0.5, y: H * 0.56 + Math.sin(angle) * far * H * 0.56 });
  const unit = () => Math.min(W, H * 1.5) / 560;

  function fit() {
    const box = canvas.getBoundingClientRect();
    if (box.width === 0) return;
    const ratio = Math.min(devicePixelRatio || 1, 2);
    canvas.width = Math.round(box.width * ratio);
    canvas.height = Math.round(box.height * ratio);
    W = canvas.width;
    H = canvas.height;
    still = null;
    draw();
  }

  // The outline of something rough: a rock, or the depth of the sea around it.
  function outline(g, x, y, rx, ry, seed, rough) {
    g.beginPath();
    for (let i = 0; i <= 90; i += 1) {
      const a = (i / 90) * TAU;
      const d = 1 + rough * (Math.sin(a * 3 + seed) + 0.6 * Math.sin(a * 7 + seed * 2.3) + 0.35 * Math.sin(a * 13 + seed * 5));
      g.lineTo(x + Math.cos(a) * d * rx, y + Math.sin(a) * d * ry);
    }
    g.closePath();
  }

  function drawStill() {
    still = document.createElement('canvas');
    still.width = W;
    still.height = H;
    const g = still.getContext('2d');
    const u = unit();
    const c = centre();
    const sea = g.createRadialGradient(c.x, c.y, 0, c.x, c.y, Math.hypot(W, H) * 0.58);
    sea.addColorStop(0, '#1d3d4f');
    sea.addColorStop(0.35, '#11293a');
    sea.addColorStop(1, '#050c15');
    g.fillStyle = sea;
    g.fillRect(0, 0, W, H);
    // Depth lines, as on a sea chart.
    g.lineWidth = Math.max(1, 1.1 * u);
    for (let i = 0; i < 9; i += 1) {
      const far = 0.24 + i * 0.12;
      outline(g, c.x, c.y, far * W * 0.5, far * H * 0.56, 1 + i * 0.16, 0.028);
      g.strokeStyle = `rgba(150, 190, 210, ${0.19 - i * 0.015})`;
      g.stroke();
    }
    swell(g, 'rgba(160, 200, 220, .13)');
    // The rock, with foam where the sea meets it.
    outline(g, c.x, c.y + 6 * u, 104 * u, 47 * u, 2, 0.07);
    g.strokeStyle = 'rgba(215, 232, 238, .5)';
    g.lineWidth = 2.2 * u;
    g.setLineDash([26 * u, 9 * u, 7 * u, 13 * u]);
    g.stroke();
    g.setLineDash([]);
    [['#0a1119', 94, 41, 6, 2], ['#141e28', 72, 29, 0, 3.1], ['#22303b', 45, 17, -6, 4.4]].forEach(([color, rx, ry, dy, seed]) => {
      outline(g, c.x, c.y + dy * u, rx * u, ry * u, seed, 0.08);
      g.fillStyle = color;
      g.fill();
    });
  }

  /** Short horizontal strokes: the surface of the water. */
  function swell(g, color) {
    const u = unit();
    g.strokeStyle = color;
    g.lineWidth = 1.5 * u;
    g.lineCap = 'round';
    g.beginPath();
    for (let i = 0; i < 230; i += 1) {
      const p = at(i * 2.39996, 0.26 + 1.25 * Math.sqrt(i / 230));
      const long = (7 + (i % 5) * 4) * u;
      g.moveTo(p.x - long, p.y);
      g.quadraticCurveTo(p.x, p.y - 2.5 * u, p.x + long, p.y);
    }
    g.stroke();
  }

  const lamp = () => { const c = centre(); return { x: c.x, y: c.y - 112 * unit() }; };

  function beamPath(half, reach) {
    const from = lamp();
    paint.beginPath();
    paint.moveTo(from.x, from.y);
    for (let i = -6; i <= 6; i += 1) {
      const p = at(night.beam + (i / 6) * half, reach);
      paint.lineTo(p.x, p.y);
    }
    paint.closePath();
  }

  function drawBeam() {
    // One light with soft edges: bright along its middle, and lost with distance.
    const from = lamp();
    const reach = 1.5;
    const towards = (turn) => { const p = at(night.beam + turn, reach); return Math.atan2(p.y - from.y, p.x - from.x); };
    const wide = 0.3;
    const first = towards(-wide);
    const light = ray.getContext('2d');
    const w = Math.ceil(W / SOFT), h = Math.ceil(H / SOFT);
    if (ray.width !== w || ray.height !== h) { ray.width = w; ray.height = h; }
    light.setTransform(1 / SOFT, 0, 0, 1 / SOFT, 0, 0);
    light.globalCompositeOperation = 'copy';
    const across = light.createConicGradient(first, from.x, from.y);
    for (let i = 0; i <= 16; i += 1) {
      const turn = (i / 8 - 1) * wide;
      const along = (towards(turn) - first + TAU) % TAU;
      across.addColorStop(i === 0 ? 0 : along / TAU, `rgba(255, 214, 142, ${(Math.cos((turn / wide) * (Math.PI / 2)) ** 1.6).toFixed(3)})`);
    }
    light.fillStyle = across;
    light.fillRect(0, 0, W, H);
    light.globalCompositeOperation = 'destination-in';
    const far = light.createRadialGradient(from.x, from.y, 0, from.x, from.y, Math.hypot(W, H) * 0.5);
    far.addColorStop(0, 'rgba(0, 0, 0, .95)');
    far.addColorStop(0.45, 'rgba(0, 0, 0, .42)');
    far.addColorStop(1, 'rgba(0, 0, 0, 0)');
    light.fillStyle = far;
    light.fillRect(0, 0, W, H);
    paint.save();
    paint.globalCompositeOperation = 'lighter';
    paint.drawImage(ray, 0, 0, w * SOFT, h * SOFT);
    beamPath(0.21, reach);
    paint.clip();
    swell(paint, 'rgba(255, 224, 160, .28)');
    paint.restore();
  }

  function drawShip(ship, lit) {
    const u = unit();
    const p = at(ship.angle, ship.far);
    const left = (Math.cos(ship.angle) > 0) !== ship.away;
    paint.save();
    paint.translate(p.x, p.y + Math.sin(night.time * 1.7 + ship.bob) * 1.8 * u);
    paint.scale(left ? -u : u, u);
    if (ship.sunk) {
      paint.globalAlpha = Math.max(0, 1 - ship.sunk / 1.6);
      paint.translate(0, ship.sunk * 14);
      paint.rotate(ship.sunk * 0.35);
    } else {
      paint.rotate(Math.sin(night.time * 1.3 + ship.bob) * 0.035);
    }
    const hull = lit ? '#e8dcc3' : '#02060b';
    const house = lit ? '#fbf3e0' : '#070e17';
    const edge = lit ? 'rgba(255, 246, 224, .9)' : 'rgba(150, 185, 205, .42)';
    const long = 30;
    // Wake.
    paint.strokeStyle = lit ? 'rgba(255, 235, 195, .5)' : 'rgba(150, 185, 205, .22)';
    paint.lineWidth = 1.2;
    paint.beginPath(); paint.moveTo(-long - 4, 8); paint.lineTo(-long - 34, 10); paint.moveTo(-long, 11); paint.lineTo(-long - 22, 14); paint.stroke();
    // Hull, with a raised bow.
    paint.beginPath();
    paint.moveTo(-long, -4);
    paint.quadraticCurveTo(0, 0, long * 0.72, -6);
    paint.lineTo(long + 5, -11);
    paint.quadraticCurveTo(long - 2, 4, long - 9, 9);
    paint.lineTo(-long + 5, 9);
    paint.closePath();
    paint.fillStyle = hull; paint.fill();
    paint.strokeStyle = edge; paint.lineWidth = 1; paint.stroke();
    paint.fillStyle = house;
    paint.fillRect(-17, -17, 16, 15); paint.strokeRect(-17, -17, 16, 15);
    paint.strokeStyle = edge;
    paint.beginPath(); paint.moveTo(5, -4); paint.lineTo(5, -33); paint.moveTo(5, -30); paint.lineTo(24, -9); paint.moveTo(5, -30); paint.lineTo(-9, -17); paint.stroke();
    paint.fillStyle = '#ffcf7a';
    paint.fillRect(-13, -13, 4, 4); paint.fillRect(-7, -13, 4, 4);
    paint.restore();
  }

  function drawHouse() {
    const c = centre();
    const u = unit();
    paint.save();
    paint.translate(c.x, c.y - 6 * u);
    paint.scale(u, u);
    const stone = paint.createLinearGradient(-15, 0, 15, 0);
    stone.addColorStop(0, '#8d9aa2'); stone.addColorStop(0.35, '#c3ccd0'); stone.addColorStop(1, '#3a4751');
    paint.fillStyle = stone;
    paint.beginPath();
    paint.moveTo(-16, 3); paint.quadraticCurveTo(-9, -40, -8.5, -92); paint.lineTo(8.5, -92); paint.quadraticCurveTo(9, -40, 16, 3);
    paint.closePath(); paint.fill();
    paint.fillStyle = '#0c141c';
    for (const y of [-26, -50, -73]) paint.fillRect(-1.5, y, 3.2, 6);
    paint.fillRect(-13, -95, 26, 3.2);
    paint.fillRect(-7, -116, 14, 21);
    paint.beginPath(); paint.moveTo(-9, -115); paint.quadraticCurveTo(0, -127, 9, -115); paint.fill();
    paint.fillRect(-0.8, -130, 1.6, 9);
    paint.fillStyle = '#ffe3a6';
    paint.fillRect(-5, -113, 10, 15);
    paint.globalCompositeOperation = 'lighter';
    const halo = paint.createRadialGradient(0, -106, 0, 0, -106, 64);
    halo.addColorStop(0, 'rgba(255, 214, 140, .75)'); halo.addColorStop(0.25, 'rgba(255, 190, 100, .22)'); halo.addColorStop(1, 'rgba(255, 180, 90, 0)');
    paint.fillStyle = halo;
    paint.fillRect(-64, -170, 128, 128);
    paint.restore();
  }

  function draw() {
    if (!still) drawStill();
    paint.drawImage(still, 0, 0);
    const lit = (ship) => isLit(night, ship) || ship.away;
    const near = (a, b) => Math.sin(a.angle) * a.far - Math.sin(b.angle) * b.far;
    const ships = [...night.ships].sort(near);
    // In the dark first, then the light and what it shows.
    for (const ship of ships) if (!lit(ship)) drawShip(ship, false);
    drawBeam();
    const behind = (ship) => Math.sin(ship.angle) < 0;
    for (const ship of ships) if (lit(ship) && behind(ship)) drawShip(ship, true);
    drawHouse();
    for (const ship of ships) if (lit(ship) && !behind(ship)) drawShip(ship, true);
    if (night.over === 'won') {
      const dawn = paint.createLinearGradient(0, 0, 0, H);
      dawn.addColorStop(0, 'rgba(255, 176, 110, .62)'); dawn.addColorStop(0.6, 'rgba(214, 132, 128, .34)'); dawn.addColorStop(1, 'rgba(90, 90, 130, .2)');
      paint.fillStyle = dawn;
      paint.fillRect(0, 0, W, H);
    }
  }

  const count = () => say('Safe: {safe} of {home}. Lost: {lost} of {most}.', { safe: night.home, home: HOME, lost: night.lost, most: LOST });

  function frame(now) {
    running = 0;
    const dt = Math.min(0.05, (now - last) / 1000);
    last = now;
    if (playing) night.aim += keys * dt * 3.1;
    else careful(night);
    for (const event of step(night, dt)) {
      if (!playing) continue;
      if (event === 'over') {
        playing = false;
        play.textContent = say('Play again');
        says.setAttribute('role', 'status');
        says.textContent = night.over === 'won'
          ? say('It is morning, and eight ships are safe. You did it.')
          : say('Three ships on the rocks. The sea was faster this time.');
      } else {
        says.textContent = count();
      }
    }
    // Before anybody plays, the night goes on without counting.
    if (!playing && !night.over) { night.home = 0; night.lost = 0; }
    draw();
    if (night.over) {
      if (night.ships.length > 0) run();
      return;
    }
    run();
  }

  function run() {
    if (running || !visible || document.hidden || !chosen()) return;
    if (!playing && calm.matches && !night.over) return;
    running = requestAnimationFrame(frame);
  }

  function reset() {
    night = newNight(Math.random);
    // Something is already going on when you first look.
    for (let i = 0; i < 260; i += 1) { careful(night); step(night, 1 / 40); }
    night.home = 0;
    night.lost = 0;
    playing = false;
    play.textContent = say('Play');
    says.setAttribute('role', 'status');
    says.textContent = say('Keep the light on each ship until it turns back. Use your finger, the mouse or the left and right arrow keys.');
    draw();
    run();
  }

  play.addEventListener('click', () => {
    night = newNight(Math.random);
    playing = true;
    last = performance.now();
    play.textContent = say('Start again');
    // The count changes often: a screen reader hears the end, not every ship.
    says.removeAttribute('role');
    says.textContent = count();
    canvas.focus({ preventScroll: true });
    run();
  });
  const point = (event) => {
    if (!playing) return;
    const box = canvas.getBoundingClientRect();
    const x = ((event.clientX - box.left) / box.width) * W - W / 2;
    const y = ((event.clientY - box.top) / box.height) * H - H * 0.56;
    night.aim = Math.atan2(y / (H * 0.56), x / (W * 0.5));
  };
  canvas.addEventListener('pointermove', point);
  canvas.addEventListener('pointerdown', point);
  canvas.addEventListener('keydown', (event) => {
    const way = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
    if (way === undefined || !playing) return;
    event.preventDefault();
    if (keys === 0) night.aim = night.beam;
    keys = way;
  });
  const release = () => { if (keys !== 0) { keys = 0; night.aim = night.beam; } };
  canvas.addEventListener('keyup', release);
  canvas.addEventListener('blur', release);

  night = newNight(Math.random);
  reset();
  new ResizeObserver(fit).observe(canvas);
  new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting;
    last = performance.now();
    run();
  }).observe(canvas);
  document.addEventListener('visibilitychange', () => { last = performance.now(); run(); });

  return () => { last = performance.now(); run(); };
}
