# Compila exatamente os quatro cantos e AABB de pedra de BLOQUEADO_LEGACY.
# Linhas de 289 bits, deduplicadas entre as seis variantes de mapa.
from pathlib import Path
import re
p=Path(__file__).resolve().parent
text=(p/'rooms.s').read_text()
rocktxt=(p/'inimigos_salas.s').read_text().split('ROOM_ROCKS:')[1].split('ROOM_ENEMY_HP_MSG:')[0]
rocks=[tuple(map(int,x)) for x in re.findall(r'\.half\s+(-?\d+),(-?\d+)',rocktxt)]
rows=[];ids={};tables=[]
names=[f'room{i}_collision' for i in range(1,6)]+['room3_unlocked_collision']
for n,room in zip(names,[1,2,3,4,5,3]):
 raw=text.split(n+':',1)[1].split('\n',1)[1]
 v=list(map(int,re.findall(r'\d+',re.split(r'(?m)^\w+:',raw)[0])))[:76800]
 assert len(v)==76800
 rr=[r for r in rocks[(room-1)*4:room*4] if r[0]>=0]
 table=[]
 for y in range(197):
  words=[0]*10
  for x in range(289):
   blocked=any(v[(y+dy)*320+x+dx]==7 for dy in (28,43) for dx in (4,27)) or any(x+4<rx+32 and x+28>rx and y+28<ry+32 and y+44>ry for rx,ry in rr)
   if blocked:words[x//32]|=1<<(x%32)
  key=tuple(words)
  if key not in ids:ids[key]=len(rows);rows.append(key)
  table.append(ids[key])
 tables.append(table)
with (p/'walk_collision.s').open('w') as f:
 f.write('# Gerado por gerar_colisao.py. Regenera ao editar paredes/pedras.\n.data\n.align 2\nWALK_MAPS:\n')
 for i,n in enumerate(names):
  if i==5:f.write('WALK_MAP_UNLOCKED:\n')
  f.write(f'.word {n},WALK_TABLE_{i}\n')
 for i,t in enumerate(tables):
  f.write(f'WALK_TABLE_{i}:\n')
  for j in range(0,len(t),20):f.write('.half '+','.join(map(str,t[j:j+20]))+'\n')
 f.write('.align 2\nWALK_ROWS:\n')
 for row in rows:f.write('.word '+','.join(str(n if n<2**31 else n-2**32) for n in row)+'\n')
print('unique rows',len(rows),'bytes',len(rows)*40+6*197*2+48)
