# Design tokens, icons, covers and controls, plus the eight iPhone screens (B).
import random
BG='#080A14';S1='#131725';S2='#1E2335';TX='#F5F6FA';SB='#A3AABF';OR='#FF7F1F';INK='#1B0B00';LN='#232940'
D="font-family:Archivo,sans-serif;font-stretch:120%;"
def ic(n,s=24,c='currentColor',w=2):
    P={'home':'<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>',
    'search':'<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>',
    'heart':'<path d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 7.500 2.800C19.500 15.400 12 20 12 20z"/>',
    'clock':'<circle cx="12" cy="12" r="8.500"/><path d="M12 7.500V12l3 2"/>',
    'down':'<path d="M12 4v11M7.500 11l4.500 4.500 4.500-4.500M5 20h14"/>',
    'gear':'<path d="M4 7h9M19 7h1M4 17h1M11 17h9"/><circle cx="16" cy="7" r="2.600"/><circle cx="8" cy="17" r="2.600"/>',
    'chev':'<path d="M6 9.500l6 6 6-6"/>','back':'<path d="M14.500 5.500L8 12l6.500 6.500"/>','right':'<path d="M9.500 6l6 6-6 6"/>',
    'x':'<path d="M6 6l12 12M18 6L6 18"/>','check':'<path d="M5 12.500l4.500 4.500L19 7.500"/>',
    'bell':'<path d="M6 16.500V11a6 6 0 0 1 12 0v5.500l1.500 1.500h-15zM10 20.500h4"/>',
    'wifi':'<path d="M3.500 9.500a12.500 12.500 0 0 1 17 0M7 13.200a7.500 7.500 0 0 1 10 0M10.300 16.700a2.800 2.800 0 0 1 3.400 0"/>',
    'box':'<path d="M4 7h16v13H4zM4 7l2-3h12l2 3M9.500 11.500h5"/>',
    'star':'<path d="M12 4l2.500 5.200 5.700.8-4.100 4 1 5.700-5.100-2.700-5.100 2.700 1-5.700-4.100-4 5.700-.8z"/>'}
    F={'play':'<path d="M7 4.500v15a1 1 0 0 0 1.500.9l12-7.500a1 1 0 0 0 0-1.800l-12-7.500A1 1 0 0 0 7 4.500z"/>',
    'pause':'<rect x="5.500" y="4" width="4.500" height="16" rx="1.300"/><rect x="14" y="4" width="4.500" height="16" rx="1.300"/>',
    'next':'<path d="M4 5.500v13a.8.8 0 0 0 1.300.7l9.700-6.500v6h3v-13.400h-3v6L5.300 4.800A.8.8 0 0 0 4 5.500z"/>',
    'prev':'<path d="M20 5.500v13a.8.8 0 0 1-1.300.7L9 12.700v6H6V5.300h3v6l9.700-6.500a.8.8 0 0 1 1.300.7z"/>',
    'starf':P['star'],'heartf':P['heart'],'checkf':'<circle cx="12" cy="12" r="10"/>'}
    if n in('b15','f15'):
        fl='' if n=='f15' else ' transform="matrix(-1 0 0 1 24 0)"'
        return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.700" stroke-linecap="round" stroke-linejoin="round"><g{fl}><path d="M19.800 9.500A8.500 8.500 0 1 1 12 4.500h2.500M12.300 1.800l2.700 2.700-2.700 2.700"/></g><text x="12" y="16" text-anchor="middle" font-size="7.500" font-weight="700" font-family="Inter,sans-serif" fill="{c}" stroke="none">15</text></svg>'
    if n in F: return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="{c}">{F[n]}</svg>'
    return f'<svg aria-hidden="true" width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">{P[n]}</svg>'
# --- invented shows with drawn covers -------------------------------------------------
def t(x,y,s,c,*l,a='start'):
    return ''.join(f'<text x="{x}" y="{y+i*s*.92:.1f}" font-family="Archivo,sans-serif" font-weight="800" style="font-stretch:120%" font-size="{s}" letter-spacing="-.4" fill="{c}" text-anchor="{a}">{v}</text>' for i,v in enumerate(l))
