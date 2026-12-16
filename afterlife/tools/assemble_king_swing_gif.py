"""Assemble a staged King attack preview after running king_sword_swing_preview.gd.

This only processes rendered test frames; it changes no gameplay or resources.
Run with Pillow installed, then optionally delete tests/king_swing_frames/.
"""
from pathlib import Path
from PIL import Image
root = Path(__file__).resolve().parent.parent
files = sorted((root / 'tests/king_swing_frames').glob('frame_*.png'))
if len(files) != 36:
    raise SystemExit(f'Expected 36 rendered frames, found {len(files)}')
frames = [Image.open(p).convert('RGB').resize((768,432), Image.Resampling.LANCZOS)
          .quantize(colors=96, method=Image.Quantize.MEDIANCUT) for p in files]
frames[0].save(root/'hollow_king_edge_swing.gif', save_all=True,
               append_images=frames[1:], duration=85, loop=0,
               optimize=True, disposal=2)
print('Wrote staged, slowed King swing preview')
