"""Deterministic tileable material maps. No photographs, external assets or Blender."""
from pathlib import Path
import math, random
from PIL import Image
OUT = Path('godot/worlds/butter_kingdom/art_production/textures')
OUT.mkdir(parents=True, exist_ok=True)
N = 256
TAU = 2 * math.pi
families = {
 'fresh_butter': ((231,190,100), 0), 'aged_butter': ((183,139,72), 1),
 'cream': ((245,231,201), 2), 'bark': ((107,67,43), 3),
 'wood': ((132,84,49), 4), 'stone': ((189,183,157), 5),
 'leaf': ((135,143,76), 6), 'metal': ((153,119,75), 7),
 'caramel': ((144,81,40), 8), 'fabric': ((102,145,135), 9),
}
for name,(base,seed) in families.items():
    rng=random.Random(110 + seed)
    phases=[rng.random()*TAU for _ in range(8)]
    vals=[]
    for y in range(N):
        row=[]
        for x in range(N):
            u,v=x/N,y/N
            broad=math.sin(TAU*(2*u+v)+phases[0])*0.5+math.sin(TAU*(u-3*v)+phases[1])*0.35
            if name in ('wood','bark'):
                flow=math.sin(TAU*(v*12 + .23*math.sin(TAU*u*2))+phases[2])
                fiber=math.sin(TAU*(v*37 + u*2)+phases[3])
                h=0.58+0.16*flow+0.045*fiber+0.06*broad
            elif name=='stone':
                h=0.58 + 0.12*broad + 0.045*math.sin(TAU*(u*9-v*7)+phases[2])
            elif name=='leaf':
                h=0.6+0.10*math.sin(TAU*(u*4+v)+phases[2])+0.045*math.sin(TAU*(v*15+u*2))+0.05*broad
            elif name=='fabric':
                h=0.56+0.06*math.sin(TAU*u*32)*math.sin(TAU*v*32)+0.05*broad
            elif name=='metal':
                h=0.6+0.06*broad+0.025*math.sin(TAU*(u*21+v*3))
            else:
                h=0.58+0.10*broad+0.025*math.sin(TAU*(u*7-v*5)+phases[2])
            row.append(max(0,min(1,h)))
        vals.append(row)
    color=Image.new('RGB',(N,N)); normal=Image.new('RGB',(N,N)); rough=Image.new('L',(N,N))
    cp=color.load(); np=normal.load(); rp=rough.load()
    roughbase={'fresh_butter':.66,'aged_butter':.82,'cream':.3,'bark':.91,'wood':.82,'stone':.9,'leaf':.86,'metal':.52,'caramel':.3,'fabric':.91}[name]
    for y in range(N):
        for x in range(N):
            h=vals[y][x]; detail=(h-.58)*28
            cp[x,y]=tuple(max(0,min(255,round(c+detail))) for c in base)
            dx=(vals[y][(x+1)%N]-vals[y][(x-1)%N])*1.2
            dy=(vals[(y+1)%N][x]-vals[(y-1)%N][x])*1.2
            length=math.sqrt(dx*dx+dy*dy+1)
            np[x,y]=(round(127.5*(1-dx/length)),round(127.5*(1-dy/length)),round(127.5*(1+1/length)))
            rp[x,y]=round(255*max(0,min(1,roughbase+(h-.58)*.14)))
    color.save(OUT/(name+'_albedo.png'),optimize=True)
    normal.save(OUT/(name+'_normal.png'),optimize=True)
    rough.save(OUT/(name+'_roughness.png'),optimize=True)
