#!/usr/bin/env python3
"""Build the shareable icon pack from an icon folder.

Source rule (same as the Mac app-icon keeper):
  <SRC>/<Folder>/icon.png        -> <folder>
  <SRC>/<Folder>/icon-<x>.png    -> <folder>-<x>
Folders starting with "_" and every other file are ignored.

Outputs (next to this script):
  desktop-plugins/agent-avatar/plugin.js   plugin with every icon embedded (WebP 384px)
  ico/<name>.ico                            Windows icons, 16-256 px, for shortcuts
  preview.jpg                               contact sheet for the README

Usage: python3 build.py ["~/Pictures/Hermes Icons"]
Needs Pillow with WebP support.
"""
import base64
import io
import json
import re
import sys
import unicodedata
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
SRC = Path(sys.argv[1] if len(sys.argv) > 1 else '~/Pictures/Hermes Icons').expanduser()
AVATAR = 384
ICO_SIZES = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]


def slug(s):
    s = s.replace('đ', 'd').replace('Đ', 'D')
    s = unicodedata.normalize('NFD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'-+', '-', re.sub(r'[^a-z0-9-]+', '-', s)).strip('-')[:40]


def collect():
    seen, out = set(), []
    for folder in sorted(p for p in SRC.iterdir() if p.is_dir() and not p.name.startswith('_')):
        for f in sorted(folder.glob('[Ii]con*.png')):
            suffix = f.stem[4:].lstrip('-_ ')
            name = slug(f'{folder.name}-{suffix}') if suffix else slug(folder.name)
            if not name or name in seen:
                continue
            seen.add(name)
            out.append({'name': name, 'group': folder.name, 'label': suffix or folder.name, 'path': f})
    return out


def main():
    icons = collect()
    if not icons:
        sys.exit(f'No icon*.png files under {SRC}')
    (HERE / 'ico').mkdir(exist_ok=True)
    for old in (HERE / 'ico').glob('*.ico'):
        old.unlink()
    embedded, tiles = [], []
    for it in icons:
        im = Image.open(it['path']).convert('RGBA')
        box = im.getchannel('A').getbbox() or (0, 0, *im.size)
        body = im.crop(box)
        side = max(body.size)
        sq = Image.new('RGBA', (side, side), (0, 0, 0, 0))
        sq.paste(body, ((side - body.width) // 2, (side - body.height) // 2))
        av = sq.resize((AVATAR, AVATAR), Image.LANCZOS)
        buf = io.BytesIO()
        av.save(buf, 'WEBP', quality=82, method=6)
        embedded.append({'name': it['name'], 'group': it['group'], 'label': it['label'],
                         'src': 'data:image/webp;base64,' + base64.b64encode(buf.getvalue()).decode()})
        sq.resize((256, 256), Image.LANCZOS).save(HERE / 'ico' / f"{it['name']}.ico", sizes=ICO_SIZES)
        tiles.append((it['name'], av.resize((128, 128), Image.LANCZOS)))
        print('icon', it['name'])

    tpl = (HERE / 'src' / 'agent-avatar.template.js').read_text()
    marker = '/*ICONS*/[]'
    assert marker in tpl, 'template marker missing'
    out = HERE / 'desktop-plugins' / 'agent-avatar' / 'plugin.js'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(tpl.replace(marker, json.dumps(embedded, separators=(',', ':'))))

    (HERE / 'icons.txt').write_text(''.join(it['name'] + '\n' for it in icons))

    cols, cell = 10, 150
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new('RGBA', (cols * cell, rows * (cell + 16)), (24, 24, 28, 255))
    draw = ImageDraw.Draw(sheet)
    for i, (name, t) in enumerate(tiles):
        x, y = (i % cols) * cell, (i // cols) * (cell + 16)
        sheet.alpha_composite(t, (x + 11, y + 8))
        draw.text((x + cell // 2, y + 146), name, fill=(200, 200, 205, 255), anchor='mm')
    sheet.convert('RGB').save(HERE / 'preview.jpg', quality=85, optimize=True)
    print(f'{len(icons)} icons -> {out.relative_to(HERE)} ({out.stat().st_size / 1e6:.1f} MB), ico/, preview.jpg')


if __name__ == '__main__':
    main()
