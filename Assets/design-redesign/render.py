# Draws the On Air redesign mockups. Usage: python3 render.py [iphone|ipad|mac ...] [--out DIR]
import argparse,os,random,subprocess,tempfile
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
from phone import *
CH='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
DOT='#C3C9EA'
def H1(s,z=40): return f'<h1 style="margin:0;{D}font-weight:800;font-size:{z}px;line-height:1.15;letter-spacing:-1px">{s}</h1>'
def H2(s,m='',z=23): return f'<div style="display:flex;justify-content:space-between;align-items:baseline"><h2 style="margin:0;{D}font-weight:700;font-size:{z}px;letter-spacing:-.4px">{s}</h2><span style="font-size:15px;color:{SB}">{m}</span></div>'
def sec(h,b,g=16): return f'<section style="display:flex;flex-direction:column;gap:{g}px;min-width:0">{h}{b}</section>'
def flex(b,g=16,x=''): return f'<div style="display:flex;gap:{g}px;{x}">{b}</div>'
def two(ti,sub,a=17,b=14): return f'<div style="font-size:{a}px;font-weight:600;{EL}">{ti}</div><div style="font-size:{b}px;color:{SB};margin-top:4px;{EL}">{sub}</div>'
def Fresh(k,ti,when,s): return f'<div style="width:{s}px;flex:none">{cover(k,s,round(s*.1))}<div style="margin-top:13px">{two(ti,NAMES[k][0]+" · "+when)}</div></div>'
def Jump(k,ti,p,l,c=68): return f'<div style="flex:1;min-width:0;box-sizing:border-box;display:flex;gap:14px;align-items:center;background:{S1};border-radius:22px;padding:11px 16px 11px 11px">{cover(k,c,15)}<div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:600;{EL}">{ti}</div>{bar(p,"margin:9px 0 7px")}<div style="font-size:13px;color:{SB}">{l}</div></div></div>'
FR=(('deep','What the Trench Heard','2h ago'),('mach','A Clock With No Hands','5h ago'),('deep','Pressure Makes a Sound','1d ago'))
JP=(('table','Too Many Cooks',62,'18 min left'),('route','The Last Ferry North',30,'41 min left'),('half','A Very Slow Explosion',84,'7 min left'))
TR=('half','grass','route','draft','table','night','deep','mach')
def grid(n,s,g,b): return f'<div style="display:grid;grid-template-columns:repeat({n},{s}px);gap:{g}px">{b}</div>'
def Log(k,ti,l,p=None,c=76): return f'<div style="display:flex;gap:18px;align-items:center">{cover(k,c,round(c*.24))}<div style="flex:1;min-width:0">{two(ti,NAMES[k][0]+" · "+l)}{bar(p,"margin-top:10px") if p else ""}</div></div>'
def Dl(k,ti,mb,c): return f'<div style="display:flex;gap:18px;align-items:center">{cover(k,c,round(c*.24))}<div style="flex:1;min-width:0">{two(ti,NAMES[k][0]+" · "+mb)}</div>{btn("Play "+ti,ic("play",18),48)}</div>'
DLS=(('deep','What the Trench Heard','142 MB'),('mach','A Clock With No Hands','118 MB'),('night','The Empty Tower','96 MB'),('table','Salt, Then Argue','74 MB'),('grass','Listening to Fences','56 MB'))
def Pill(l,i,bg,c,x=''): return f'<button style="height:52px;border:0;border-radius:26px;padding:0 34px;background:{bg};color:{c};font:700 16px Inter,sans-serif;display:flex;align-items:center;justify-content:center;gap:9px;white-space:nowrap;{x}">{i}{l}</button>'
EP=(('Dec','22','The Numbers Station','33 min left'),('Dec','15','The Empty Tower','A relay mast keeps talking after dark'),('Dec','8','Dead Air','Eleven seconds nobody can explain'),('Dec','1','Carrier Wave','A hum that only shows up on tape'),('Nov','24','Shortwave Weather','Forecasts for a place that isn’t on the map'),('Nov','17','Last Call Sign','The operator who never logged off'),('Nov','10','Static, Then Snow','One winter at the top of the mast'),('Nov','3','The Quiet Band','Why some frequencies stay empty'))
def sched(n): return ''.join(slot(a,b,c,d,bar(42,'margin-top:9px') if i==0 else '',i==0) for i,(a,b,c,d) in enumerate(EP[:n]))
def big(z): return f'<div style="display:flex;align-items:baseline;gap:12px"><span style="{D}font-weight:800;font-size:{z}px;line-height:1;letter-spacing:-3px">486</span><span style="font-size:{z*.31:.0f}px;font-weight:600">MB</span><span style="margin-left:auto;font-size:16px;color:{SB}">5 episodes</span></div>'
SEG='<div aria-hidden="true" style="display:flex;gap:4px;height:18px;border-radius:9px;overflow:hidden">'+''.join(f'<span style="flex:{n};background:{c};border-radius:3px"></span>' for n,c in((142,'#2FA7A6'),(118,'#FFC933'),(96,'#5A4BC4'),(74,'#FF7657'),(56,'#8FD14F')))+'</div>'
RING=f'<button aria-label="Cancel download" style="width:48px;height:48px;border:0;padding:0;background:none;flex:none"><svg aria-hidden="true" width="48" height="48" viewBox="0 0 44 44"><circle cx="22" cy="22" r="19" fill="none" stroke="#333A52" stroke-width="4"/><circle cx="22" cy="22" r="19" fill="none" stroke="{OR}" stroke-width="4" stroke-linecap="round" stroke-dasharray="{C*.64:.1f} {C:.1f}" transform="rotate(-90 22 22)"/><rect x="17" y="17" width="10" height="10" rx="2" fill="{TX}"/></svg></button>'
def Ding(c): return f'<div style="display:flex;gap:18px;align-items:center;background:{S1};border-radius:26px;padding:14px 18px 14px 14px">{cover("route",c,round(c*.24))}<div style="flex:1;min-width:0">{two("The Last Ferry North","64% of 88 MB")}</div>{RING}</div>'
# a year of listening that agrees with its captions: 131 active days, longest streak 19, current 6
N=52*7-3
def year():
    rnd=random.Random(5)
    while 1:
        a=[False]*N
        a[-6:]=[True]*6; s=rnd.randrange(215,250); a[s:s+19]=[True]*19
        no={N-7,s-1,s+19}
        free=[i for i in range(N-7) if not a[i] and i not in no]
        for i in rnd.sample(free,131-25): a[i]=True
        runs=[len(r) for r in ''.join('x' if v else ' ' for v in a).split()]
        if sum(a)==131 and sorted(runs)[-1]==19 and sorted(runs)[-2]<12 and runs[-1]==6: break
    return [rnd.choices((1,2,3,4),(3,3,2.5,1.3))[0] if v else 0 for v in a]