def art(k):
    if k=='night': return '<rect width="100" height="100" fill="#1B2466"/>'+''.join(f'<circle cx="100" cy="100" r="{r}" fill="{c}"/>' for r,c in((84,'#2C3A9E'),(66,'#5A4BC4'),(48,'#E0567A'),(31,'#FF8A3C'),(15,'#FFD9A0')))+t(8,18,12.5,'#fff','Night','Signal')
    if k=='deep': return '<rect width="100" height="100" fill="#BFEDE4"/>'+''.join(f'<path d="M0 {y}q12.500 -7 25 0t25 0t25 0t25 0V100H0z" fill="{c}"/>' for y,c in((38,'#6FD0C5'),(52,'#2FA7A6'),(66,'#157A86'),(80,'#0B4F63')))+'<circle cx="83" cy="31" r="7" fill="#FF6B4A"/>'+t(8,18,12.5,'#0B4F63','Long Way','Down')
    if k=='mach': return '<rect width="100" height="100" fill="#FFC933"/>'+''.join(f'<rect x="{8+c*21.500}" y="{36+r*19.500}" width="18" height="16" rx="{8 if (r+c)%3==0 else 2}" fill="{"#E8432D" if (r,c)==(1,2) else "#17171C"}"/>' for r in range(3) for c in range(4))+t(8,18,12.5,'#17171C','Small','Machines')
    if k=='draft': return '<rect width="100" height="100" fill="#EDEFF5"/><rect x="38" y="34" width="62" height="66" fill="#E5342B"/><rect x="22" y="50" width="50" height="50" fill="#1D3FBF"/><rect x="38" y="50" width="34" height="50" fill="#14183A"/>'+t(8,18,12.5,'#14183A','Second','Draft')
    if k=='grass': return '<rect width="100" height="100" fill="#0F3D2E"/>'+''.join(f'<path d="M{6+i*8} 100Q{6+i*8+(-1)**i*3} {70-h/2} {10+i*8+(i%3)*3} {100-h}" stroke="{["#8FD14F","#4FA85A","#D6E86B"][i%3]}" stroke-width="4.500" fill="none" stroke-linecap="round"/>' for i,h in enumerate((44,58,38,62,50,56,42,64,48,60,40,54)))+t(8,18,12.5,'#EAF7D0','Tall','Grass')
    if k=='half': return '<rect width="100" height="100" fill="#C9B6FF"/><circle cx="50" cy="66" r="27" fill="#4B22C9"/><path d="M50 39a27 27 0 0 1 0 54z" fill="#FF7AA8"/><ellipse cx="50" cy="66" rx="44" ry="12" fill="none" stroke="#1C0C52" stroke-width="2.500" transform="rotate(-22 50 66)"/><circle cx="91" cy="50" r="4.500" fill="#1C0C52"/>'+t(8,18,12.5,'#1C0C52','Half','Life')
    if k=='table': return '<rect width="100" height="100" fill="#FF7657"/><path d="M8 62h40a20 20 0 0 1-40 0z" fill="#FFE3C7"/><path d="M52 62h40a20 20 0 0 1-40 0z" fill="#7A1631"/><circle cx="28" cy="48" r="9" fill="#7A1631"/><circle cx="72" cy="48" r="9" fill="#FFE3C7"/><rect y="86" width="100" height="14" fill="#7A1631"/>'+t(8,18,12.5,'#3D0818','Kitchen','Table')
    if k=='route': return '<rect width="100" height="100" fill="#2D6BFF"/><path d="M-4 88H30V60H62V74H84V36H104" stroke="#fff" stroke-width="7" fill="none" stroke-linejoin="round"/><circle cx="62" cy="60" r="7.500" fill="#FFD23F"/>'+t(8,18,12.5,'#fff','Off','Route')
NAMES={'night':('Night Signal','Mara Quill'),'deep':('Long Way Down','Ines Okafor'),'mach':('Small Machines','Teo Lindqvist'),'draft':('Second Draft','Ada Brandt'),'grass':('Tall Grass','Wren Castellan'),'half':('Half Life','Dr. Juno Park'),'table':('Kitchen Table','Sol &amp; Remy'),'route':('Off Route','Kit Navarro')}
def cover(k,s,r=14,x=''):
    return f'<div style="width:{s}px;height:{s}px;border-radius:{r}px;overflow:hidden;flex:none;{x}"><svg role="img" aria-label="{NAMES[k][0]} cover" width="{s}" height="{s}" viewBox="0 0 100 100" style="display:block">{art(k)}</svg></div>'
