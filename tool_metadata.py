"""Builds fastlane-style metadata from store/*.md. Run: python3 tool_metadata.py
Layout: fastlane/metadata/android/<loc>/..., fastlane/metadata/ios/<loc>/..."""
import os,re,shutil
R=os.path.dirname(os.path.abspath(__file__)); S=R+'/store/'
M=R+'/fastlane/metadata/'
LOC={'en':('en-US','en-US'),'ar':('ar','ar-SA'),'tr':('tr-TR','tr'),'es':('es-ES','es-ES'),'de':('de-DE','de-DE'),'fr':('fr-FR','fr-FR'),'es419':('es-419','es-MX')}  # (Play, App Store)
def field(t,name):
    m=re.search(r'\*\*'+name+r'\*\*[^:\n]*:\s*(.*)',t); return m.group(1).strip() if m else ''
def block(t,name,stop):
    m=re.search(r'\*\*'+name+r'[^\n]*\n(.*?)(?=\n\*\*'+stop+r'|\Z)',t,re.S); return m.group(1).strip()
def w(p,s):
    os.makedirs(os.path.dirname(p),exist_ok=True); open(p,'w').write(s.strip()+'\n')
for l,(pl,ap) in LOC.items():
    w(f'{M}android/{pl}/title.txt',open(S+f'title_{l}.txt').read())
    w(f'{M}android/{pl}/short_description.txt',open(S+f'short_{l}.txt').read())
    w(f'{M}android/{pl}/full_description.txt',open(S+f'full_{l}.txt').read())
    w(f'{M}android/{pl}/changelogs/1.txt',open(S+f'whats_new_{l}.txt').read())
    d=f'{M}android/{pl}/images/'
    os.makedirs(d+'phoneScreenshots',exist_ok=True)
    for i in range(1,9): shutil.copy(S+f'frames/frame_{i}_{l.replace("es419","es")}.png',d+f'phoneScreenshots/{i}.png')
    shutil.copy(S+f'frames/feature_{l.replace("es419","es")}.png',d+'featureGraphic.png')
    t=open(S+f'ios_listing_{l}.md').read()
    w(f'{M}ios/{ap}/name.txt',field(t,'Name'))
    w(f'{M}ios/{ap}/subtitle.txt',field(t,'Subtitle'))
    w(f'{M}ios/{ap}/keywords.txt',field(t,'Keyword field'))
    w(f'{M}ios/{ap}/promotional_text.txt',field(t,'Promotional text'))
    w(f'{M}ios/{ap}/release_notes.txt',block(t,"What's New",'Description'))
    w(f'{M}ios/{ap}/description.txt',block(t,'Description',r'\Z') if False else t.split('**Description**')[1].split('\n',1)[1])
    w(f'{M}ios/{ap}/privacy_url.txt','https://roidnet.com/links/app-privacy.html?utm_source=quitvaping')
    # screenshots: fastlane deliver reads fastlane/screenshots/<locale>/
    sd=f'{R}/fastlane/screenshots/{ap}/'; os.makedirs(sd,exist_ok=True)
    for i in range(1,11): shutil.copy(S+f'apple/iphone_1320x2868_{i}_{l.replace("es419","es")}.png',sd+f'{i:02d}_APP_IPHONE_69.png')
w(M+'ios/primary_category.txt','HEALTH_AND_FITNESS'); w(M+'ios/secondary_category.txt','LIFESTYLE')
