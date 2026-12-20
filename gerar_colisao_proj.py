"""Compila exatamente os testes de parede/pedra dos dois tipos de tiro."""
from pathlib import Path
import re
p=Path(__file__).resolve().parent
text=(p/'rooms.s').read_text()
rocktxt=(p/'inimigos_salas.s').read_text().split('ROOM_ROCKS:')[1].split('ROOM_ENEMY_HP_MSG:')[0]
rocks=[tuple(map(int,x)) for x in re.findall(r'\.half\s+(-?\d+),(-?\d+)',rocktxt)]
names=[f'room{i}_collision' for i in range(1,6)]+['room3_unlocked_collision']
maps=[]
for n,room in zip(names,[1,2,3,4,5,3]):
 raw=text.split(n+':',1)[1].split('\n',1)[1]
 v=list(map(int,re.findall(r'\d+',re.split(r'(?m)^\w+:',raw)[0])))[:76800]
 assert len(v)==76800
 maps.append((v,[r for r in rocks[(room-1)*4:room*4] if r[0]>=0]))
with (p/'proj_collision.s').open('w') as f:
 f.write('# Gerado por gerar_colisao_proj.py, mesma colisao de V26.\n.data\n.align 2\n')
 for prefix,w,h,box in [('PC',312,232,7),('EPC',309,229,11)]:
  rows=[];ids={};tables=[]
  for v,rr in maps:
   table=[]
   for y in range(h):
    words=[0]*10
    for x in range(w):
     blocked=any(v[(y+dy)*320+x+dx]==7 for dy in (1,box) for dx in (1,box)) or any(x+1<rx+32 and x+1+box>rx and y+1<ry+32 and y+1+box>ry for rx,ry in rr)
     if blocked:words[x//32]|=1<<(x%32)
    key=tuple(words)
    if key not in ids:ids[key]=len(rows);rows.append(key)
    table.append(ids[key])
   tables.append(table)
  f.write(f'.align 2\n{prefix}_MAPS:\n')
  for i,n in enumerate(names):f.write(f'.word {n},{prefix}_TABLE_{i}\n')
  for i,t in enumerate(tables):
   f.write(f'{prefix}_TABLE_{i}:\n')
   for j in range(0,len(t),20):f.write('.half '+','.join(map(str,t[j:j+20]))+'\n')
  f.write(f'.align 2\n{prefix}_ROWS:\n')
  for row in rows:f.write('.word '+','.join(str(n if n<2**31 else n-2**32) for n in row)+'\n')
  print(prefix,len(rows),'unique rows',len(rows)*40+6*h*2+48,'bytes')