def badge(l='ON AIR'): return f'<span style="display:inline-flex;align-items:center;gap:6px;background:{OR};color:{INK};border-radius:99px;padding:5px 10px;font-size:11px;font-weight:800;letter-spacing:.5px;white-space:nowrap"><span style="width:6px;height:6px;border-radius:50%;background:{INK}"></span>{l}</span>'
def new(n): return f'<span style="background:{TX};color:{BG};border-radius:99px;padding:4px 9px;font-size:11px;font-weight:800;white-space:nowrap">{n}</span>'
def bar(p,x=''): return f'<div style="height:4px;border-radius:4px;background:#333A52;{x}"><div style="width:{p}%;height:4px;border-radius:4px;background:{OR}"></div></div>'
def btn(l,i,s=44,x=''): return f'<button aria-label="{l}" style="width:{s}px;height:{s}px;border:0;padding:0;border-radius:50%;background:{S2};color:{TX};display:flex;align-items:center;justify-content:center;flex:none;{x}">{i}</button>'
def meter(c=OR,h=(9,18,13,20)): return '<div aria-hidden="true" style="display:flex;align-items:center;gap:3px;height:22px">'+''.join(f'<span style="width:3px;height:{v}px;border-radius:3px;background:{c}"></span>' for v in h)+'</div>'
EL='white-space:nowrap;overflow:hidden;text-overflow:ellipsis;'
def title(s,right=''): return f'<div style="display:flex;justify-content:space-between;align-items:center;height:44px"><h1 style="margin:0;{D}font-weight:800;font-size:32px;letter-spacing:-.8px">{s}</h1>{right}</div>'
def h2(s,more=''): return f'<div style="display:flex;justify-content:space-between;align-items:baseline"><h2 style="margin:0;{D}font-weight:700;font-size:19px;letter-spacing:-.3px">{s}</h2><span style="font-size:14px;color:{SB}">{more}</span></div>'
def tabs(a):
    T=[('home','Home'),('heart','Favorites'),('clock','Recent'),('down','Downloads'),('gear','Settings')]
    o=''.join(f'<button style="border:0;background:{S2 if i==a else "transparent"};color:{OR if i==a else SB};flex:1;height:54px;border-radius:27px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;padding:0;font:600 11px Inter,sans-serif">{ic(n,23)}{l}</button>' for i,(n,l) in enumerate(T))
    return f'<nav style="display:flex;background:{S1};border:1px solid {LN};border-radius:33px;padding:5px;box-shadow:0 12px 30px rgba(0,0,0,.5)">{o}</nav>'
MINI=f'''<div style="display:flex;align-items:center;gap:12px;background:{S1};border:1px solid {LN};border-radius:22px;padding:8px 10px 8px 8px;box-shadow:0 12px 30px rgba(0,0,0,.5)">{cover('night',46,14)}<div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:600;{EL}">The Numbers Station</div><div style="font-size:13px;color:{SB};margin-top:2px;{EL}">Night Signal</div></div>{meter()}{btn('Pause',ic('pause',20,INK),44,f'background:{OR};')}</div>'''
def dock(a,mini=True): return f'<div style="position:absolute;left:0;right:0;bottom:0;padding:44px 14px 22px;display:flex;flex-direction:column;gap:8px;background:linear-gradient(to bottom,rgba(8,10,20,0),{BG} 46%)">{MINI if mini else ""}{tabs(a)}</div>'
def ticks(w,h,n,frac,seed=0):
    # tuner dial: long tick each 5; needle at frac
    o=''
    for i in range(n):
        x=(i+.5)*w/n; L=h*(.62 if i%5==0 else .34); f=(i+.5)/n
        d=min(f,1-f); op=min(1,.25+d*5)
        o+=f'<rect x="{x-1:.1f}" y="{(h-L)/2:.1f}" width="2" height="{L:.1f}" rx="1" fill="{OR if f<frac else "#5B6480"}" opacity="{op:.2f}"/>'
    return f'<svg aria-hidden="true" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="display:block">{o}<rect x="{w*frac-2}" y="0" width="4" height="{h}" rx="2" fill="{TX}"/></svg>'
