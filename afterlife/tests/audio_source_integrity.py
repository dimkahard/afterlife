"""Reproducibility and license provenance of the CC0 orchestral samples."""
import hashlib,json
from pathlib import Path
import soundfile as sf
root=Path(__file__).resolve().parents[1]/'tools/audio_samples/vsco2'
manifest=json.loads((root/'MANIFEST.json').read_text())
assert manifest['license']=='CC0-1.0' and len(manifest['samples'])==19
assert 'CC0 1.0 Universal' in (root/'LICENSE_CC0.txt').read_text()
for name,meta in manifest['samples'].items():
 p=root/(name+'.flac.source')
 assert hashlib.sha256(p.read_bytes()).hexdigest()==meta['processed_sha256']
 assert meta['source_url'].startswith('https://raw.githubusercontent.com/sgossner/VSCO-2-CE/'+manifest['commit']+'/')
 assert sf.info(p).samplerate==32000
print(f"PASS verified CC0 source manifest, {len(manifest['samples'])} sample hashes and formats")
