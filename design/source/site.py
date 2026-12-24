import glob,os
from PIL import Image
from concurrent.futures import ThreadPoolExecutor as T
def g(f):
    n=os.path.basename(f)[:-4];im=Image.open(f).convert('RGB')
    if n.startswith('logo'): im=im.resize((512,512),Image.LANCZOS)
    im.save(f'/tmp/w/site/i/{n}.webp',quality=86,method=3)
with T(4) as e:list(e.map(g,glob.glob('/tmp/w/d/o/*.png')))
looks=[('Fill','#FF3B5C','#2A1533','The screen fills with yellow as you push, then drains as you scroll. One glance from the floor tells you where you are.','My pick'),
('Poster','#0F9D94','#fff','Bold athletes and big shapes, like a sports event poster.',''),
('Rings','#0B0A14','#fff','Ten pieces make a ring. Dark and precise, close to a fitness watch.',''),
('Bars','#ECEBF1','#14131A','One color bar for each push-up. The cleanest and lightest of the five.',''),
('Heat','#F0246E','#fff','Warm color while you work, cool color while your apps are open.','')]
cap=['First open','Locked app','Counting','Minutes left','Paid']
L=[('A','Planted','A person holding a push-up is also the loop of the padlock. It says exercise and lock in one shape.','My pick'),('B','Athlete','The look 2 poster, cut down to an icon.',''),('C','Ring','Ten pieces around an arrow pointing up.',''),('D','Rise','Five color bars that rise and fall like a push-up.',''),('E','Ten','The number the app is named after.','')]
P=[('Set up, once',1,[('Open the app','One screen, no sign-up.'),('Place the phone','Shows where to put it. You can test it later if you are not at home.'),('Allow the camera','Apple’s own question.'),('Try 3 push-ups','Proves the counter works before anything locks.'),('It works','Only now does it ask about apps.'),('Allow Screen Time','Apple’s own question. It is what lets an app lock others.'),('Choose apps','Apple’s own list. Any number, free.'),('Choose set size','5, 10, 15 or 20.'),('Locked','The home screen at zero minutes.')]),
('Every day',10,[('Tap a locked app','Your lock screen shows instead. One skip a day opens it for 5 minutes.'),('Do the set','The button opens the camera straight away. It reads the count aloud.'),('Apps open','Do more now to add more minutes.'),('Check time left','The yellow drains as minutes go.'),('Time is up','The lock comes back by itself.'),('If you used the skip','Five minutes, once a day.')]),
('When a push-up doesn’t count',26,[('It says why','Shown and said out loud, so you can fix the next one. None of the 10 closest apps we compared states this.')]),
('Paying, only if you want to',16,[('Pick a move','Push-ups are free. Tapping a locked move opens the paid screen.'),('Paid screen','$4.99 a month. It opens from a locked move, and once by itself after your first minutes are used.'),('All moves open','Back on the same list, ready to use.')]),
('Lock hours, free',27,[('Set times','Around the clock, or chosen days and hours. In Settings.'),('Outside the hours','Everything is open. Minutes you earned wait for the next lock.')]),
('Every month, a new program',24,[('Programs','Shown after the first monthly update. The app starts with Legs First, and each update adds one.'),('One program','Four weeks that pick the move for each day. It waits if you miss one.')]),
('Extras',19,[('This week','Free for everyone.'),('Settings','Changing locked apps, lock hours or pausing costs one set, so you can’t cheat in a weak moment. Scroll down for privacy and terms.')]),
('When something goes wrong',21,[('Camera refused','Lay the phone flat and touch it with your nose.'),('Can’t see you','Your count is kept.'),('Screen Time refused','It still counts push-ups.')])]
ph=lambda n,t,s='':f'<figure><img src="i/{n}.webp" width="780" height="1688" loading="lazy" alt="{t} screen">'+f'<figcaption><b>{t}</b>{s}</figcaption></figure>'
H=''
for i,(n,bg,c,d,pk) in enumerate(looks):
    H+=f'<section class="look" style="background:{bg};color:{c}"><div class="w"><div class="lh"><img src="i/logo{"ABCDE"[i]}.webp" width="84" height="84" alt="{n} icon"><h3>{i+1}. {n}</h3><p>{d}</p>{f"<strong>{pk}</strong>" if pk else ""}</div><div class="row five">'+''.join(ph(f'look{i+1}-{j+1}',cap[j]) for j in range(5))+'</div></div></section>'
G=''.join(f'<div class="lg"><img src="i/logo{k}.webp" width="512" height="512" alt="Logo {k}"><h3>{k}. {n}</h3>{f"<strong>{pk}</strong>" if pk else ""}<p>{d}</p><div class="sm"><img src="i/logo{k}.webp" style="width:60px" alt=""><img src="i/logo{k}.webp" style="width:40px" alt=""><img src="i/logo{k}.webp" style="width:28px" alt=""></div></div>' for k,n,d,pk in L)
W=''
for t,s,xs in P:
    W+=f'<h3 class="ph">{t}</h3><div class="steps">'+''.join(ph(f'step{s+j:02d}',f'{s+j}. {a}',b) for j,(a,b) in enumerate(xs))+'</div>'
