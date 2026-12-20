from pathlib import Path
from collections import deque
import re
p=Path(__file__).resolve().parent
# Layout 33x17; 8px per step, eight directions.
W,H=33,17; N=W*H
D=[(0,0),(1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)]
rocktxt=(p/'inimigos_salas.s').read_text().split('ROOM_ROCKS:')[1].split('ROOM_ENEMY_HP_MSG:')[0]
rockcoords=[tuple(map(int,x)) for x in re.findall(r'\.half\s+(-?\d+),(-?\d+)',rocktxt)]
assert len(rockcoords)==20
with (p/'rotas_salas.s').open('w') as f:
 f.write('# Rotas pre-calculadas: 561 destinos x 561 origens, byte por direcao.\n.data\n.align 2\nROOM_NAV_PTRS: .word 0,NAV_ROOM2,NAV_ROOM3,0,0\nNAV_DX: .byte 0,1,-1,0,0,1,1,-1,-1\nNAV_DY: .byte 0,0,0,1,-1,1,-1,1,-1\n')
 for room in (2,3):
  rocks=[r for r in rockcoords[4*(room-1):4*room] if r[0]>=0]
  def free(x,y):return 16<=x<=272 and 28<=y<=156 and all(x+28<=rx or x+4>=rx+32 or y+44<=ry or y+28>=ry+32 for rx,ry in rocks)
  def xy(i):return 16+8*(i%W),28+8*(i//W)
  valid=[i for i in range(N) if free(*xy(i))]
  edges={i:[] for i in valid}
  for i in valid:
   x,y=xy(i)
   for k,(dx,dy) in enumerate(D[1:],1):
    if all(free(x+dx*t,y+dy*t) for t in range(1,9)):
     j=i+dx+W*dy; assert j in edges
     edges[i].append((j,k))
  # BFS from each valid destination; route from each position is next edge toward it.
  routes={}
  for goal in valid:
   dist={goal:0};q=deque([goal])
   while q:
    u=q.popleft()
    for v,_ in edges[u]:
     if v not in dist:dist[v]=dist[u]+1;q.append(v)
   assert len(dist)==len(valid),(room,goal,len(dist),len(valid))
   row=[0]*N;gx,gy=xy(goal)
   for i in valid:
    if i==goal:continue
    adj=[(j,k) for j,k in edges[i] if dist[j]==dist[i]-1]
    j,k=min(adj,key=lambda jk: (abs(xy(jk[0])[0]-gx)+abs(xy(jk[0])[1]-gy),jk[1]))
    row[i]=k
   routes[goal]=row
  nearest=[min(valid,key=lambda j:((xy(i)[0]-xy(j)[0])**2+(xy(i)[1]-xy(j)[1])**2,j)) for i in range(N)]
  f.write(f'NAV_ROOM{room}:\n')
  for goal in nearest:
   row=routes[goal]
   for i in range(0,N,32):f.write('.byte '+','.join(map(str,row[i:i+32]))+'\n')
  print('navigation',room,len(valid),'nodes all connected')
# precompiled opaque draw commands; render all assets with exact colors across four x alignments
sprites={}
for name in ('char','char_ataque','boss_sprite','proj','inimigo_1','inimigo_2','inimigo_projetil','utilizaveis_sprites','hud_sprites','boss_death_sprite'):
 s=(p/(name+'.s')).read_text()
 for m in re.finditer(r'(?m)^(\w+):\s*\.word\s+(\d+),\s*(\d+)\s*\n(.*?)(?=^\w+:|\Z)',s,re.S|re.M):
  label,w,h,dat=m.groups();w,h=int(w),int(h)
  vals=list(map(int,re.findall(r'\d+',dat)));assert len(vals)==w*h,(label,len(vals),w*h)
  sprites[label]=(w,h,vals)
assert len(sprites)==37,len(sprites)
with (p/'sprites_rapidos.s').open('w') as f:
 f.write('# Listas: n_sw,n_sb, pares (offset,cor), n_erase, offsets alinhados.\n.data\n.align 2\nFAST_SPRITES:\n')
 for label in sprites:f.write(f'.word {label},FAST_{label}_PTRS\n')
 f.write('.word 0,0\n')
 for label,(w,h,v) in sprites.items():
  f.write(f'FAST_{label}_PTRS: .word '+','.join(f'FAST_{label}_{a}' for a in range(4))+'\n')
  for a in range(4):
   words=[];bytes_=[];clear=set()
   for y in range(h):
    for x in range(w):
     if v[y*w+x]!=199:clear.add(y*320+((x+a)//4)*4)
    x=0
    while x<w:
     if v[y*w+x]==199:x+=1;continue
     off=y*320+x
     if (x+a)%4==0 and x+4<=w and all(z!=199 for z in v[y*w+x:y*w+x+4]):
      data=int.from_bytes(bytes(v[y*w+x:y*w+x+4]),'little',signed=True)
      words.append((off,data));x+=4
     else:bytes_.append((off,v[y*w+x]));x+=1
   f.write(f'FAST_{label}_{a}: .word {len(words)},{len(bytes_)}\n')
   entries=words+bytes_
   for i in range(0,len(entries),6):f.write('.word '+','.join(str(n) for pair in entries[i:i+6] for n in pair)+'\n')
   f.write(f'.word {len(clear)}\n')
   offsets=sorted(clear)
   for i in range(0,len(offsets),16):f.write('.word '+','.join(map(str,offsets[i:i+16]))+'\n')
   if a==0:print(label,'print',len(entries),'clear',len(clear))