B={}
W='padding:58px 24px 0;display:flex;flex-direction:column;'
# 1 HOME
def fresh(k,ti,when): return f'<div style="width:236px;flex:none">{cover(k,236,26)}<div style="font-size:16px;font-weight:600;margin-top:12px;{EL}">{ti}</div><div style="font-size:14px;color:{SB};margin-top:3px">{NAMES[k][0]} · {when}</div></div>'
def jump(k,ti,p,l): return f'<div style="width:252px;flex:none;box-sizing:border-box;display:flex;gap:12px;align-items:center;background:{S1};border-radius:20px;padding:10px">{cover(k,58,13)}<div style="flex:1;min-width:0"><div style="font-size:15px;font-weight:600;{EL}">{ti}</div>{bar(p,"margin:9px 0 7px")}<div style="font-size:12px;color:{SB}">{l}</div></div></div>'
def sta(k): return f'<div style="flex:1">{cover(k,163,22)}</div>'
B['Main']=('Home',f'''<div style="{W}gap:20px">{title('On Air',btn('Search',ic('search',22)))}
<section style="display:flex;flex-direction:column;gap:14px">{h2('Fresh on Air','3 new')}<div style="display:flex;gap:14px">{fresh('deep','What the Trench Heard','2h ago')}{fresh('mach','A Clock With No Hands','5h ago')}</div></section>
<section style="display:flex;flex-direction:column;gap:12px">{h2('Recently Played')}<div style="display:flex;gap:12px">{jump('table','Too Many Cooks',62,'18 min left')}{jump('route','The Last Ferry North',30,'41 min left')}</div></section>
<section style="display:flex;flex-direction:column;gap:12px">{h2('Trending')}<div style="display:flex;gap:16px">{sta('half')}{sta('grass')}</div></section></div>{dock(0)}''',BG)
# 2 PLAYER
sp=''.join(f'<button style="flex:1;height:44px;border:0;border-radius:22px;font:700 14px Inter,sans-serif;background:{TX if s=="1.25×" else "transparent"};color:{BG if s=="1.25×" else TX}">{s}</button>' for s in('1×','1.25×','1.5×','2×'))
B['Player']=('Now playing',f'''<div style="{W}height:844px;box-sizing:border-box;padding-bottom:30px;justify-content:space-between">
<div style="display:flex;justify-content:space-between;align-items:center">{btn('Minimize player',ic('chev',24),44,'background:#262E70;')}{badge()}{btn('Close player',ic('x',22),44,'background:#262E70;')}</div>
<div style="display:flex;justify-content:center">{cover('night',282,34,'box-shadow:0 26px 60px rgba(4,6,30,.55);')}</div>
<div><h1 style="margin:0;{D}font-weight:800;font-size:25px;line-height:30px;letter-spacing:-.5px">The Numbers Station</h1><div style="font-size:16px;color:#C3C9EA;margin-top:5px">Night Signal · Mara Quill</div></div>
<div>{ticks(342,56,57,.42).replace('#5B6480','#7E88C9')}<div style="display:flex;justify-content:space-between;margin-top:8px;font-size:14px;font-weight:600;font-variant-numeric:tabular-nums"><span>24:06</span><span style="color:#C3C9EA">57:15</span><span>-33:09</span></div></div>
<div style="display:flex;justify-content:space-between;align-items:center">{btn('Previous episode',ic('prev',28),48,'background:none;')}{btn('Rewind 15 seconds',ic('b15',36),52,'background:none;')}{btn('Pause',ic('pause',34,INK),80,f'background:{OR};')}{btn('Forward 15 seconds',ic('f15',36),52,'background:none;')}{btn('Next episode',ic('next',28),48,'background:none;')}</div>
<div role="group" aria-label="Playback speed" style="display:flex;background:#1B2154;border-radius:26px;padding:4px">{sp}</div>
<div style="display:flex;align-items:center;gap:12px">{cover('night',44,12)}<div style="flex:1;min-width:0"><div style="font-size:13px;color:#C3C9EA">Up next</div><div style="font-size:15px;font-weight:600;margin-top:2px;{EL}">The Empty Tower</div></div>{ic('right',22,'#C3C9EA')}</div></div>''','#11163F')
# 3 STATION
def slot(mo,d,ti,sub,x='',on=False): return f'<div style="display:flex;gap:16px;padding:13px 0;border-top:1px solid {LN}"><div style="width:38px;flex:none;text-align:center"><div style="{D}font-weight:800;font-size:22px;color:{OR if on else TX}">{d}</div><div style="font-size:12px;color:{SB};margin-top:1px">{mo}</div></div><div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:600;{EL}">{ti}</div><div style="font-size:13px;color:{SB};margin-top:4px;{EL}">{sub}</div>{x}</div>{meter() if on else btn("Download "+ti,ic("down",20),40)}</div>'
B['Station']=('Podcast',f'''<div style="height:312px;overflow:hidden;position:relative"><svg role="img" aria-label="Night Signal cover" width="390" height="390" viewBox="0 0 100 100" style="display:block;position:absolute;top:-78px">{art('night').split('<text')[0]}</svg><div style="position:absolute;top:58px;left:20px;right:20px;display:flex;align-items:center;justify-content:space-between">{btn('Back',ic('back',24),44,f'background:{BG};')}{badge()}</div></div>
<div style="padding:20px 24px 0"><h1 style="margin:0;{D}font-weight:800;font-size:32px;letter-spacing:-.8px">Night Signal</h1><div style="font-size:15px;color:{SB};margin-top:6px">Mara Quill · 142 episodes</div>
<div style="display:flex;gap:10px;margin:18px 0 22px"><button style="flex:1;height:50px;border:0;border-radius:25px;background:{OR};color:{INK};font:700 16px Inter,sans-serif;display:flex;align-items:center;justify-content:center;gap:8px">{ic('play',18)}Tune In</button><button style="flex:1;height:50px;border:0;border-radius:25px;background:{S2};color:{TX};font:600 16px Inter,sans-serif;display:flex;align-items:center;justify-content:center;gap:8px">{ic('starf',18,OR)}Preset 1</button></div>
<div style="margin-bottom:12px">{h2('Schedule')}</div>{slot('Dec','22','The Numbers Station','33 min left',bar(42,'margin-top:9px'),True)}{slot('Dec','15','The Empty Tower','A relay mast keeps talking after dark')}{slot('Dec','8','Dead Air','Eleven seconds nobody can explain')}</div>{dock(0)}''',BG)
# 4 PRESETS
def key(n,k,b='',on=False): return f'<div style="width:163px"><div style="position:relative">{cover(k,163,24,f"box-shadow:0 0 0 3px {BG},0 0 0 6px {OR};" if on else "")}<div style="position:absolute;left:10px;bottom:10px">{b}</div></div><div style="display:flex;gap:10px;align-items:center;margin-top:12px"><span style="{D}font-weight:800;font-size:30px;line-height:36px;color:{OR if on else TX}">{n}</span><div style="min-width:0"><div style="font-size:15px;font-weight:600;{EL}">{NAMES[k][0]}</div><div style="font-size:13px;color:{SB};margin-top:1px;{EL}">{NAMES[k][1]}</div></div></div></div>'
B['Favorites']=('Favorites',f'''<div style="{W}gap:18px">{title('Favorites')}
<div style="background:{S1};border-radius:24px;padding:14px 16px 12px"><div style="display:flex;justify-content:center">{ticks(310,40,41,.09)}</div><div style="display:grid;grid-template-columns:repeat(6,minmax(0,1fr));margin-top:8px;text-align:center;{D}font-weight:700;font-size:15px;color:{SB}"><span style="color:{OR}">1</span><span>2</span><span>3</span><span>4</span><span>5</span><span>6</span></div></div>
<div style="display:grid;grid-template-columns:repeat(2,163px);column-gap:16px;row-gap:22px">{key(1,'night',badge(),True)}{key(2,'deep',new('2 new'))}{key(3,'mach',new('1 new'))}{key(4,'draft')}{key(5,'table')}{key(6,'half')}</div></div>{dock(1)}''',BG)
# 5 HISTORY
def log(k,ti,l,p=None):
    s=bar(p,'margin-top:9px') if p else ''
    return f'<div style="display:flex;gap:14px;align-items:center">{cover(k,62,15)}<div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:600;{EL}">{ti}</div><div style="font-size:13px;color:{SB};margin-top:4px;{EL}">{NAMES[k][0]} · {l}</div>{s}</div></div>'
