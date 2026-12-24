import re,glob,os,shutil
from PIL import Image
src=open('/tmp/w/site.py').read();P=eval(re.search(r"^P=(\[.*?\]\)\])\n",src,re.S|re.M).group(1))
O='/tmp/w/site3';shutil.rmtree(O,ignore_errors=True);os.makedirs(O+'/i')
for f in glob.glob('/tmp/w/d/o/step*.png'): Image.open(f).convert('RGB').save(f'{O}/i/{os.path.basename(f)[:-4]}.webp',quality=86,method=3)
for k in 'ABCD': shutil.copy(f'/tmp/w/site/i/logo{k}.webp',O+'/i/')
fix={'The yellow drains as minutes go.':'One piece of the ring goes dark each minute.','Shows where to put it. You can test it later if you are not at home.':'Shows where to put it. You can test it later if you are not at home.'}
ph=lambda n,t,s:f'<figure><img src="i/{n}.webp" width="780" height="1688" loading="lazy" alt="{t} screen"><figcaption><b>{t}</b>{s}</figcaption></figure>'
W=''.join(f'<section class="w"><h2>{t}</h2><div class="steps">'+''.join(ph(f'step{s+j:02d}',f'{s+j}. {a}',fix.get(b,b)) for j,(a,b) in enumerate(xs))+'</div></section>' for t,s,xs in P)
G=''.join(f'<div class="lg"><img src="i/logo{k}.webp" width="512" height="512" alt="Logo {k}"><p>{k}. {n}</p></div>' for k,n in [('A','Planted'),('B','Athlete'),('D','Rise')])
html=f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Palms Down: every screen</title><meta name="claude:search" content="Design page for Palms Down, an iPhone app that locks chosen apps until you do push-ups. Shows the chosen Rings look on all 23 steps, plus the ring logo."><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Lexend:wght@400;500;600&display=swap"><style>
:root{{color-scheme:dark}}*{{box-sizing:border-box;min-width:0}}body{{margin:0;background:#16142A;color:#fff;font:400 17px/1.5 Lexend,system-ui,sans-serif;overflow-x:clip}}
.w{{max-width:1240px;margin:auto;padding:0 20px}}h1,h2,p{{margin:0}}h1,h2{{font-weight:600;letter-spacing:-.04em;line-height:1.05;text-wrap:balance}}h1{{font-size:clamp(44px,7vw,84px)}}h2{{font-size:clamp(28px,3.4vw,38px)}}
header{{background:#0B0A14;overflow:hidden}}header .w{{display:grid;grid-template-columns:minmax(0,1.15fr) minmax(0,1fr);gap:40px;align-items:center;padding-top:56px}}.t img{{width:104px;height:auto;border-radius:22.5%;box-shadow:0 0 0 2px #4a4668;margin-bottom:26px}}header p{{margin:20px 0 56px;font-size:19px;max-width:30em;color:#CFCDDE}}.hp{{display:flex;gap:16px;margin-bottom:-60px}}.hp img{{width:50%;height:auto;border-radius:12%/5.6%;box-shadow:0 0 0 5px #2b2842}}
section{{padding-block:64px 0!important}}.steps{{display:grid;grid-template-columns:repeat(auto-fill,minmax(190px,1fr));gap:32px 22px;margin-top:28px}}
figure{{margin:0}}figure img{{display:block;width:100%;height:auto;border-radius:12%/5.6%;box-shadow:0 0 0 4px #34304f}}figcaption{{margin-top:14px;font-size:15px;line-height:1.4;color:#CFCDDE}}figcaption b{{display:block;font-weight:600;font-size:16px;color:#fff}}
.lgs{{display:flex;gap:24px;margin-top:24px}}.lg{{width:150px}}.lg img{{width:100%;height:auto;border-radius:22.5%}}.lg p{{margin-top:10px;font-size:15px}}.sec>p{{margin-top:12px;color:#CFCDDE;max-width:42em}}
footer.w{{padding:56px 20px 64px;font-size:14px;color:#B9B6CC}}footer a{{color:inherit}}
@media(max-width:820px){{header .w{{grid-template-columns:minmax(0,1fr);gap:0}}header p{{margin-bottom:32px}}.hp{{max-width:420px}}.steps{{grid-template-columns:repeat(2,minmax(0,1fr));gap:26px 16px}}}}
</style></head><body><header><div class="w"><div class="t"><img src="i/logoC.webp" width="512" height="512" alt="Palms Down icon"><h1>Palms Down</h1><p>Your apps stay locked until you do push-ups. Each push-up lights one piece of the ring and earns one minute. This is look 3 on all 23 steps.</p></div><div class="hp"><img src="i/step11.webp" width="780" height="1688" alt="Counting push-ups"><img src="i/step13.webp" width="780" height="1688" alt="Minutes left"></div></div></header>
{W}<section class="w sec"><h2>Other logos</h2><p>The app uses logo C, which was drawn with look 3. These three still fit if you prefer one.</p><div class="lgs">{G}</div></section>
<footer class="w">App icons and numbers on the screens are samples. The person in the camera screens is a sample photo, used here only and not in the app: <a href="https://www.flickr.com/photos/goawayreadsomebooks/8557862627">Christopher Jimenez</a>, <a href="https://creativecommons.org/licenses/by/2.0/">CC BY 2.0</a>, cropped and darkened. The drawn athletes are our own.</footer></body></html>'''
open(O+'/index.html','w').write(html)
