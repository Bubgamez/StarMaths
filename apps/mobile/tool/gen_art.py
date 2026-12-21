# Usage: python3 tool/gen_art.py assets/art lib/art/art.dart
import os,sys
d=sys.argv[1]
names=sorted(f[:-5] for f in os.listdir(d) if f.endswith('.webp'))
def camel(s):
    p=s.split('_'); return p[0]+''.join(x[:1].upper()+x[1:] for x in p[1:])
out=["// GENERATED from the Cinematic 2.5D art pack (v1.1). Do not edit by hand.",
"// Regenerate with tool/gen_art.py after adding files to assets/art/.",
"// Flutter picks 2.0x/ and 3.0x/ variants automatically by screen density.","",
"/// Paths to every image in assets/art/.","abstract final class Art {",
"  static const _d = 'assets/art';",""]
for n in names:
    line=f"  static const {camel(n)} = '$_d/{n}.webp';"
    if len(line)>80: line=f"  static const {camel(n)} =\n      '$_d/{n}.webp';"
    out.append(line)
out+=["","  /// Every image, for precaching and the asset test.","  static const all = ["]
out+=[f"    {camel(n)}," for n in names]
out+=["  ];","}",""]
open(sys.argv[2],'w').write('\n'.join(out))
print(len(names))
