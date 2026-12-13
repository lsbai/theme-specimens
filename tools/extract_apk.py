"""Reproduce evidence for the APK's Material 3 theme constants (no execution)."""
from pathlib import Path
import hashlib,json,zipfile,argparse
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('apk',nargs='?',type=Path,default=root/'base.apk');args=parser.parse_args()
seeds=[('可可棕',0xff795548),('晴空蓝',0xff03a9f4),('明黄',0xffffff00),('雾蓝灰',0xffbbc9cc),('嫩叶绿',0xffabd397),('藕粉',0xffd8c0c3),('鸢尾紫',0xff665390)]
def encoded(n):
    result=[]
    while n>63:
        result.append(n&127);n>>=7
    return bytes(result+[n+192])
with zipfile.ZipFile(args.apk) as archive:
    binary=archive.read('lib/arm64-v8a/libapp.so')
    fonts=json.loads(archive.read('assets/flutter_assets/FontManifest.json'))
report={'apkSha256':hashlib.sha256(args.apk.read_bytes()).hexdigest(),'package':'com.qytapp.clients.apex','version':'7.5.1','appLabel':'青云梯-极速版','seeds':[],'variants':{},'fonts':fonts}
for name,value in seeds:
    pattern=encoded(value);offset=binary.find(pattern)
    if offset<0:raise SystemExit(f'Missing seed constant: {name}')
    report['seeds'].append({'name':name,'argb':f'{value:08X}','encoding':'Dart signed varint, end marker 0xC0','bytes':pattern.hex(),'fileOffset':hex(offset)})
for name in ['content','tonalSpot','fidelity','vibrant','expressive','neutral','monochrome','rainbow','fruitSalad']:
    matches=[hex(binary.find(pattern)) for pattern in [name.encode(),(name[0].upper()+name[1:]).encode()] if binary.find(pattern)>=0]
    if not matches:raise SystemExit(f'Missing variant: {name}')
    report['variants'][name]=matches
(root/'analysis/theme-lab/提取证据.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
print('Verified 7 seeds, 9 variant names and font manifest; evidence saved.')