YR=year()
def heat(c0,c1,p):
    g=p*.81
    r=''.join(f'<rect x="{(i//7-c0)*p:.1f}" y="{i%7*p:.1f}" width="{g:.1f}" height="{g:.1f}" rx="{p*.23:.1f}" fill="{H[YR[i]]}"/>' for i in range(c0*7,min(N,c1*7)))
    w=(c1-c0)*p-(p-g); h=7*p-(p-g)
    return f'<svg role="img" aria-label="Listening activity by day" width="{w:.1f}" height="{h:.1f}" style="display:block">{r}</svg>'
def months(l): return f'<div style="display:grid;grid-template-columns:repeat({len(l)},1fr);font-size:13px;color:{SB};margin-top:9px">'+''.join(f'<span>{m}</span>' for m in l)+'</div>'
MO='Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split()
def Rows(h): 
    r=row('bell','New Episode Alerts',tog('New Episode Alerts',True),True)+row('wifi','Download on Wi-Fi Only',tog('Download on Wi-Fi Only',True))+row('down','Downloads',val('486 MB'))+row('box','Clear Cache',val('64 MB'))
    return f'<section style="background:{S1};border-radius:30px;padding:5px 28px">{r.replace("min-height:54px",f"min-height:{h}px")}</section>'
def speeds(bg='#1B2154'): return f'<div role="group" aria-label="Playback speed" style="display:flex;background:{bg};border-radius:26px;padding:4px">{sp}</div>'
def dial(w,h,n,f,c='#5B6480'): return ticks(w,h,n,f).replace('#5B6480',c)
def controls(m): return f'<div style="display:flex;justify-content:space-between;align-items:center">{btn("Previous episode",ic("prev",round(30*m)),52,"background:none;")}{btn("Rewind 15 seconds",ic("b15",round(38*m)),56,"background:none;")}{btn("Pause",ic("pause",round(36*m),INK),round(86*m),f"background:{OR};")}{btn("Forward 15 seconds",ic("f15",round(38*m)),56,"background:none;")}{btn("Next episode",ic("next",round(30*m)),52,"background:none;")}</div>'
def times(z=15): return f'<div style="display:flex;justify-content:space-between;margin-top:10px;font-size:{z}px;font-weight:600;font-variant-numeric:tabular-nums"><span>24:06</span><span style="color:{DOT}">57:15</span><span>-33:09</span></div>'
UP=f'<div style="display:flex;align-items:center;gap:14px">{cover("night",56,14)}<div style="flex:1;min-width:0"><div style="font-size:14px;color:{DOT}">Up next</div><div style="font-size:17px;font-weight:600;margin-top:2px">The Empty Tower</div></div>{ic("right",24,DOT)}</div>'
def hero(px,full):  # Night Signal rings, bleeding to the edge
    return f'<svg role="img" aria-label="Night Signal cover" width="{px}" height="{px}" viewBox="0 0 100 100" style="display:block;position:absolute;right:0;bottom:0">{art("night").split("<text")[0]}</svg>'
