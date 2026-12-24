"""All 23 steps of Palms Down in the chosen look (3, Rings). Writes screens.json, which shot.js photographs."""
from gen import *
LIME='#B6FF3C';SOFT='#B9B6CC';PANEL='#1A1828';EDGE='#4a4668';NAME='Palms Down'
S=lambda x:scr(x,BK,'#fff',F3)
pp=lambda t,s=17,st='':p(t,s,f'color:{SOFT};font-weight:400;'+st)
box=lambda y,x,st='':ab(f'left:26px;right:26px;top:{y}px;{st}',x)
C0='text-align:center'
def big(t,cy,s=128): return ab(f'left:0;right:0;top:{cy-s/2:.0f}px;text-align:center;font-weight:600;font-size:{s}px;line-height:1;letter-spacing:-.06em;text-indent:-.06em',t)
def btm(a,b=None,b_=42): return ab(f'left:26px;right:26px;bottom:{b_}px;display:flex;flex-direction:column;gap:4px',b3(a)+(b3(b,'transparent','#fff','height:48px;font-size:17px;font-weight:500') if b else ''))
def bar(t,x=''): return ab('left:26px;right:26px;top:66px;height:44px;display:flex;align-items:center;gap:12px',f'<b style="font-weight:600;font-size:22px;letter-spacing:-.03em;flex:1">{t}</b>{x}')
X=cir('x','#26243A','#fff')
apps=lambda s=44:f'<div style="display:flex;gap:10px;justify-content:center">'+''.join(app(i,s,f'box-shadow:0 0 0 1px {EDGE}' if i==0 else '') for i in range(6))+'</div>'
def mini(cx,cy,r,w,col,n=10,on=10): # one-color ring of separate pieces
    d=''
    for i in range(n):
        g=360/n;a=-90+i*g+g*.09;b=a+g*.82;q=lambda t:(cx+r*math.cos(math.radians(t)),cy+r*math.sin(math.radians(t)));u,v=q(a),q(b);d+=f'<path d="M{u[0]:.1f} {u[1]:.1f}A{r} {r} 0 0 1 {v[0]:.1f} {v[1]:.1f}" stroke="{col if i<on else "#26243A"}" stroke-width="{w}" fill="none"/>'
    return d
MV=[('Push-ups',LIME,'s_pu_s','10',.98),('Squats','#19E3C0','s_squat_s','10',.52),('Lunges','#1FC4F5','s_lunge_s','10',.6),('Jumping jacks','#7A6BFF','s_jackm_f','20',.5),('Sit-ups','#EE45D8','s_situp_s','10',.74),('Plank','#FF4B9A','s_plank_s','40 sec',.98)]
def badge(i,sz):
    t,c,f,n,k=MV[i];r=sz/2;m=sz*.62
    return f'<span style="position:relative;width:{sz}px;height:{sz}px;flex:none;display:flex;align-items:center;justify-content:center"><svg viewBox="0 0 {sz} {sz}" width="{sz}" height="{sz}" style="position:absolute;inset:0">{mini(r,r,r-sz*.055,sz*.1,c)}</svg><img src="img/{f}.webp" style="max-width:{m*k**.35:.0f}px;max-height:{m*.92:.0f}px;display:block"></span>'
def opening(): return S(bar(f'<span style="display:flex;align-items:center;gap:11px">{logo("C",40,f"box-shadow:0 0 0 1px {EDGE}")}{NAME}</span>')+ring(10,195,318,142,40)+img('s_pu_s','left:104px;top:270px;width:182px')+box(520,h3('Push-ups open your apps',42)+pp('1 push-up is 1 minute. Locking apps is free, with no account.',17,'margin-top:14px'))+btm('Start'))
def place():
    g=f'<svg viewBox="0 0 390 260" style="position:absolute;left:0;top:360px;width:390px"><rect x="0" y="222" width="390" height="38" fill="#26243A"/><rect x="354" y="0" width="36" height="222" fill="#26243A"/><g transform="translate(334 220) rotate(14)"><rect x="-12" y="-92" width="14" height="92" rx="5" fill="{LIME}"/></g><path d="M302 168 L70 62 M302 190 L40 204" stroke="{LIME}" stroke-width="3" stroke-dasharray="3 9" stroke-linecap="round"/></svg>'
    return S(g+img('s_pu_s','left:30px;top:466px;width:236px')+box(84,h3('Lean your phone on a wall',42)+pp('Put it on the floor, screen facing you, about three steps away. The camera counts for you.',18,'margin-top:16px'))+btm('Continue','Test it later',38))