html=f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Push-ups to unlock apps: looks and logos</title><meta name="claude:search" content="Design page for an iPhone app that locks chosen apps until you do push-ups. Shows five looks, five logos and an image of all 23 steps, in bright raspberry and yellow with phone mockups."><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Schibsted+Grotesk:wght@500;700;900&display=swap"><style>
:root{{color-scheme:light dark;--bg:light-dark(#fff,#1A0D20);--ink:light-dark(#2A1533,#F7EFFA);--soft:light-dark(#6B5A76,#BFAECB)}}
:root[data-theme=light]{{color-scheme:light}}:root[data-theme=dark]{{color-scheme:dark}}
*{{box-sizing:border-box;min-width:0}}body{{margin:0;background:var(--bg);color:var(--ink);font:500 17px/1.5 'Schibsted Grotesk',system-ui,sans-serif;overflow-x:clip}}
.w{{max-width:1240px;margin:auto;padding:0 20px}}h1,h2,h3,p{{margin:0}}h1,h2{{font-weight:900;letter-spacing:-.035em;line-height:1.03;text-wrap:balance}}h1{{font-size:clamp(36px,5.4vw,60px)}}h2{{font-size:clamp(30px,4vw,44px)}}h3{{font-weight:900;font-size:25px;letter-spacing:-.03em;line-height:1.1}}
header{{background:#FF3B5C;color:#2A1533;overflow:hidden}}header .w{{display:grid;grid-template-columns:minmax(0,1.1fr) minmax(0,1fr);gap:32px;align-items:end;padding-top:56px}}header p{{margin:18px 0 48px;font-size:19px;max-width:34em}}.hp{{display:flex;gap:16px;align-items:flex-end;margin-bottom:-70px}}.hp img{{width:50%;height:auto;border-radius:12%/5.6%;border:6px solid #111}}
.sec{{padding-block:64px 24px}}.sec>p{{margin-top:12px;max-width:44em;color:var(--soft)}}
.look{{padding:44px 0}}.lh{{display:grid;grid-template-columns:84px minmax(0,1fr) auto;column-gap:18px;align-items:center;margin-bottom:26px}}.lh img{{border-radius:22.5%;grid-row:1/3;box-shadow:0 0 0 2px #ffffff66}}.lh h3{{align-self:end}}.lh p{{align-self:start;grid-column:2;max-width:40em;margin-top:4px}}strong{{display:inline-block;background:#FFD400;color:#2A1533;font-weight:700;font-size:15px;padding:4px 12px;border-radius:99px;justify-self:start}}.lh strong{{grid-column:3;grid-row:1/3}}
figure{{margin:0}}figure img{{display:block;width:100%;height:auto;border-radius:12%/5.6%;border:5px solid #111;background:#111}}figcaption{{margin-top:10px;font-size:15px;line-height:1.35}}figcaption b{{display:block;font-weight:700;font-size:16px}}
.five{{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:18px}}
.lgs{{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:24px;padding-block:28px 30px}}.lg>img{{width:100%;height:auto;border-radius:22.5%;margin-bottom:16px}}.lg img{{box-shadow:0 0 0 1px #8885}}.lg p{{font-size:15.5px;line-height:1.4;margin-top:6px}}.lg strong{{margin-top:8px}}.sm{{display:flex;gap:10px;align-items:end;margin-top:14px}}.sm img{{height:auto;border-radius:22.5%}}
.ph{{margin:36px 0 18px;padding-top:14px;border-top:3px solid var(--ink)}}.steps{{display:grid;grid-template-columns:repeat(auto-fill,minmax(190px,1fr));gap:28px 20px}}
footer{{padding:48px 0 60px;font-size:14px;color:var(--soft)}}footer a{{color:inherit}}
@media(max-width:820px){{header .w{{grid-template-columns:minmax(0,1fr);gap:0}}header p{{margin-bottom:28px}}.hp{{max-width:420px}}.five{{display:flex;overflow-x:auto;scroll-snap-type:x mandatory;margin-inline:-20px;padding-inline:20px}}.five figure{{flex:0 0 58%;max-width:250px;scroll-snap-align:center}}.lgs{{grid-template-columns:repeat(2,minmax(0,1fr))}}.steps{{grid-template-columns:repeat(2,minmax(0,1fr));gap:24px 14px}}.lh{{grid-template-columns:64px minmax(0,1fr)}}.lh>img{{width:64px;height:64px}}.lh strong{{grid-column:2;grid-row:3;margin-top:8px}}}}
</style></head><body><header><div class="w"><div><h1>Your apps stay locked until you do push-ups</h1><p>Five looks, five logos and every step of the app. Pick a look by its number and a logo by its letter. Any logo can go with any look. “Drop Ten” is a working name.</p></div><div class="hp"><img src="i/look1-3.webp" width="780" height="1688" alt="Counting push-ups"><img src="i/look1-4.webp" width="780" height="1688" alt="Minutes left"></div></div></header>
<div class="w sec"><h2>Five looks</h2><p>The locked-app screen is drawn by Apple. An app can only change its color, icon, words and two buttons, so that one looks alike in all five.</p></div>{H}
<div class="w sec"><h2>Five logos</h2></div><div class="w lgs">{G}</div>
<div class="w sec" style="padding-bottom:0"><h2>Every step</h2><p>Shown in look 1. The other looks follow the same steps.</p>{W}</div>
<footer class="w">App icons, names and numbers on the screens are samples. The people in the camera screens are sample photos, used here only and not in the app: <a href="https://www.flickr.com/photos/goawayreadsomebooks/8557862627">Christopher Jimenez</a> and <a href="https://www.flickr.com/photos/windyjonas/14611286328">Jonas Nordström</a>, both <a href="https://creativecommons.org/licenses/by/2.0/">CC BY 2.0</a>, cropped and recolored. The drawn athletes are our own.</footer></body></html>'''
open('/tmp/w/site/index.html','w').write(html)
