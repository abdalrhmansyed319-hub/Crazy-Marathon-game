"""Deterministic, tileable hand-built texture seeds for Butter Meadows (Pillow)."""
from PIL import Image
from pathlib import Path
import math, random
OUT = Path('godot/worlds/butter_kingdom/level_01_butter_meadows/textures')
OUT.mkdir(parents=True, exist_ok=True)
for kind in ['butter', 'wood', 'stone']:
    random.seed(293 if kind == 'butter' else 739 if kind == 'wood' else 441)
    phases = [random.random() * math.tau for _ in range(8)]
    image = Image.new('RGB', (256, 256))
    pix = image.load()
    for y in range(256):
        for x in range(256):
            u,v=x/256,y/256
            if kind == 'butter':
                wave = 3.7*math.sin(math.tau*(2*u+v)+phases[0])+2.2*math.sin(math.tau*(5*u-3*v)+phases[1])+1.4*math.sin(math.tau*(11*u+9*v)+phases[2])
                base = (232,193,104)
            elif kind == 'wood':
                wave = 9*math.sin(math.tau*(v*13+0.18*math.sin(math.tau*u*2))+phases[3])+4*math.sin(math.tau*(v*37+u*2)+phases[4])
                base = (124,79,47)
            else:
                wave = 4*math.sin(math.tau*(u*4+v*3)+phases[5])+3*math.sin(math.tau*(u*9-v*7)+phases[6])
                base = (212,197,158)
            pix[x,y] = tuple(max(0,min(255,round(c+wave))) for c in base)
    image.save(OUT / (kind+'.png'), optimize=True)