def rings(cx,cy,m,w,h):
    a=''.join(f'<circle cx="{cx}" cy="{cy}" r="{r*m}" fill="none" stroke="{c}" stroke-width="{26*m}"/>' for r,c in((118,'#FFA733'),(170,'#FF7F1F'),(222,'#F2542D'),(274,'#8E2B45'),(326,'#3A1C55'),(378,'#1E1650')))
    return f'<svg aria-hidden="true" width="{w}" height="{h}" style="position:absolute;top:0;left:0">{a}<g transform="translate({cx} {cy}) scale({.8*m}) translate(-195 -272)"><rect x="156" y="170" width="78" height="136" rx="39" fill="#FFC24A"/><path d="M130 254v14a65 65 0 0 0 130 0v-14M195 335v36M160 374h70" fill="none" stroke="#fff" stroke-width="13" stroke-linecap="round"/></g></svg>'
PAGE=f'<div aria-hidden="true" style="display:flex;gap:8px"><span style="width:30px;height:9px;border-radius:5px;background:{OR}"></span>'+'<span style="width:9px;height:9px;border-radius:5px;background:#6671BD"></span>'*4+'</div>'
SKIP='<button style="height:46px;border:0;border-radius:23px;padding:0 22px;background:#0A1140;color:#fff;font:600 16px Inter,sans-serif">Skip</button>'
PIT='Podcasts that work like your favorite radio. Find a show, tune in, and listen.'
def Key(n,k,b,on,s): return f'<div style="width:{s}px"><div style="position:relative">{cover(k,s,34,f"box-shadow:0 0 0 4px {BG},0 0 0 8px {OR};" if on else "")}<div style="position:absolute;left:16px;bottom:16px">{b}</div></div><div style="display:flex;gap:14px;align-items:center;margin-top:16px"><span style="{D}font-weight:800;font-size:42px;line-height:46px;color:{OR if on else TX}">{n}</span><div style="min-width:0">{two(*NAMES[k])}</div></div></div>'
PRE=((1,'night',badge(),True),(2,'deep',new('2 new'),False),(3,'mach',new('1 new'),False),(4,'draft','',False),(5,'table','',False),(6,'half','',False))
def Dial(w,h,n,z): return f'<div style="background:{S1};border-radius:30px;padding:22px 24px 16px"><div style="display:flex;justify-content:center">{ticks(w,h,n,1/12)}</div><div style="display:grid;grid-template-columns:repeat(6,minmax(0,1fr));margin-top:10px;text-align:center;{D}font-weight:700;font-size:{z}px;color:{SB}"><span style="color:{OR}">1</span><span>2</span><span>3</span><span>4</span><span>5</span><span>6</span></div></div>'
# ------------------------------------------------------------------ iPad 13-inch portrait
IW,IH=1032,1376; P={}
def bardock(a): return f'<div style="position:absolute;left:0;right:0;bottom:0;padding:70px 32px 28px;display:flex;gap:14px;background:linear-gradient(to bottom,rgba(8,10,20,0),{BG} 62%)"><div style="flex:1;min-width:0">{MINI}</div><div style="width:540px">{tabs(a)}</div></div>'
def pad(ti,b,a,g=30,r=''): return f'<div style="padding:52px 48px 0;display:flex;flex-direction:column;gap:{g}px"><div style="display:flex;justify-content:space-between;align-items:center;height:50px">{H1(ti)}{r}</div>{b}</div>{bardock(a)}'
P['01-home']=(pad('On Air',sec(H2('Fresh on Air','3 new'),flex(''.join(Fresh(*f,392) for f in FR),22))+sec(H2('Recently Played'),flex(''.join(Jump(*j) for j in JP)))+sec(H2('Trending'),grid(4,219,20,''.join(cover(k,219,28) for k in TR))),0,30,btn('Search',ic('search',24),50)),BG)
P['02-player']=(f'''<div style="height:{IH}px;box-sizing:border-box;padding:44px 48px 52px;display:flex;flex-direction:column;align-items:center">
<div style="align-self:stretch;display:flex;justify-content:space-between;align-items:center">{btn('Minimize player',ic('chev',26),50,'background:#262E70;')}{badge()}{btn('Close player',ic('x',24),50,'background:#262E70;')}</div>
<div style="flex:1;width:640px;display:flex;flex-direction:column;justify-content:space-between;padding-top:36px">{cover('night',560,60,'align-self:center;box-shadow:0 40px 90px rgba(4,6,30,.55);')}
<div>{H1('The Numbers Station',42)}<div style="font-size:20px;color:{DOT};margin-top:8px">Night Signal · Mara Quill</div></div><div>{dial(640,84,81,.42,'#7E88C9')}{times(17)}</div>{controls(1.25)}{speeds()}{UP}</div></div>''','#11163F')
P['03-favorites']=(pad('Favorites',Dial(880,112,81,28)+grid(3,296,24,''.join(Key(n,k,b,on,296) for n,k,b,on in PRE)).replace('gap:24px','column-gap:24px;row-gap:52px',1),1,44),BG)
P['04-podcast']=(f'''<div style="height:430px;overflow:hidden;position:relative">{hero(IW,1)}<div style="position:absolute;top:44px;left:48px;right:48px;display:flex;align-items:center;justify-content:space-between">{btn('Back',ic('back',26),50,f'background:{BG};')}{badge()}</div></div>
<div style="padding:34px 48px 0"><div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:36px"><div>{H1('Night Signal',46)}<div style="font-size:18px;color:{SB};margin-top:8px">Mara Quill · 142 episodes</div></div>{flex(Pill('Tune In',ic('play',18),OR,INK)+Pill('Preset 1',ic('starf',18,OR),S2,TX),12)}</div><div style="margin-bottom:16px">{H2('Schedule')}</div>{sched(8).replace('padding:13px 0','padding:16px 0')}</div>{bardock(0)}''',BG)
P['05-recently-played']=(pad('Recently Played',f'''<div style="background:#FF7657;color:#3D0818;border-radius:36px;padding:24px 32px;display:flex;gap:36px;align-items:center">{cover('table',196,32)}<div><div style="font-size:16px;font-weight:600">18 min left</div><div style="{D}font-weight:800;font-size:36px;margin:6px 0 20px;letter-spacing:-.8px">Too Many Cooks</div>{Pill('Resume',ic('play',17),'#3D0818','#fff')}</div></div>'''
+sec(H2('Today'),Log('night','The Numbers Station','33 min left',42)+Log('route','The Last Ferry North','41 min left',30),18)+sec(H2('Yesterday'),Log('draft','Kill the First Chapter','Finished')+Log('half','A Very Slow Explosion','7 min left',84)+Log('grass','Listening to Fences','Finished'),18)+sec(H2('Tuesday'),Log('deep','The Cable Layers','Finished')+Log('mach','Ninety Tiny Screws','12 min left',72),18),2,30),BG)
P['06-downloads']=(pad('Downloads',f'<div style="display:flex;flex-direction:column;gap:24px">{big(96)}{SEG}</div>'+sec(H2('Downloading'),Ding(92),18)+sec(H2('On Your iPad'),''.join(Dl(*d,92) for d in DLS),20),3,40),BG)
def Stats(): return st('131','Active days')+st('19 days','Longest streak')+st('6 days','Current')
P['07-settings']=(pad('Settings',f'''<section style="background:{S1};border-radius:36px;padding:32px"><div style="display:flex;justify-content:space-between;align-items:flex-end;margin-bottom:30px"><div><div style="{D}font-weight:800;font-size:76px;line-height:1;letter-spacing:-2.500px">4,812</div><div style="font-size:18px;color:{SB};margin-top:8px">minutes in the last year</div></div><div style="display:flex;gap:44px;padding-bottom:2px">{Stats()}</div></div>{heat(0,26,33.7)}{months(MO[:6])}<div style="height:26px"></div>{heat(26,52,33.7)}{months(MO[6:])}</section>'''+Rows(68),4,30),BG)
P['08-welcome']=(f'''{rings(516,500,2.05,IW,IH)}<div style="position:absolute;top:44px;right:48px">{SKIP}</div><div style="position:absolute;left:0;right:0;bottom:0;height:410px;box-sizing:border-box;padding:56px 72px 60px;background:#161E5C;border-radius:60px 60px 0 0;display:flex;flex-direction:column">{H1('Welcome to On Air',62)}<p style="margin:18px 0 0;font-size:23px;line-height:34px;color:{DOT};max-width:640px">{PIT}</p><div style="margin-top:auto;display:flex;align-items:center;justify-content:space-between">{PAGE}{Pill('Continue','',OR,INK,'height:64px;border-radius:32px;padding:0 52px;font-size:19px;')}</div></div>''','#0A1140')
# ------------------------------------------------------------------ Mac window
MW,MH=1440,900; M={}
LIGHTS='<div aria-hidden="true" style="position:absolute;top:20px;left:20px;display:flex;gap:8px;z-index:3">'+''.join(f'<span style="width:12px;height:12px;border-radius:50%;background:{c}"></span>' for c in('#FF5F57','#FEBC2E','#28C840'))+'</div>'
def side(a,pre=False):
    it=''.join(f'<div style="display:flex;align-items:center;gap:12px;height:38px;padding:0 12px;border-radius:12px;font-size:14px;font-weight:600;background:{S2 if i==a else "none"};color:{OR if i==a else SB}">{ic(n,20)}{l}</div>' for i,(n,l) in enumerate((('home','Home'),('heart','Favorites'),('clock','Recently Played'),('down','Downloads'),('gear','Settings'))))
    pr=''.join(f'<div style="display:flex;align-items:center;gap:11px;height:46px;padding:0 12px;border-radius:12px;background:{S2 if pre and n==1 else "none"}"><span style="{D}font-weight:800;font-size:17px;width:14px;color:{OR if on else SB}">{n}</span>{cover(k,32,8)}<span style="flex:1;font-size:14px;font-weight:500;{EL}">{NAMES[k][0]}</span>{meter(h=(6,13,9,14)) if on else ""}</div>' for n,k,b,on in PRE)
    return f'<aside style="position:absolute;left:0;top:0;bottom:84px;width:240px;box-sizing:border-box;padding:56px 14px 0;background:#0D101C;border-right:1px solid {LN}"><div style="display:flex;align-items:center;gap:9px;height:36px;padding:0 12px;border-radius:12px;background:{S2};color:{SB};font-size:14px;margin-bottom:16px">{ic("search",17)}Search</div><div style="display:flex;flex-direction:column;gap:3px">{it}</div><div style="{D}font-weight:700;font-size:14px;margin:26px 12px 8px">Presets</div>{pr}</aside>'