def camr(n,tot,sub,card=''):
    return S('<div style="position:absolute;inset:0;background:url(img/cam1.jpg) center/cover;filter:saturate(.75) brightness(.62)"></div>'+ab('left:0;right:0;top:0;height:400px;background:linear-gradient(rgba(11,10,20,.86),rgba(11,10,20,0))')+ab('left:0;right:0;bottom:0;height:150px;background:linear-gradient(rgba(11,10,20,0),rgba(11,10,20,.8))')+ring(n,195,230,112,30,'rgba(255,255,255,.26)',tot)+big(str(n),230,122)+card+ab('left:26px;right:26px;bottom:44px;display:flex;justify-content:space-between;align-items:center;font-weight:500;font-size:20px',f'<span>{sub}</span>{cir("x","rgba(11,10,20,.75)","#fff")}'))
def works(): return S(ring(3,195,268,130,38,tot=3)+ic('check',110,2.4,'#fff','position:absolute;left:140px;top:213px')+box(470,h3('It counted all three',42)+pp('The camera works, so you will never be stuck. Now pick the apps to lock.',18,'margin-top:16px'))+btm('Continue'))
def setsize(n=10):
    o=''.join(f'<div style="flex:1;height:66px;border-radius:33px;display:flex;align-items:center;justify-content:center;font-weight:600;font-size:24px;{"background:#fff;color:"+BK if x==n else "background:#26243A"}">{x}</div>' for x in(5,10,15,20))
    return S(box(80,h3('How many to open your apps?',38))+ring(n,195,338,116,34,tot=n)+big(str(n),322,104)+ab(f'left:0;right:0;top:376px;{C0};font-size:16px;color:{SOFT}','push-ups')+box(500,'That opens them for 10 minutes',f'{C0};font-weight:500;font-size:18px')+box(548,o,'display:flex;gap:10px')+box(640,pp('Knee push-ups count too.',16,C0))+btm('Lock my apps'))
