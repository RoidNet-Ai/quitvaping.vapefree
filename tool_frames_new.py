"""Store asset composer: 10 phone frames per language, feature graphic, Apple header/search.
Run: python3 tool_frames.py  (reads test/goldens, writes store/frames, store/apple)"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R=os.path.dirname(os.path.abspath(__file__))
G=R+'/test/goldens/'; F=R+'/assets/fonts/almarai/Almarai-'
OUT=R+'/store/frames_new/'; AP=R+'/store/apple_new/'
os.makedirs(OUT,exist_ok=True); os.makedirs(AP,exist_ok=True)
# golden, headline EN/AR, keyword pill EN/AR, sub EN/AR
NAMES=['01_home','02_health','03_stats','04_home_goal','05_journal','06_card','07_learn','08_taper']
LM={'en':'en-US','ar':'ar','tr':'tr-TR','es':'es-ES','de':'de-DE','fr':'fr-FR'}
def RAW(n,l): return R+'/fastlane/metadata/android/'+LM[l]+'/images/phoneScreenshots/'+n+'.png'
# Per language: (headline, keyword pill, sub-line) for each of the 10 frames.
TX={
'en':[('Count Vape-Free Days','QUIT VAPING','Live timer, money saved, your streak'),
('Beat Cravings Fast','STOP VAPING','Breathing, tips and a countdown'),
('Watch Savings Grow','VAPE TRACKER','See cravings, triggers and badges'),
('Feel Your Body Heal','QUIT NICOTINE','Milestones from 20 minutes to 1 year'),
('Save For Your Goal','SAVE MONEY','Set a goal and watch it fill'),
('Spot Your Triggers','CRAVING JOURNAL','Log mood and cravings daily'),
('Support, One Tap Away','QUIT LINES','Quit lines and a personal buddy'),
('Daily Check-In Reminders','STAY ON TRACK','A gentle nudge, on your terms'),
('Your Plan, Your Why','YOUR PLAN','Habit, costs and your reasons'),
('Easy On The Eyes','DARK MODE','Light and dark themes')],
'ar':[('كل يوم بلا تدخين إلكتروني','ترك السجائر الإلكترونية','مؤقت مباشر ومدخراتك وسلسلة أيامك'),
('اقهر الرغبة بسرعة','التوقف عن التدخين الإلكتروني','تنفس ونصائح وعدّ تنازلي'),
('شاهد مدخراتك تنمو','عدّاد التدخين الإلكتروني','تابع رغباتك ومحفّزاتك وشاراتك'),
('اشعر بتعافي جسمك','الإقلاع عن النيكوتين','مراحل من 20 دقيقة إلى سنة'),
('وفّر لهدفك','توفير المال','حدّد هدفًا وتابع تقدّمه'),
('اكتشف محفّزاتك','يوميات الرغبة','سجّل شعورك ورغباتك يوميًا'),
('الدعم بلمسة واحدة','خطوط المساعدة','خطوط إقلاع وصديق دعم شخصي'),
('تذكير يومي لطيف','ابقَ على المسار','تنبيه لطيف بوقتك أنت'),
('خطتك. سببك.','خطتك','عادتك وتكاليفك وأسبابك'),
('مريح للعين','المظهر الداكن','مظهر فاتح وداكن')],
'tr':[('Vapesiz Günleri Say','VAPE BIRAK','Canlı sayaç, birikim ve serin'),
('İsteği Hızla Yen','VAPE BIRAKMA','Nefes, ipuçları ve geri sayım'),
('Birikimini İzle','VAPE TAKİBİ','İstek, tetikleyici ve rozetler'),
('Vücudun İyileşiyor','NİKOTİNİ BIRAK','20 dakikadan 1 yıla aşamalar'),
('Hedefin İçin Biriktir','PARA BİRİKTİR','Hedef koy, dolmasını izle'),
('Tetikleyicilerini Bul','İSTEK GÜNLÜĞÜ','Ruh halini ve isteğini kaydet'),
('Destek Bir Dokunuş Uzakta','BIRAKMA HATLARI','Yardım hatları ve destek kişin'),
('Günlük Nazik Hatırlatma','YOLDA KAL','Sana uygun saatte küçük bir dürtme'),
('Planın, Nedenin','PLANIN','Alışkanlık, maliyet ve nedenlerin'),
('Gözü Yormaz','KOYU TEMA','Açık ve koyu tema')],
'es':[('Cuenta Días Sin Vapear','DEJAR DE VAPEAR','Contador en vivo, ahorro y tu racha'),
('Vence Las Ganas','SOS ANSIAS','Respiración, consejos y cuenta atrás'),
('Mira Crecer Tu Ahorro','SEGUIMIENTO VAPE','Ganas, detonantes e insignias'),
('Siente Cómo Sanas','DEJAR LA NICOTINA','Hitos de 20 minutos a 1 año'),
('Ahorra Para Tu Meta','AHORRAR DINERO','Fija una meta y mírala crecer'),
('Descubre Tus Detonantes','DIARIO DE GANAS','Anota ánimo y ganas cada día'),
('Apoyo A Un Toque','LÍNEAS DE AYUDA','Líneas de ayuda y alguien de confianza'),
('Un Aviso Cada Día','SIGUE EL RUMBO','Un recordatorio amable a tu hora'),
('Tu Plan, Tu Motivo','TU PLAN','Hábito, costes y tus razones'),
('Cómodo Para La Vista','MODO OSCURO','Tema claro y oscuro')],
'de':[('Zähle Dampffreie Tage','DAMPFEN AUFHÖREN','Live-Timer, Ersparnis und Serie'),
('Verlangen Besiegen','CRAVING SOS','Atemübung, Tipps und Countdown'),
('Ersparnis Wächst','VAPE TRACKER','Verlangen, Auslöser und Abzeichen'),
('Spüre Die Erholung','NIKOTINFREI','Etappen von 20 Minuten bis 1 Jahr'),
('Spare Für Dein Ziel','GELD SPAREN','Ziel setzen und wachsen sehen'),
('Erkenne Deine Auslöser','VERLANGEN-TAGEBUCH','Stimmung und Verlangen täglich notieren'),
('Hilfe Mit Einem Tipp','RAUCHSTOPP-HILFE','Beratungstelefone und dein Unterstützer'),
('Tägliche Erinnerung','AM BALL BLEIBEN','Ein sanfter Hinweis zu deiner Zeit'),
('Dein Plan, Dein Grund','DEIN PLAN','Gewohnheit, Kosten und deine Gründe'),
('Schonend Für Die Augen','DUNKELMODUS','Helles und dunkles Design')],
'fr':[('Compte Tes Jours Sans Vape','ARRÊTER LA VAPE','Compteur en direct, économies, série'),
('Vaincs L\'Envie Vite','SOS ENVIE','Respiration, astuces et compte à rebours'),
('Vois Tes Économies Grandir','SUIVI VAPE ET PUFF','Envies, déclencheurs et badges'),
('Ton Corps Se Rétablit','ARRÊTER LA NICOTINE','Étapes de 20 minutes à 1 an'),
('Épargne Pour Ton Objectif','ÉCONOMISER','Fixe un objectif et vois-le grandir'),
('Repère Tes Déclencheurs','JOURNAL D\'ENVIES','Note humeur et envies chaque jour'),
('Un Soutien En Un Geste','LIGNES D\'AIDE','Lignes d\'aide et personne de soutien'),
('Un Rappel Chaque Jour','RESTE SUR LA VOIE','Un petit coup de pouce à ton heure'),
('Ton Plan, Ta Raison','TON PLAN','Habitude, coûts et tes raisons'),
('Doux Pour Les Yeux','MODE SOMBRE','Thème clair et sombre')]}
# Feature graphic and Apple banners: (title, feature sub-line, banner sub-line, banner pill)
BN={
'en':('Quit Vaping','Timer. Savings. Craving SOS.','Vape tracker, savings, craving SOS','DATA STAYS ON YOUR PHONE'),
'ar':('ترك السجائر الإلكترونية','عدّاد، توفير وطوارئ للرغبة','عدّاد أيام وتوفير وطوارئ رغبة','خصوصية على جهازك'),
'tr':('Vape Bırakma','Sayaç. Birikim. Kriz SOS.','Kriz SOS, Tasarruf, Seri','VERİLER TELEFONUNDA KALIR'),
'es':('Dejar de Vapear','Contador. Ahorro. SOS ansias.','SOS ansias, ahorro y rachas','TUS DATOS SE QUEDAN EN TU MÓVIL'),
'de':('Dampfen aufhören','Timer. Sparen. Craving SOS.','Craving SOS, Sparen, Serien','DATEN BLEIBEN AUF DEINEM HANDY'),
'fr':('Arrêter la Vape','Compteur. Économies. SOS envie.','SOS envie, économies, séries','TES DONNÉES RESTENT SUR TON TÉLÉPHONE')}

NEW={'en':[('Share Your Progress','PROGRESS CARD','Days, savings and cravings resisted'),('Short Lessons Inside','QUIT LESSONS','Skills for cravings and slips'),('Cut Down At Your Pace','TAPER PLAN','Weekly steps toward zero')],
'ar':[('شارك تقدّمك','بطاقة التقدّم','أيام وتوفير ورغبات قاومتها'),('دروس قصيرة داخل التطبيق','دروس الإقلاع','مهارات للرغبة والانتكاسة'),('قلّل بوتيرتك','خطة التقليل','خطوات أسبوعية نحو الصفر')],
'tr':[('İlerlemeni Paylaş','İLERLEME KARTI','Gün, birikim ve direnilen istek'),('Kısa Dersler İçinde','BIRAKMA DERSLERİ','İstek ve sürçme için beceriler'),('Kendi Hızında Azalt','AZALTMA PLANI','Sıfıra haftalık adımlar')],
'es':[('Comparte Tu Progreso','TARJETA DE PROGRESO','Días, ahorro y ganas resistidas'),('Lecciones Breves','LECCIONES','Herramientas para ganas y recaídas'),('Reduce A Tu Ritmo','PLAN DE REDUCCIÓN','Pasos semanales hacia cero')],
'de':[('Teile Deinen Fortschritt','FORTSCHRITTSKARTE','Tage, Ersparnis, widerstandenes Verlangen'),('Kurze Lektionen Inklusive','LEKTIONEN','Fähigkeiten gegen Verlangen und Rückfall'),('Reduziere In Deinem Tempo','REDUKTIONSPLAN','Wöchentliche Schritte bis null')],
'fr':[('Partage Tes Progrès','CARTE DE PROGRÈS','Jours, économies, envies résistées'),('De Courtes Leçons','LEÇONS','Astuces contre envies et rechutes'),('Réduis À Ton Rythme','PLAN DE RÉDUCTION','Étapes hebdo vers zéro')]}
for _l in TX:
    t=TX[_l]; TX[_l]=[t[0],t[3],t[2],t[4],t[5]]+NEW[_l]
LANGS=list(TX)
CUR='en'
def font(w,s):
    # Almarai lacks Turkish glyphs, so Turkish art uses Noto Sans Bold.
    if CUR=='tr': return ImageFont.truetype(R+'/assets/fonts/noto/NotoSans-Bold.ttf',s)
    return ImageFont.truetype(F+w+'.ttf',s)
def grad(W,H,dark=False):
    d=Image.new('RGB',(1,H))
    for y in range(H):
        t=y/H; d.putpixel((0,y),(int(0+8*t),int(110-45*t),int(98-30*t)))
    return d.resize((W,H))
def phone(shot,pw,vis_h,r=70):
    ph=int(pw*shot.height/shot.width); s=shot.resize((pw,ph),Image.LANCZOS).crop((0,0,pw,min(vis_h,ph)))
    vis_h=s.height; bz=16; out=Image.new('RGBA',(pw+2*bz,vis_h+bz),(0,0,0,0))
    ImageDraw.Draw(out).rounded_rectangle([0,0,pw+2*bz,vis_h+bz+r*2],radius=r+bz,fill=(14,18,20))
    m=Image.new('L',(pw,vis_h),0); ImageDraw.Draw(m).rounded_rectangle([0,0,pw,vis_h+r*2],radius=r,fill=255)
    out.paste(s,(bz,bz),m); return out
def frame(i,lang,H=1920):
    global CUR; CUR=lang; name=NAMES[i]; ar=lang=='ar'; W=1080; kw=dict(direction='rtl',language='ar') if ar else {}
    head,pill,sub=TX[lang][i]
    bg=grad(W,H); dr=ImageDraw.Draw(bg,'RGBA')
    dr.ellipse([-300,H-720,700,H+280],fill=(255,255,255,16)); dr.ellipse([600,-300,1400,500],fill=(255,255,255,16))
    pf=font('ExtraBold',44); tw=dr.textlength(pill,font=pf,**kw); pw=int(tw+90)
    dr.rounded_rectangle([(W-pw)//2,70,(W+pw)//2,166],radius=48,fill=(255,200,60,255))
    dr.text((W//2,118),pill,font=pf,fill=(40,25,0),anchor='mm',**kw)
    size=112 if not ar else 118
    while True:   # keep the headline to two lines so every phone sits at the same height
        hf=font('ExtraBold',size); lines=[];cur=''
        for w in head.split(' '):
            t=(cur+' '+w).strip()
            if dr.textlength(t,font=hf,**kw)>W-100 and cur: lines.append(cur);cur=w
            else: cur=t
        lines.append(cur)
        if len(lines)<=2 or size<=80: break
        size-=6
    y=210
    for ln in lines: dr.text((W//2,y),ln,font=hf,fill='white',anchor='mt',**kw); y+=136
    dr.text((W//2,y+2),sub,font=font('Bold',48),fill=(255,255,255,240),anchor='mt',**kw); y+=78
    top=y+36; bg=bg.convert('RGBA')
    shot=Image.open(RAW(name,lang)).convert('RGB')
    P=phone(shot,900,H-top)
    sh=Image.new('RGBA',(W,H),(0,0,0,0)); x=(W-P.width)//2
    ImageDraw.Draw(sh).rounded_rectangle([x,top+20,x+P.width,H+200],radius=86,fill=(0,0,0,120))
    bg=Image.alpha_composite(bg,sh.filter(ImageFilter.GaussianBlur(28))); bg.alpha_composite(P,(x,top))
    return bg.convert('RGB')
def feature(lang):
    global CUR; CUR=lang
    W,H=1024,500; ar=lang=='ar'; kw=dict(direction='rtl',language='ar') if ar else {}
    bg=grad(W,H); dr=ImageDraw.Draw(bg,'RGBA'); dr.ellipse([540,-140,1200,460],fill=(255,255,255,18))
    title,sub=BN[lang][0],BN[lang][1]
    tx=W-60 if ar else 60; anc='ra' if ar else 'la'; fs=100
    while dr.textlength(title,font=font('ExtraBold',fs),**kw)>540: fs-=4
    dr.text((tx,110+(100-fs)//2),title,font=font('ExtraBold',fs),fill='white',anchor=anc,**kw)
    fsz=38; sf=font('Bold',fsz)
    while dr.textlength(sub,font=sf,**kw)>520: fsz-=2; sf=font('Bold',fsz)
    tw=dr.textlength(sub,font=sf,**kw); bx=tx-tw-40 if ar else tx
    dr.rounded_rectangle([bx,260,bx+tw+40,330],radius=35,fill=(255,200,60,255))
    dr.text((bx+20,295),sub,font=sf,fill=(40,25,0),anchor='lm',**kw)
    bg=bg.convert('RGBA'); P=phone(Image.open(RAW('01_home',lang)).convert('RGB'),300,450,50)
    bg.alpha_composite(P,(60 if ar else W-P.width-60,50)); return bg.convert('RGB')
def banner(lang,W,H,safe):
    global CUR; CUR=lang
    """Apple header / search: text in the art safe area, phone peeking in, background extends."""
    ar=lang=='ar'; kw=dict(direction='rtl',language='ar') if ar else {}
    sx,sy,sw,sh=safe; bg=grad(W,H); dr=ImageDraw.Draw(bg,'RGBA')
    dr.ellipse([W*0.62,-H*0.5,W*1.15,H*0.9],fill=(255,255,255,18)); dr.ellipse([-W*0.1,H*0.55,W*0.3,H*1.4],fill=(255,255,255,14))
    title,sub,pill=BN[lang][0],BN[lang][2],BN[lang][3]
    tw_max=sw*0.58; fs=int(sh*0.30)
    while dr.textlength(title,font=font('ExtraBold',fs),**kw)>tw_max: fs-=4
    tx=sx+sw if ar else sx; anc='ra' if ar else 'la'
    dr.text((tx,sy+sh*0.08),title,font=font('ExtraBold',fs),fill='white',anchor=anc,**kw)
    sf=font('Bold',int(sh*0.095))
    while dr.textlength(sub,font=sf,**kw)>tw_max: sf=font('Bold',sf.size-2)
    dr.text((tx,sy+sh*0.08+fs*1.45),sub,font=sf,fill=(255,255,255,240),anchor=anc,**kw)
    pf=font('ExtraBold',int(sh*0.075)); pw=dr.textlength(pill,font=pf,**kw)+int(sh*0.1); ph_=int(sh*0.15)
    py=sy+sh*0.80; bx=tx-pw if ar else tx
    dr.rounded_rectangle([bx,py,bx+pw,py+ph_],radius=ph_//2,fill=(255,200,60,255))
    dr.text((bx+pw/2,py+ph_/2),pill,font=pf,fill=(40,25,0),anchor='mm',**kw)
    bg=bg.convert('RGBA'); pw2=int(sh*0.62); vis=int(sh*0.95)
    P=phone(Image.open(RAW('01_home',lang)).convert('RGB'),pw2,vis,int(pw2*0.08))
    px=sx if ar else sx+sw-P.width; bg.alpha_composite(P,(int(px),int(sy+sh*0.05))); return bg.convert('RGB')
if __name__=='__main__':
    for i in range(8):
        for l in LANGS:
            frame(i,l).save(f'{OUT}frame_{i+1}_{l}.png')           # Google Play 1080x1920 (1-8 used)
            frame(i,l,H=int(1080*2868/1320)).resize((1320,2868),Image.LANCZOS).save(f'{AP}iphone_1320x2868_{i+1}_{l}.png')
    for l in LANGS:
        feature(l).save(f'{OUT}feature_{l}.png')
        banner(l,3840,1646,(1097,493,1646,661)).save(f'{AP}header_3840x1646_{l}.png')
        banner(l,1920,1280,(418,382,1084,515)).save(f'{AP}search_1920x1280_{l}.png')
