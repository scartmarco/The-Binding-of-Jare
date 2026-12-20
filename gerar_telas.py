"""Converte BMP 320x240 para BGR332 com RLE de paleta (ate 16 cores)."""
from pathlib import Path
from itertools import groupby
from PIL import Image

root = Path(__file__).resolve().parent
with (root / 'telas_sprites.s').open('w') as out:
    out.write('# Gerado por gerar_telas.py. Paleta de 16 bytes + RLE.\n.data\n')
    for name in ('tela_inicial', 'tela_de_morte', 'tela_de_vitoria'):
        im = Image.open(root / 'assets_telas' / (name + '.bmp')).convert('RGB')
        assert im.size == (320, 240)
        pixels = bytes((r >> 5) | ((g >> 5) << 3) | ((b >> 6) << 6)
                       for r, g, b in im.getdata())
        palette = sorted(set(pixels))
        assert len(palette) <= 16, (name, len(palette))
        data = palette + [0] * (16 - len(palette))
        for color, group in groupby(pixels):
            count = len(list(group))
            index = palette.index(color) << 4
            while count:
                run = min(count, 271)
                if run <= 15:
                    data.append(index | run)
                else:
                    data.extend((index, run - 16))
                count -= run
        out.write(name + ':\n')
        for i in range(0, len(data), 24):
            out.write('.byte ' + ','.join(map(str, data[i:i+24])) + '\n')
        print(name, len(data), 'bytes')