def homes(n,ti,bt,note='',unit='minutes'):
    st=f'<span style="display:flex;align-items:center;gap:7px;font-weight:500;font-size:16px">{ic("lock" if n==0 else "unlock",20,2.2)}{"6 locked" if n==0 else "6 open"}</span>'
    tb=ab('left:24px;right:24px;bottom:32px;display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px',''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:5px;font-weight:500;font-size:14px">{ic(i,25,2)}{t}</div>' for i,t in [('moves','Moves'),('chart','Week'),('gear','Settings')]))
    return S(bar(NAME,st)+ring(n,195,292,132,40)+big(str(n),276,122)+ab(f'left:0;right:0;top:338px;{C0};font-weight:400;font-size:17px;color:{SOFT}',unit)+box(482,h3(ti,30,C0))+box(534,apps())+(box(600,pp(note,16,C0)) if note else '')+btm(bt,None,114)+tb)
def done(): return S(ring(10,195,280,142,42)+big('10',264,122)+ab(f'left:0;right:0;top:328px;{C0};font-size:17px;color:{SOFT}','minutes')+box(484,h3('Your apps are open',40)+pp('Go back to what you were opening. Time only runs down while you use a locked app.',18,'margin-top:14px'))+btm('Done','Do 10 more, get 10 more',36))
def sh(t,s,a,b): return shield(t,s,a,b,BK,'#fff',LIME,BK,logo('C',92,f'box-shadow:0 0 0 2px {EDGE}'),F3)
import re,os
SRC=os.path.join(os.environ.get('PALMS_REPO','/home/user/pushup-unlock-ios'),'')
days=lambda weeks:[(('PSLJUK').index(x[0]),int(x[1])) for w in weeks for x in w.split()]
PG=[('',b,c,days(re.findall(r'"([PSLJUK\d ]+)"',d))) for b,c,d in re.findall(r'Program\("[a-z-]+", "([^"]+)", "([^"]+)",(.*?)\]?\),?\n',open(SRC+'Core/Sources/Program.swift').read(),re.S)]
PG+=[('',p['name'],p['line'],days(p['weeks'])) for p in json.load(open(SRC+'next/programs.json'))]
def pring(k,sz,done=0):
    d='';c=sz/2;R=sz*.435;q=lambda t:(c+R*math.cos(math.radians(t)),c+R*math.sin(math.radians(t)))
    for n,(m,_) in enumerate(PG[k][3]):
        g=360/28;a=-90+n*g+g*.09;u,v=q(a),q(a+g*.82);d+=f'<path d="M{u[0]:.1f} {u[1]:.1f}A{R} {R} 0 0 1 {v[0]:.1f} {v[1]:.1f}" stroke="{MV[m][1]}" stroke-width="{sz*.13}" fill="none" opacity="{1 if not done or n<done else .28}"/>'
    return f'<svg viewBox="0 0 {sz} {sz}" width="{sz}" height="{sz}" style="flex:none;display:block">{d}</svg>'
def prow(k,t,sub,st='',sel=False,done=0,x='',h=104): return f'<div style="min-height:{h}px;border-radius:26px;display:flex;align-items:center;gap:16px;padding:8px 18px 8px 12px;{"background:#26243A" if sel else ""}">{pring(k,82,done)}<div style="flex:1"><div style="font-weight:600;font-size:21px;letter-spacing:-.02em">{t}</div><div style="font-size:16px;line-height:1.3;color:{SOFT};margin-top:3px">{sub}</div>'+(f'<div style="font-size:15px;font-weight:500;margin-top:3px;color:{SOFT if st.startswith("Opens") else LIME}">{st}</div>' if st else '')+f'</div>{x}</div>'
def moves(paid=False):
    r=prow(0,'4-week programs','They pick the move for each day',x=f'<span style="width:32px;display:flex;justify-content:center">{ic("right",18,2.4,SOFT)}</span>',h=100)
    for i,(t,c,f,n,k) in enumerate(MV):
        sel=(i==1 if paid else i==0);lk=i and not paid
        r+=f'<div style="height:100px;border-radius:26px;display:flex;align-items:center;gap:16px;padding:0 18px 0 12px;{"background:#26243A" if sel else ""}">{badge(i,82)}<div style="flex:1"><div style="font-weight:600;font-size:21px;letter-spacing:-.02em">{t}</div><div style="font-size:16px;color:{SOFT};margin-top:3px">{n} for 10 min</div></div>'+(f'<span style="width:32px;height:32px;border-radius:50%;background:{LIME};color:{BK};display:flex;align-items:center;justify-content:center">{ic("check",18,3)}</span>' if sel else f'<span style="width:32px;display:flex;justify-content:center;color:{SOFT}">{ic("lock",21,2)}</span>' if lk else '')+'</div>'
    return S(bar('Pick your move',X)+ab('left:14px;right:14px;top:116px;display:flex;flex-direction:column;gap:2px',r))
def fig(i,h,col): return f'<span style="display:block;width:100%;height:{h}px;background:{col};-webkit-mask:url(img/{MV[i][2]}.webp) center/contain no-repeat"></span>'
def pay():
    g=''.join(f'<div style="flex:1;text-align:center">{fig(i,44,MV[i][1])}<span style="font-weight:500;font-size:14px;display:block;margin-top:7px">{["","Squats","Lunges","Jacks","Sit-ups","Plank"][i]}</span></div>' for i in range(1,6))
    return S(bar('All Moves',X)+ring(10,195,246,101,25)+ab(f'left:0;right:0;top:207px;{C0}',f'<div style="font-weight:600;font-size:46px;letter-spacing:-.045em;line-height:1.1">$4.99</div><div style="font-size:17px;color:{SOFT}">a month</div>')+ab('left:16px;right:16px;top:384px;display:flex',g)+box(484,h3('Arms tired? Let your legs open your apps.',31)+pp('Five more moves, and a 4-week program that picks the move for you. An app update brings a new program every month. Locking and push-ups stay free.',17,'margin-top:12px'))+ab('left:26px;right:26px;bottom:104px',b3('Subscribe for $4.99 a month','#fff'))+ab(f'left:0;right:0;bottom:74px;{C0};font-size:14px;color:{SOFT}','Renews automatically every month until you cancel')+foot(SOFT,'26px',32))
def programs():
    r=prow(1,PG[1][1],PG[1][2],'New')+prow(0,PG[0][1],PG[0][2],'Following, day 10',True,9)
    return S(bar('4-week programs',X)+ab('left:14px;right:14px;top:122px;display:flex;flex-direction:column;gap:4px',r))
def program():
    t=''
    for w in range(4):
        t+=f'<div style="font-weight:500;font-size:17px;margin:20px 0 9px">Week {w+1}</div><div style="display:flex;gap:6px">'
        for d in range(7):
            m,n=PG[0][3][w*7+d];dn=w*7+d<9;c=BK if dn else MV[m][1]
            t+=f'<div style="flex:1;height:62px;border-radius:12px;padding:7px 5px 0;text-align:center;background:{MV[m][1] if dn else "#26243A"};color:{c}">{fig(m,26,c)}<b style="font-weight:600;font-size:15px">{n}</b></div>'
        t+='</div>'
    return S(ab('right:18px;top:62px',X)+ab('left:26px;right:26px;top:118px;display:flex;gap:20px;align-items:center',f'<div style="position:relative">{pring(0,112,9)}<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.1"><b style="font-weight:600;font-size:32px">9</b><span style="font-size:14px;color:{SOFT}">of 28</span></div></div><div style="flex:1">{h3(PG[0][1],34)}{pp(PG[0][2],17,"margin-top:8px")}</div>')+box(232,t)+ab('left:26px;right:26px;bottom:42px',b3('Stop following','#fff')))
def week():
    v=[20,35,10,40,30,55,10];d='Fri Sat Sun Mon Tue Wed Today'.split();o=''
    for i,x in enumerate(v):
        k=x//5
        o+=f'<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:center;gap:5px;height:372px"><b style="font-weight:600;font-size:18px;margin-bottom:4px">{x}</b>'+''.join(f'<i style="width:100%;height:20px;border-radius:4px;background:{ring_cols[min(j,9)]}"></i>' for j in reversed(range(k)))+f'<span style="font-size:13px;margin-top:6px;color:{"#fff" if i==6 else SOFT};font-weight:{600 if i==6 else 400}">{d[i]}</span></div>'
    return S(bar('This week',X)+box(140,f'<div style="font-weight:600;font-size:92px;line-height:1;letter-spacing:-.05em">200</div><div style="font-size:18px;margin-top:8px;color:{SOFT}">push-ups, 200 minutes earned</div>')+ab('left:26px;right:26px;top:330px;display:flex;gap:9px',o)+box(742,'Best day: Wednesday, 55',f'{C0};font-weight:500;font-size:17px'))
def settings():
    def row(t,v,s=''): return f'<div style="display:flex;align-items:center;gap:12px;min-height:60px;border-bottom:1px solid #2d2a42;font-weight:500;font-size:18px"><div style="flex:1">{t}'+(f'<div style="font-weight:400;font-size:15px;margin:2px 0 10px;line-height:1.3;color:{SOFT}">{s}</div>' if s else '')+f'</div>{v}</div>'
    tg=lambda on:f'<span style="width:54px;height:32px;border-radius:16px;background:{LIME if on else "#3a3750"};display:flex;justify-content:{"flex-end" if on else "flex-start"};padding:3px"><i style="width:26px;height:26px;border-radius:50%;background:{BK if on else "#fff"}"></i></span>'
    v=lambda t:f'<span style="font-weight:400;color:{SOFT}">{t}</span>';a=ic('right',20,2.2,SOFT)
    return S(bar('Settings',X)+box(118,row('Locked apps',v('6'),'Changing these costs one set')+row('Lock hours',v('Always'))+row('Set size',v('10'))+row('Warn me at 1 minute',tg(0))+row('Count without the camera',tg(0),'Tap the screen with your nose')+row('Read the count aloud',tg(1))+row('Pause all locks',a,'Also costs one set')+row('Manage subscription',a,'Renews Mar 24, 2027')+row('Restore purchase',a)+row('Export my history',a,'A table for Numbers or Excel')+row('Delete my history',a)+row('Send feedback',a)+row('Help and contact',a)))
def dayring(lit,w):
    d=''
    for i in range(24):
        import math
        a0,a1=[math.radians(-90+(i+f)*15) for f in (.09,.91)];r=43.5
        d+=f'<path d="M{50+r*math.cos(a0):.2f} {50+r*math.sin(a0):.2f}A{r} {r} 0 0 1 {50+r*math.cos(a1):.2f} {50+r*math.sin(a1):.2f}" stroke="{ring_cols[i*10//24] if i in lit else "#26243A"}" stroke-width="13" fill="none"/>'
    return f'<svg viewBox="0 0 100 100" width="{w}" height="{w}" style="display:block">{d}</svg>'
def hours():
    pill=lambda t,on:f'<div style="flex:1;height:56px;border-radius:28px;background:{"#fff" if on else "#26243A"};color:{BK if on else "#fff"};font-weight:600;font-size:18px;display:flex;align-items:center;justify-content:center">{t}</div>'
    day=lambda t,on:f'<div style="width:46px;height:46px;border-radius:50%;background:{"#fff" if on else "#26243A"};color:{BK if on else "#fff"};font-weight:600;font-size:17px;display:flex;align-items:center;justify-content:center">{t}</div>'
    row=lambda t,v:f'<div style="display:flex;align-items:center;height:62px;border-bottom:1px solid #2d2a42;font-weight:500;font-size:18px"><div style="flex:1">{t}</div><span style="background:#26243A;border-radius:10px;padding:6px 12px;font-weight:400;font-size:17px">{v}</span></div>'
    return S(bar('Lock hours',X)+ab('left:85px;top:132px',dayring(range(9,17),220))+ab(f'left:0;right:0;top:206px;{C0};font-weight:600;font-size:44px;letter-spacing:-.03em','8h')+ab(f'left:0;right:0;top:258px;{C0};font-size:16px;color:{SOFT}','a day')
     +box(374,f'<div style="display:flex;gap:10px">{pill("Always",0)}{pill("Set times",1)}</div><div style="display:flex;justify-content:space-between;margin-top:20px">{"".join(day(t,i in range(1,6)) for i,t in enumerate("SMTWTFS"))}</div><div style="margin-top:10px">{row("From","9:00 AM")}{row("Until","5:00 PM")}</div>'+pp('Outside these hours your apps are open, and your earned minutes wait.',17,'margin-top:18px'))
     +ab(f'left:0;right:0;bottom:110px;{C0};font-size:15px;color:{SOFT}','Changing the hours costs one set')+btm('Save'))
def off(): return homes(10,'Your 6 apps are open','Do 10 more','Next lock: Mon 9:00 AM<br>Your minutes wait until then.')
def tap(): return S(big('4',178,150)+ring(4,195,456,136,36)+ab('left:105px;top:366px;width:180px;height:180px;border-radius:50%;background:#fff')+ab(f'left:0;right:0;top:442px;{C0};font-weight:600;font-size:23px;color:{BK}','Nose here')+box(660,pp('Lay the phone flat under your face. Each touch is one push-up. No camera needed.',18,C0)))
def lost(): return camr(4,10,'6 more to open',box(392,h3('I can’t see your elbows',28)+p('Move back a step, or turn on a light. Your 4 push-ups are saved.',17,'margin-top:8px;font-weight:400'),f'background:#fff;color:{BK};border-radius:28px;padding:22px'))
def miss(): return camr(4,10,'6 more to open',box(392,h3('Go lower',28)+p('That one didn’t count.',17,'margin-top:8px;font-weight:400'),f'background:#fff;color:{BK};border-radius:28px;padding:22px'))
def refused(): return S(ring(0,195,262,130,38)+ic('lock',96,1.8,'#fff','position:absolute;left:147px;top:212px')+box(466,h3('Apps can’t lock yet',40)+pp(f'{NAME} needs Screen Time access, and it is turned off. Turn it on in iPhone Settings, then come back here.',18,'margin-top:14px'))+btm('Open Settings','Just count push-ups',36))
def flow3(): return [opening(),place(),alert(place(),f'“{NAME}” Would Like to Access the Camera','The camera counts your exercise. For example, in a push-up it sees your elbows bend and straighten and adds one. Nothing is recorded or sent.',["Don’t Allow","Allow"]),camr(2,3,'1 more to test it'),works(),alert(works(),f'“{NAME}” Would Like to Access Screen Time',f'Providing “{NAME}” access to Screen Time may allow it to see your activity data, restrict content, and limit the usage of apps and websites.',["Don’t Allow","Continue"]),picker(),setsize(),homes(0,'Your 6 apps are locked','Do 10 push-ups'),
 sh('This app is locked','Do 10 push-ups to open it<br>for 10 minutes.','Do 10 push-ups','Skip once today'),camr(7,10,'3 more to open'),done(),homes(8,'Your 6 apps are open','Do 10 more','Time stops when you put the phone down.'),sh('Time’s up','Do 10 push-ups for<br>10 more minutes.','Do 10 push-ups','Close'),homes(5,'Skip used','Do 10 more','Your next skip is tomorrow.'),
 moves(),pay(),moves(True),week(),settings(),tap(),lost(),refused(),programs(),program(),miss(),hours(),off()]
if __name__=='__main__':
    json.dump({f'step{j+1:02d}':x for j,x in enumerate(flow3())},open('screens.json','w'));json.dump({'C':logo('C',1024,'border-radius:0')},open('logos.json','w'))