B['RecentlyPlayed']=('Recently Played',f'''<div style="{W}gap:20px">{title('Recently Played')}
<div style="background:#FF7657;color:#3D0818;border-radius:28px;padding:16px;display:flex;gap:16px;align-items:center">{cover('table',112,18)}<div style="flex:1;min-width:0"><div style="font-size:13px;font-weight:600">18 min left</div><div style="{D}font-weight:800;font-size:18px;line-height:22px;margin:4px 0 12px;letter-spacing:-.3px">Too Many Cooks</div><button style="height:44px;border:0;border-radius:22px;padding:0 18px;background:#3D0818;color:#fff;font:700 15px Inter,sans-serif;display:flex;align-items:center;gap:8px">{ic('play',15)}Resume</button></div></div>
<section style="display:flex;flex-direction:column;gap:16px">{h2('Today')}{log('night','The Numbers Station','33 min left',42)}{log('route','The Last Ferry North','41 min left',30)}</section>
<section style="display:flex;flex-direction:column;gap:16px">{h2('Yesterday')}{log('draft','Kill the First Chapter','Finished')}{log('half','A Very Slow Explosion','7 min left',84)}{log('grass','Listening to Fences','Finished')}</section></div>{dock(2)}''',BG)
# 6 DOWNLOADS
def dl(k,ti,l): return f'<div style="display:flex;gap:14px;align-items:center">{cover(k,58,14)}<div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:600;{EL}">{ti}</div><div style="font-size:13px;color:{SB};margin-top:4px;{EL}">{l}</div></div>{btn("Play "+ti,ic("play",17),44)}</div>'
C=2*3.14159*19
B['Downloads']=('Downloads',f'''<div style="{W}gap:24px">{title('Downloads')}
<div><div style="display:flex;align-items:baseline;gap:10px"><span style="{D}font-weight:800;font-size:58px;line-height:58px;letter-spacing:-2px">486</span><span style="font-size:18px;font-weight:600">MB</span><span style="margin-left:auto;font-size:14px;color:{SB}">5 episodes</span></div><div aria-hidden="true" style="display:flex;gap:3px;margin-top:16px;height:14px"><span style="flex:142;background:#2FA7A6;border-radius:7px 3px 3px 7px"></span><span style="flex:118;background:#FFC933;border-radius:3px"></span><span style="flex:96;background:#5A4BC4;border-radius:3px"></span><span style="flex:74;background:#FF7657;border-radius:3px"></span><span style="flex:56;background:#8FD14F;border-radius:3px 7px 7px 3px"></span></div></div>
<section style="display:flex;flex-direction:column;gap:14px">{h2('Downloading')}<div style="display:flex;gap:14px;align-items:center;background:{S1};border-radius:22px;padding:12px">{cover('route',58,14)}<div style="flex:1;min-width:0"><div style="font-size:16px;font-weight:600;{EL}">The Last Ferry North</div><div style="font-size:13px;color:{SB};margin-top:4px">64% of 88 MB</div></div><button aria-label="Cancel download" style="width:44px;height:44px;border:0;padding:0;background:none"><svg aria-hidden="true" width="44" height="44" viewBox="0 0 44 44"><circle cx="22" cy="22" r="19" fill="none" stroke="#333A52" stroke-width="4"/><circle cx="22" cy="22" r="19" fill="none" stroke="{OR}" stroke-width="4" stroke-linecap="round" stroke-dasharray="{C*.64:.1f} {C:.1f}" transform="rotate(-90 22 22)"/><rect x="17" y="17" width="10" height="10" rx="2" fill="{TX}"/></svg></button></div></section>
<section style="display:flex;flex-direction:column;gap:16px">{h2('On Your Device')}{dl('deep','What the Trench Heard','Long Way Down · 142 MB')}{dl('mach','A Clock With No Hands','Small Machines · 118 MB')}{dl('night','The Empty Tower','Night Signal · 96 MB')}{dl('table','Salt, Then Argue','Kitchen Table · 74 MB')}</section></div>{dock(3)}''',BG)
# 7 SETTINGS
random.seed(8);H=['#1E2335','#844110','#B85A16','#E2701A','#FFB469']
hm=''.join(f'<rect x="{c*17.200:.1f}" y="{r*17.200:.1f}" width="14" height="14" rx="4" fill="{H[random.choices(range(5),(3 if c>8 else 5,3,3,2.500,2 if c>8 else .6))[0]]}"/>' for c in range(18) for r in range(7) if not(c==17 and r>3))
def tog(l,on): return f'<button role="switch" aria-checked="{"true" if on else "false"}" aria-label="{l}" style="width:52px;height:32px;border:0;border-radius:16px;padding:3px;background:{OR if on else "#3A415A"};display:flex;justify-content:{"flex-end" if on else "flex-start"}"><span style="width:26px;height:26px;border-radius:50%;background:#fff"></span></button>'
def row(i,l,r,first=False): return f'<div style="display:flex;align-items:center;gap:14px;min-height:54px;border-top:{"0" if first else "1px solid "+LN}">{ic(i,22,SB)}<span style="flex:1;font-size:16px">{l}</span>{r}</div>'
def st(v,l): return f'<div><div style="{D}font-weight:800;font-size:20px">{v}</div><div style="font-size:13px;color:{SB};margin-top:3px">{l}</div></div>'
val=lambda s:f'<span style="font-size:15px;color:{SB}">{s}</span>'
B['Settings']=('Settings',f'''<div style="{W}gap:20px">{title('Settings')}
<section style="background:{S1};border-radius:28px;padding:20px 17px"><div style="{D}font-weight:800;font-size:50px;line-height:50px;letter-spacing:-1.800px">4,812</div><div style="font-size:15px;color:{SB};margin:6px 0 18px">minutes in the last year</div>
<svg role="img" aria-label="Listening activity by day, September to December" width="308" height="118" viewBox="0 0 308 118" style="display:block">{hm}</svg><div style="display:flex;justify-content:space-between;font-size:12px;color:{SB};margin:8px 0 18px"><span>Sep</span><span>Oct</span><span>Nov</span><span>Dec</span></div>
<div style="display:flex;justify-content:space-between">{st('131','Active days')}{st('19 days','Longest streak')}{st('6 days','Current')}</div></section>
<section style="background:{S1};border-radius:28px;padding:4px 17px">{row('bell','New Episode Alerts',tog('New Episode Alerts',True),True)}{row('wifi','Download on Wi-Fi Only',tog('Download on Wi-Fi Only',True))}{row('down','Downloads',val('486 MB'))}{row('box','Clear Cache',val('64 MB'))}</section></div>{dock(4,False)}''',BG)
# 8 WELCOME
arc=''.join(f'<circle cx="195" cy="270" r="{r}" fill="none" stroke="{c}" stroke-width="26"/>' for r,c in((118,'#FFA733'),(170,'#FF7F1F'),(222,'#F2542D'),(274,'#8E2B45'),(326,'#3A1C55')))
B['Welcome']=('Welcome',f'''<svg aria-hidden="true" width="390" height="560" viewBox="0 0 390 560" style="position:absolute;top:0;left:0">{arc}<g transform="translate(195 270) scale(.8) translate(-195 -272)"><rect x="156" y="170" width="78" height="136" rx="39" fill="#FFC24A"/><path d="M130 254v14a65 65 0 0 0 130 0v-14" fill="none" stroke="#fff" stroke-width="13" stroke-linecap="round"/><path d="M195 335v36M160 374h70" stroke="#fff" stroke-width="13" stroke-linecap="round"/></g></svg>
<div style="position:absolute;top:52px;right:20px"><button style="height:44px;border:0;border-radius:22px;padding:0 18px;background:#0A1140;color:#fff;font:600 15px Inter,sans-serif">Skip</button></div>
<div style="position:absolute;left:0;right:0;bottom:0;height:322px;box-sizing:border-box;padding:34px 28px 38px;background:#161E5C;border-radius:40px 40px 0 0;display:flex;flex-direction:column"><h1 style="margin:0;{D}font-weight:800;font-size:38px;line-height:40px;letter-spacing:-1.200px">Welcome<br>to On Air</h1><p style="margin:14px 0 0;font-size:17px;line-height:25px;color:#C3C9EA">Podcasts that work like your favorite radio. Find a show, tune in, and listen.</p><div style="margin-top:auto;display:flex;align-items:center;justify-content:space-between"><div aria-hidden="true" style="display:flex;gap:7px"><span style="width:26px;height:8px;border-radius:4px;background:{OR}"></span>{'<span style="width:8px;height:8px;border-radius:4px;background:#6671BD"></span>'*4}</div><button style="height:56px;border:0;border-radius:28px;padding:0 34px;background:{OR};color:{INK};font:700 17px Inter,sans-serif">Continue</button></div></div>''','#0A1140')
FONT='<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Archivo:wdth,wght@100..125,400..900&amp;family=Inter:wght@400;500;600;700;800&amp;display=swap">'
