"""Rakit animasi Lottie "akun terverifikasi" dari SVG per bagian (Figma 72:6077).

Jalankan: `pip install lottie` lalu
`python3 scripts/animations/account_verified/build.py assets/animations/account_verified.json`

Loop 4 detik (120 frame @30fps), awal = akhir agar mulus saat diulang:
- 3 centang di papan muncul berurutan (pop), perisai berdenyut lalu centangnya pop
- gembok bergoyang, target berdenyut, karakter naik-turun pelan, blob "bernapas"
- di akhir loop centang mengecil lagi lalu siklus berulang
"""
import json
import sys
from pathlib import Path

from lottie import objects
from lottie.objects import easing
from lottie.parsers.svg import parse_svg_file
from lottie.nvector import NVector

SVG = str(Path(__file__).parent / 'svg') + '/'
PAD = 8.0
W, H = 191.077 + PAD * 2, 180.0 + PAD * 2
FPS, OP = 30, 120

anim = objects.Animation(OP, FPS)
anim.width, anim.height = round(W), round(H)
anim.name = 'Verifikasi Berhasil'

SMOOTH = easing.Sigmoid()


def shapes_of(name):
    """Semua shape dari satu SVG (dibungkus satu group)."""
    parsed = parse_svg_file(SVG + name + '.svg')
    group = objects.Group()
    group.name = name

    def collect(layers):
        for layer in layers:
            if isinstance(layer, objects.ShapeLayer):
                for s in layer.shapes:
                    group.add_shape(s)
            elif hasattr(layer, 'layers'):
                collect(layer.layers)

    collect(parsed.layers)
    return group


def part(name, svg, x, y, anchor):
    """Layer satu bagian di posisi (x, y) relatif ilustrasi; anchor di koordinat lokal SVG."""
    layer = objects.ShapeLayer()
    layer.name = name
    layer.in_point, layer.out_point = 0, OP
    layer.add_shape(shapes_of(svg))
    ax, ay = anchor
    layer.transform.anchor_point.value = NVector(ax, ay)
    layer.transform.position.value = NVector(PAD + x + ax, PAD + y + ay)
    return layer


def keys(prop, frames, scalar=False, ease=SMOOTH):
    """frames: [(t, value)], value angka (skalar/scale seragam) atau tuple."""
    prop.animated = False  # add_keyframe pertama mengosongkan value & keyframe
    for t, v in frames:
        if scalar:
            val = v
        elif isinstance(v, (int, float)):
            val = NVector(v, v)
        else:
            val = NVector(*v)
        prop.add_keyframe(t, val, ease)


layers = []

# ── Gembok: goyang di sekitar ujung kait ─────────────────────────────────────
lock = part('lock', 'lock', 30.055, 14.187, (8.0, 2.0))
keys(lock.transform.rotation, [(0, 0), (58, 0), (64, -12), (70, 9), (76, -6), (82, 3), (88, 0), (120, 0)], scalar=True)
layers.append(lock)

# ── Perisai: denyut setelah 3 centang, lalu centangnya pop ────────────────────
shield_check = part('shield_check', 'shield_check', 140.886, 67.705, (24.9, 28.2))
keys(shield_check.transform.scale, [(0, 0), (42, 0), (48, 125), (53, 95), (57, 100), (104, 100), (112, 0), (120, 0)])
shield = part('shield', 'shield_body', 140.886, 67.705, (25.1, 29.1))
keys(shield.transform.scale, [(0, 100), (38, 100), (44, 112), (50, 96), (56, 100), (120, 100)])
layers += [shield_check, shield]

# ── Karakter: naik-turun pelan ───────────────────────────────────────────────
character = part('character', 'character', 0, 55.801, (34.3, 62.0))
cx, cy = character.transform.position.value
keys(character.transform.position, [(0, (cx, cy)), (60, (cx, cy - 2.5)), (120, (cx, cy))])
layers.append(character)

# ── Papan: tanda tangan, target, baris centang, badge, klip, papan ───────────
layers.append(part('sign2', 'sign2', 70.586, 160.841, (0, 0)))
layers.append(part('sign1', 'sign1', 70.586, 154.018, (0, 0)))

target = part('target', 'target', 130.02, 145.034, (16.1, 16.1))
keys(target.transform.scale, [(0, 100), (78, 100), (84, 115), (90, 96), (95, 100), (120, 100)])
layers.append(target)

row_ys = [80.345, 102.936, 125.528]
for i, ry in enumerate(row_ys):
    start = 8 + i * 9
    check = part(f'row{i + 1}_check', 'row_check', 68.921, ry, (9.6, 9.3))
    keys(check.transform.scale, [
        (0, 0), (start, 0), (start + 6, 120), (start + 10, 100),
        (100 + i * 2, 100), (108 + i * 2, 0), (120, 0),
    ])
    layers.append(check)
for i, ry in enumerate(row_ys):
    layers.append(part(f'row{i + 1}_box', 'row_box', 68.921, ry, (9.6, 9.5)))
    layers.append(part(f'row{i + 1}_lines', 'row_lines', 68.921, ry, (0, 0)))

layers.append(part('badge', 'badge', 81.845, 47.0, (31.4, 13.4)))
layers.append(part('clip', 'clip', 59.741, 15.301, (0, 0)))
layers.append(part('board', 'board', 59.741, 15.301, (0, 0)))

# ── Blob latar: "bernapas" ───────────────────────────────────────────────────
blob = part('blob', 'blob', 1.223, 0, (89.0, 64.0))
keys(blob.transform.scale, [(0, 100), (60, 104), (120, 100)])
layers.append(blob)

for layer in layers:
    anim.add_layer(layer)
# add_layer menaruh layer baru di atas; balik agar urutan sesuai list (atas → bawah).
anim.layers = layers

out = sys.argv[1] if len(sys.argv) > 1 else 'account_verified.json'
data = anim.to_dict()
data['nm'] = 'Akun Terverifikasi'


def _round(x):
    # Bulatkan 2 desimal agar file lebih kecil.
    if isinstance(x, float):
        v = round(x, 2)
        return int(v) if v == int(v) else v
    if isinstance(x, list):
        return [_round(i) for i in x]
    if isinstance(x, dict):
        return {k: _round(v) for k, v in x.items()}
    return x


data = _round(data)
with open(out, 'w') as f:
    json.dump(data, f, separators=(',', ':'))
print('ok', out, len(json.dumps(data, separators=(',', ':'))), 'bytes', len(layers), 'layers')
