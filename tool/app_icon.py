"""python3 tool/app_icon.py <chr_orbi_big.webp> : draws the app icon in every size that iOS and the web ask for.

A stand-in until there is a painted icon: Orbi is only 211 x 240 pixels in the game's art.
"""
import json, math, random, sys
from PIL import Image, ImageDraw, ImageFilter
n = 1024
im = Image.new('RGB', (n, n)); px = im.load()
for y in range(n):
    for x in range(n):
        d = min(1, math.hypot(x - n * .5, y - n * .45) / (n * .75)); a, b = (110, 72, 214), (14, 20, 51)
        px[x, y] = tuple(round(p + (q - p) * d ** .9) for p, q in zip(a, b))
random.seed(5); dr = ImageDraw.Draw(im)
for _ in range(46):
    x, y, r = random.random() * n, random.random() * n, random.choice([3, 4, 5, 8]); dr.ellipse((x - r, y - r, x + r, y + r), fill=(245, 243, 255))
o = Image.open(sys.argv[1]).convert('RGBA'); o = o.crop(o.getbbox()); k = n * .84 / max(o.size); o = o.resize((round(o.width * k), round(o.height * k)), Image.LANCZOS)
at = ((n - o.width) // 2, (n - o.height) // 2)
glow = Image.new('RGBA', (n, n)); glow.paste((61, 220, 255, 150), at, o.getchannel('A')); glow = glow.filter(ImageFilter.GaussianBlur(46)); im.paste(glow, (0, 0), glow); im.paste(o, at, o)
d = 'apps/mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset'
for i in json.load(open(d + '/Contents.json'))['images']:
    s = round(float(i['size'].split('x')[0]) * float(i['scale'][0])); im.resize((s, s), Image.LANCZOS).save(f"{d}/{i['filename']}")
for s, f in ((192, 'Icon-192'), (512, 'Icon-512'), (192, 'Icon-maskable-192'), (512, 'Icon-maskable-512')): im.resize((s, s), Image.LANCZOS).save(f'apps/mobile/web/icons/{f}.png')
im.resize((32, 32), Image.LANCZOS).save('apps/mobile/web/favicon.png')
for s, f in ((48, 'mdpi'), (72, 'hdpi'), (96, 'xhdpi'), (144, 'xxhdpi'), (192, 'xxxhdpi')): im.resize((s, s), Image.LANCZOS).save(f'apps/mobile/android/app/src/main/res/mipmap-{f}/ic_launcher.png')
im.resize((360, 360), Image.LANCZOS).save('/tmp/app_icon.png')
