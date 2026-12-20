"""Converte estados da vida do boss: 12..0 HP, verde de fundo transparente."""
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parent
with (root/'boss_hud.s').open('w') as f:
    f.write('# Gerado por gerar_hud_boss.py. Fundo verde = transparente 199.\n.data\n.align 2\nBOSS_HUD_STATES: .word '+','.join(f'boss_vida{i}' for i in range(13,0,-1))+'\n')
    for i in range(1,14):
        im=Image.open(root/'assets_boss_hud'/f'BOSS_VIDA{i}.bmp').convert('RGB')
        assert im.size==(112,13)
        pixels=[]
        for r,g,b in im.getdata():
            rgb=(r,g,b)
            value=199 if rgb==(32,121,24) else (r>>5)|((g>>5)<<3)|((b>>6)<<6)
            assert value!=199 or rgb==(32,121,24)
            pixels.append(value)
        assert pixels.count(199)==688
        f.write(f'.align 2\nboss_vida{i}: .word 112,13\n')
        for j in range(0,len(pixels),28):
            f.write('.byte '+','.join(map(str,pixels[j:j+28]))+'\n')