BARP=f'''<div style="position:absolute;left:0;right:0;bottom:0;height:84px;box-sizing:border-box;padding:0 24px 0 14px;background:{S1};border-top:1px solid {LN};display:grid;grid-template-columns:280px 1fr 250px;align-items:center;gap:28px"><div style="display:flex;align-items:center;gap:13px;min-width:0">{cover('night',56,14)}<div style="min-width:0">{two('The Numbers Station','Night Signal',15,13)}</div></div>
<div style="display:flex;align-items:center;gap:18px;font-size:13px;font-weight:600;font-variant-numeric:tabular-nums"><span>24:06</span>{ticks(650,40,91,.42)}<span style="color:{SB}">-33:09</span></div>
<div style="display:flex;align-items:center;justify-content:flex-end;gap:8px">{btn('Rewind 15 seconds',ic('b15',28),40,'background:none;')}{btn('Pause',ic('pause',22,INK),48,f'background:{OR};')}{btn('Forward 15 seconds',ic('f15',28),40,'background:none;')}<span style="font-size:14px;font-weight:700;background:{S2};border-radius:16px;padding:8px 12px;margin-left:8px">1.25×</span></div></div>'''
def mac(b,a,pre=False,p='30px 40px 0'): return f'{side(a,pre)}<main style="position:absolute;left:240px;right:0;top:0;bottom:84px;overflow:hidden;box-sizing:border-box;padding:{p}">{b}</main>{BARP}{LIGHTS}'
def col(b,g=26): return f'<div style="display:flex;flex-direction:column;gap:{g}px">{b}</div>'
def JumpM(*j): return Jump(*j,74).replace('font-size:15px','font-size:14px').replace('gap:14px','gap:12px').replace('16px 11px 11px','12px 11px 11px')
M['01-home']=(mac(col(H1('On Air',36)+f'<div style="display:grid;grid-template-columns:818px 1fr;gap:30px">{sec(H2("Fresh on Air","3 new",20),flex("".join(Fresh(*f,259) for f in FR),20))}{sec(H2("Recently Played","",20),col("".join(JumpM(*j) for j in JP),12))}</div>'+sec(H2('Trending','',20),grid(4,264.75,20,''.join(cover(k,264.75,28) for k in TR[:4])))),0),BG)
M['02-player']=(f'''{LIGHTS}<div style="position:absolute;top:52px;left:64px;right:64px;display:flex;justify-content:space-between;align-items:center">{btn('Minimize player',ic('chev',24),44,'background:#262E70;')}{badge()}{btn('Close player',ic('x',22),44,'background:#262E70;')}</div>
<div style="position:absolute;inset:120px 110px 70px;display:grid;grid-template-columns:560px 1fr;gap:90px;align-items:center">{cover('night',560,60,'box-shadow:0 40px 90px rgba(4,6,30,.55);')}<div style="display:flex;flex-direction:column;gap:38px"><div>{H1('The Numbers Station',44).replace('margin:0;','margin:0;white-space:nowrap;')}<div style="font-size:19px;color:{DOT};margin-top:8px">Night Signal · Mara Quill</div></div><div>{dial(570,72,71,.42,'#7E88C9')}{times()}</div>{controls(1)}{speeds()}{UP}</div></div>''','#11163F')
def KeyM(n,k,b,on): return f'<div style="display:flex;gap:18px;align-items:center;min-width:0"><div style="position:relative;flex:none">{cover(k,222,30,f"box-shadow:0 0 0 3px {BG},0 0 0 7px {OR};" if on else "")}<div style="position:absolute;left:14px;bottom:14px">{b}</div></div><div style="min-width:0"><div style="{D}font-weight:800;font-size:64px;line-height:1;color:{OR if on else TX};margin-bottom:12px">{n}</div>{two(NAMES[k][0],NAMES[k][1],15,14)}</div></div>'
M['03-favorites']=(mac(col(H1('Favorites',36)+Dial(1060,60,101,20)+f'<div style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));column-gap:20px;row-gap:34px;padding:4px">{"".join(KeyM(*p) for p in PRE)}</div>',28),1),BG)
M['04-podcast']=(mac(f'<div style="position:absolute;left:0;top:0;bottom:0;width:440px;background:{S1}"><div style="position:relative;height:440px;overflow:hidden">{hero(520,1)}<div style="position:absolute;top:24px;left:24px;right:24px;display:flex;align-items:center;justify-content:space-between">{btn("Back",ic("back",24),44,f"background:{BG};")}{badge()}</div></div><div style="padding:34px 36px">{H1("Night Signal",42)}<div style="font-size:16px;color:{SB};margin:8px 0 28px">Mara Quill · 142 episodes</div>{flex(Pill("Tune In",ic("play",18),OR,INK,"flex:1;padding:0;")+Pill("Preset 1",ic("starf",18,OR),S2,TX,"flex:1;padding:0;"),12)}</div></div><div style="position:absolute;left:440px;right:0;top:0;padding:36px 44px 0"><div style="margin-bottom:18px">{H2("Schedule")}</div>{sched(8).replace("padding:13px 0","padding:16px 0")}</div>',-1,True),BG)
M['05-recently-played']=(mac(col(H1('Recently Played',36)+f'''<div style="display:grid;grid-template-columns:380px 1fr;gap:48px;align-items:start"><div style="background:#FF7657;color:#3D0818;border-radius:36px;padding:32px;height:640px;box-sizing:border-box;display:flex;flex-direction:column">{cover('table',316,50)}<div style="margin-top:auto"><div style="font-size:16px;font-weight:600">18 min left</div><div style="{D}font-weight:800;font-size:33px;margin:6px 0 22px;letter-spacing:-.8px;white-space:nowrap">Too Many Cooks</div>{Pill('Resume',ic('play',17),'#3D0818','#fff')}</div></div>
<div style="display:flex;flex-direction:column;gap:26px">{sec(H2('Today','',20),Log('night','The Numbers Station','33 min left',42,72)+Log('route','The Last Ferry North','41 min left',30,72))}{sec(H2('Yesterday','',20),Log('draft','Kill the First Chapter','Finished',None,72)+Log('half','A Very Slow Explosion','7 min left',84,72)+Log('grass','Listening to Fences','Finished',None,72))}{sec(H2('Tuesday','',20),Log('deep','The Cable Layers','Finished',None,72))}</div></div>'''),2),BG)
M['06-downloads']=(mac(col(H1('Downloads',36)+f'<div style="display:grid;grid-template-columns:440px 1fr;gap:56px;align-items:start"><div style="display:flex;flex-direction:column;gap:28px;padding-top:6px">{big(104)}{SEG}<div style="height:6px"></div>{sec(H2("Downloading","",20),Ding(80))}</div>{sec(H2("On Your Mac","",20),"".join(Dl(*d,92) for d in DLS),20)}</div>',30),3),BG)
M['07-settings']=(mac(col(H1('Settings',36)+f'''<section style="background:{S1};border-radius:32px;padding:30px 28px"><div style="display:flex;justify-content:space-between;align-items:flex-end;margin-bottom:28px"><div><div style="{D}font-weight:800;font-size:72px;line-height:1;letter-spacing:-2.500px">4,812</div><div style="font-size:16px;color:{SB};margin-top:8px">minutes in the last year</div></div><div style="display:flex;gap:48px">{Stats()}</div></div>{heat(0,52,20.45)}{months(MO)}</section>'''+Rows(62)),4),BG)
M['08-welcome']=(f'''{rings(410,450,1.6,900,MH)}{LIGHTS}<div style="position:absolute;right:0;top:0;bottom:0;width:640px;box-sizing:border-box;padding:40px 72px 72px;background:#161E5C;border-radius:56px 0 0 56px;display:flex;flex-direction:column"><div style="align-self:flex-end">{SKIP}</div><div style="margin:auto 0">{H1('Welcome<br>to On Air',68).replace('line-height:1.15','line-height:1.05')}<p style="margin:24px 0 0;font-size:21px;line-height:32px;color:{DOT};max-width:430px">{PIT}</p></div><div style="display:flex;align-items:center;justify-content:space-between">{PAGE}{Pill('Continue','',OR,INK,'height:60px;border-radius:30px;padding:0 46px;font-size:18px;')}</div></div>''','#0A1140')
# ------------------------------------------------------------------ render
PH={f'{i+1:02d}-{n}':B[k][1:] for i,(n,k) in enumerate((('home','Main'),('player','Player'),('favorites','Favorites'),('podcast','Station'),('recently-played','RecentlyPlayed'),('downloads','Downloads'),('settings','Settings'),('welcome','Welcome')))}
SETS={'iphone':('Redesign-1170x2532',PH,390,844,3),'ipad':('Redesign-iPad-2064x2752',P,IW,IH,2),'mac':('Redesign-macOS-2880x1800',M,MW,MH,2)}
ap=argparse.ArgumentParser()
ap.add_argument('sets',nargs='*',help='iphone, ipad, mac (default: all)')
ap.add_argument('--out',default=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
args=ap.parse_args()
bad=set(args.sets)-set(SETS)
if bad: ap.error('unknown set: '+', '.join(sorted(bad)))
def shot(j):
    page,prof,out,w,h,z=j
    tmp=page+'.png'
    for _ in range(2):  # Chrome can exit non-zero after writing a good image, so judge by the file
        try: subprocess.run([CH,'--headless=new','--no-first-run','--disable-background-networking','--disable-component-update',f'--user-data-dir={prof}','--hide-scrollbars',f'--force-device-scale-factor={z}',f'--window-size={w},{h}','--virtual-time-budget=6000',f'--screenshot={tmp}','file://'+page],capture_output=True,timeout=40)
        except subprocess.TimeoutExpired: pass
        if os.path.exists(tmp):
            with Image.open(tmp) as im:
                im.load()
                if im.size!=(w*z,h*z): raise RuntimeError(f'{out}: got {im.size}')
            with open(tmp,'rb') as a,open(out,'wb') as b: b.write(a.read())
            return
    raise RuntimeError('no image: '+out)
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as T:
    jobs=[]
    for s in args.sets or SETS:
        d,screens,w,h,z=SETS[s]
        os.makedirs(f'{args.out}/{d}',exist_ok=True)
        for k,(b,bg) in screens.items():
            page=f'{T}/{s}-{k}.html'
            with open(page,'w') as f: f.write(f'<!doctype html><meta charset="utf-8">{FONT}<style>body{{margin:0}}</style><div style="position:relative;width:{w}px;height:{h}px;overflow:hidden;background:{bg};color:{TX};font-family:Inter,sans-serif">{b}</div>')
            jobs.append((page,f'{T}/profile-{s}-{k}',f'{args.out}/{d}/{k}.png',w,h,z))
    with ThreadPoolExecutor(5) as p: list(p.map(shot,jobs))
print(f'{len(jobs)} screens rendered')
