"""Makes the pictures of the website again:  python3 site/things/make.py [scene…]

It needs Blender 5 or later, Pillow and NumPy. BLENDER names the command when it is not `blender`, for example
BLENDER="flatpak run org.blender.Blender". The names of the scenes are in things.py."""
import os, shlex, subprocess, sys, tempfile
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'public', 'img')
# Each scene, how large it is drawn, and the widths that the pages ask for.
PICTURES = {
    'table': (3200, (1280, 1920, 2560, 3200)), 'table-tall': (1300, (780, 1300)), 'wish-wide': (3200, (1280, 1920, 2560, 3200)), 'wish-tall': (1300, (780, 1300)),
    **{f'tile-{thing}': (288, (288,)) for thing in ('tin', 'key', 'bell', 'fork', 'lighthouse')},
    'workshop': (1680, (840, 1680)), 'marbles': (1680, (840, 1680)), 'court': (1100, (550, 1100)), 'kitchen': (1400, (700, 1400)), 'dusk': (1680, (840, 1680)),
    'buttons': (2560, (1280, 2560)), 'desk': (2560, (1280, 2560)), 'blocks': (2560, (1280, 2560)), 'blocks-rtl': (2560, (1280, 2560)), 'jigsaw': (2560, (1280, 2560)), 'keys': (2560, (1280, 2560)), 'padlock': (2560, (1280, 2560)),
}
blender = shlex.split(os.environ.get('BLENDER', 'blender'))
for scene in sys.argv[1:] or PICTURES:
    drawn, widths = PICTURES[scene]
    with tempfile.TemporaryDirectory(dir=os.environ.get('ROOM')) as folder:
        file = os.path.join(folder, f'{scene}.png')
        said = subprocess.run([*blender, '-b', '--python', os.path.join(HERE, 'things.py'), '--', scene, str(drawn), '96', file], capture_output=True, text=True)
        if not os.path.exists(file): sys.exit(said.stdout + said.stderr)
        print(*[line for line in said.stdout.splitlines() if line.startswith('PLACE')], sep='\n', end='')
        picture = Image.open(file).convert('RGB')
        for width in widths:
            name = f'{scene}-{width}.webp' if len(widths) > 1 else f'{scene}.webp'
            # A little noise, less than anybody can see, keeps the soft light from breaking into steps.
            sharp = np.asarray(picture.resize((width, round(picture.height * width / picture.width)), Image.LANCZOS), np.float32)
            grain = np.random.default_rng(7).normal(0, 1.25, sharp.shape[:2])[..., None]
            Image.fromarray(np.clip(sharp + grain + .5, 0, 255).astype(np.uint8)).save(os.path.join(OUT, name), quality=88, method=6)
            print(name, os.path.getsize(os.path.join(OUT, name)) // 1024, 'kB', flush=True)
