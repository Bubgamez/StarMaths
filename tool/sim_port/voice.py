"""Packs Orbi's recorded voice for the app.

python3 voice.py <prototype/audio/clips> <apps/mobile/assets/voice> [kbit/s, default 20]
The simulation's MP3 packs are cut into clips, made smaller (Ogg Opus) and put in new packs.
index.json: spoken line -> [pack, first byte, length].
"""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

src, out, rate = sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else '20'
lines = json.loads(re.search(r'\{.*\}', open(f'{src}/manifest.js', encoding='utf8').read(), re.S).group(0))
packs = {}
def pack(n):
    if n not in packs:
        b = open(f'{src}/p{n:03d}.mp3', 'rb').read()
        if b[:3] == b'ID3':
            b = b[10 + (b[6] << 21 | b[7] << 14 | b[8] << 7 | b[9]):]
        packs[n] = b
    return packs[n]
def opus(c):
    n, at, size = c
    r = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'mp3', '-i', 'pipe:0', '-map_metadata', '-1', '-ac', '1', '-c:a', 'libopus', '-b:a', f'{rate}k',
                        '-application', 'audio', '-frame_duration', '60', '-f', 'ogg', 'pipe:1'], input=packs[n][at:at + size], capture_output=True)
    if r.returncode or not r.stdout:
        raise SystemExit(f'{c}: {r.stderr.decode()}')
    return r.stdout
clips = sorted({tuple(c) for c in lines.values()})
if os.environ.get('ONLY'): clips = clips[:int(os.environ['ONLY'])]
for c in clips: pack(c[0])
with ThreadPoolExecutor(os.cpu_count() * 2) as ex: made = list(ex.map(opus, clips))
os.makedirs(out, exist_ok=True)
for f in os.listdir(out):
    if re.fullmatch(r'v\d+\.bin', f): os.remove(f'{out}/{f}')
where, buf, n = {}, bytearray(), 0
def flush():
    global buf, n
    open(f'{out}/v{n:03d}.bin', 'wb').write(buf); buf = bytearray(); n += 1
for c, b in zip(clips, made):
    if buf and len(buf) + len(b) > 1 << 20: flush()
    where[c] = [n, len(buf), len(b)]; buf += b
if buf: flush()
json.dump({k: where[tuple(c)] for k, c in lines.items() if tuple(c) in where}, open(f'{out}/index.json', 'w', encoding='utf8'), ensure_ascii=False, separators=(',', ':'))
print(len(clips), 'clips,', sum(map(len, made)) // 1000, 'kB from', sum(c[2] for c in clips) // 1000, 'kB in', n, 'packs')
