import os,sys,json,time,base64,urllib.request,urllib.error,urllib.parse
MODE=sys.argv[1] if len(sys.argv)>1 else 'inspect'
PKG='com.roidnet.quitvaping.vapefree'
PLAY_ID='com.roidnet.quitvaping.pro_yr_welcome'
APPLE_ID='com.roidnet.quitvaping.pro_yearly_welcome'
APPLE_SUB='6840001475'; APP='6839991050'; RC_PROJ='projdafe3b33'
TARGET={'currencyCode':'USD','units':'14','nanos':990000000}

def call(method,url,body=None,headers=None):
    data=json.dumps(body).encode() if body is not None else None
    h={'Content-Type':'application/json'}; h.update(headers or {})
    req=urllib.request.Request(url,data=data,method=method,headers=h)
    try:
        with urllib.request.urlopen(req,timeout=90) as r:
            raw=r.read().decode(); return r.status,(json.loads(raw) if raw else {})
    except urllib.error.HTTPError as e:
        raw=e.read().decode('utf-8','replace')
        try: return e.code,json.loads(raw)
        except Exception: return e.code,{'raw':raw[:1500]}

# ---- Play ----
import jwt
info=json.loads(os.environ['PLAY_SA_JSON']); now=int(time.time())
assertion=jwt.encode({'iss':info['client_email'],'scope':'https://www.googleapis.com/auth/androidpublisher','aud':'https://oauth2.googleapis.com/token','iat':now,'exp':now+3600},info['private_key'],algorithm='RS256')
data=urllib.parse.urlencode({'grant_type':'urn:ietf:params:oauth:grant-type:jwt-bearer','assertion':assertion}).encode()
req=urllib.request.Request('https://oauth2.googleapis.com/token',data=data,method='POST')
with urllib.request.urlopen(req,timeout=60) as r: PTOK=json.loads(r.read())['access_token']
PB=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'
def play(method,path,body=None):
    return call(method,PB+path,body,{'Authorization':'Bearer '+PTOK})
def play_welcome():
    s,d=play('GET',f'/subscriptions/{PLAY_ID}')
    print('PLAY get',s)
    if s>=400: print(json.dumps(d)[:1500]); return None
    for bp in d.get('basePlans',[]):
        us=[x for x in bp.get('regionalConfigs',[]) if x['regionCode']=='US']
        print('PLAY baseplan',bp.get('basePlanId'),bp.get('state'),'regions',len(bp.get('regionalConfigs',[])),'US',us,'otherRegions',bp.get('otherRegionsConfig'),'regionsVersion',bp.get('regionsVersion') or d.get('regionsVersion'))
    return d

# ---- Apple ----
def b64u(b): return base64.urlsafe_b64encode(b).rstrip(b'=').decode()
def asc_token():
    from cryptography.hazmat.primitives import hashes,serialization
    from cryptography.hazmat.primitives.asymmetric import ec,utils
    key=os.environ['ASC_KEY_P8'].strip()
    if 'BEGIN' not in key:
        try: key=base64.b64decode(key).decode()
        except Exception: key=key.replace('\\n','\n')
    now=int(time.time())
    head=b64u(json.dumps({'alg':'ES256','kid':os.environ.get('ASC_KEY_ID','XNCL6YSP92'),'typ':'JWT'}).encode())
    pay=b64u(json.dumps({'iss':os.environ.get('ASC_ISSUER_ID','b2ce6a35-e81a-49bf-8d70-71266b8ae739'),'iat':now,'exp':now+900,'aud':'appstoreconnect-v1'}).encode())
    msg=f'{head}.{pay}'.encode()
    priv=serialization.load_pem_private_key(key.encode(),None)
    der=priv.sign(msg,ec.ECDSA(hashes.SHA256()))
    r,s=utils.decode_dss_signature(der)
    return f'{head}.{pay}.{b64u(r.to_bytes(32,"big")+s.to_bytes(32,"big"))}'
ATOK=asc_token()
def asc(method,path,body=None):
    return call(method,'https://api.appstoreconnect.apple.com'+path,body,{'Authorization':'Bearer '+ATOK})
def apple_state(label):
    s,d=asc('GET',f'/v1/apps/{APP}/appStoreVersions?limit=5')
    print(label,'APPLE versions',s,[(v['attributes'].get('versionString'),v['attributes'].get('appStoreState'),v['attributes'].get('releaseType')) for v in d.get('data',[])])
    s,d=asc('GET',f'/v1/subscriptions/{APPLE_SUB}')
    print(label,'APPLE sub',s,(d.get('data') or {}).get('attributes'))
    s,d=asc('GET',f'/v1/subscriptions/{APPLE_SUB}/prices?include=subscriptionPricePoint,territory&limit=200')
    print(label,'APPLE prices',s,'count',len(d.get('data',[])))
    inc={x['id']:x for x in d.get('included',[])}
    for p in d.get('data',[]):
        rel=p.get('relationships',{})
        pp=(rel.get('subscriptionPricePoint',{}).get('data') or {}).get('id')
        terr=(rel.get('territory',{}).get('data') or {}).get('id')
        if terr in ('USA',None) or p['attributes'].get('startDate'):
            print(' PRICE',p['id'],p['attributes'],'territory',terr,'point',pp,(inc.get(pp) or {}).get('attributes'))
    if s>=400: print(json.dumps(d)[:1500])
    s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={APP}&limit=5')
    print(label,'APPLE submissions',s,[(x['id'],x['attributes'].get('state')) for x in d.get('data',[])])
    return d

def rc_state(label):
    rc=os.environ.get('REVENUECAT_DEV_KEY','')
    h={'Authorization':'Bearer '+rc}
    for path in [f'/v2/projects/{RC_PROJ}/products?limit=100',f'/v2/projects/{RC_PROJ}/entitlements?limit=50',f'/v2/projects/{RC_PROJ}/offerings?limit=50']:
        s,d=call('GET','https://api.revenuecat.com'+path,headers=h)
        items=d.get('items',[]) if isinstance(d,dict) else []
        if 'products' in path:
            sel=[{k:x.get(k) for k in ('id','app_id','store_identifier','state','type')} for x in items if 'welcome' in (x.get('store_identifier') or '')]
            print(label,'RC welcome products',s,sel)
        else:
            print(label,'RC',path.split('/')[-1].split('?')[0],s,[(x.get('id'),x.get('lookup_key'),x.get('state')) for x in items])
            for x in items:
                kind='entitlements' if 'entitlements' in path else 'offerings'
                sub='products' if kind=='entitlements' else 'packages'
                s2,d2=call('GET',f'https://api.revenuecat.com/v2/projects/{RC_PROJ}/{kind}/{x["id"]}/{sub}?limit=100',headers=h)
                its=d2.get('items',[]) if isinstance(d2,dict) else []
                print(label,'RC',kind,x.get('lookup_key'),sub,s2,json.dumps(its)[:1200] if s2<400 else json.dumps(d2)[:400])

print('MODE',MODE)
play_welcome(); apple_state('BEFORE'); rc_state('BEFORE')
if MODE!='apply':
    sys.exit(0)

# ---- Apply Play: US 14.99 exact, other regions scaled by same ratio snapped to local price points (fleet-proven) ----
def val(p): return int(p.get('units','0'))+p.get('nanos',0)/1e9
def money(cur,v):
    u=int(v); n=int(round((v-u)*1e9))
    if n>=1000000000: u,n=u+1,n-1000000000
    q={'currencyCode':cur,'units':str(u)}
    if n: q['nanos']=n
    return q
ZERO_DECIMAL=('JPY','KRW','VND','IDR','CLP','COP','HUF','TWD','XOF','XAF','ISK','UGX','PYG','KHR','LAK','MMK')
def snap(p,f):
    cur=p['currencyCode']; v=val(p)*f
    if cur in ZERO_DECIMAL:
        v=round(v/100)*100 if v>=10000 else round(v/10)*10 if v>=1000 else round(v)
    elif v>=10: v=round(v)-0.01
    else: v=round(v,2)
    return money(cur,max(v,0.01))
s,sub=play('GET',f'/subscriptions/{PLAY_ID}'); assert s<400,sub
for bp in sub.get('basePlans',[]):
    if bp.get('basePlanId')!='yearly': continue
    rc={c['regionCode']:c for c in bp.get('regionalConfigs',[])}
    old_us=val(rc['US']['price']); f=14.99/old_us
    print('PLAY scale factor',f,'old US',old_us)
    for code,cfg in rc.items():
        cfg['price']=money('USD',14.99) if code=='US' else snap(cfg['price'],f)
    o=bp.get('otherRegionsConfig') or {}
    if o.get('usdPrice'): o['usdPrice']=snap(o['usdPrice'],f)
    if o.get('eurPrice'): o['eurPrice']=snap(o['eurPrice'],f)
    bp.pop('state',None)
rv=(sub.get('regionsVersion') or {}).get('version') or '2026/01'
mask=urllib.parse.quote('basePlans',safe='')
s,d=play('PATCH',f'/subscriptions/{PLAY_ID}?updateMask={mask}&regionsVersion.version={urllib.parse.quote(str(rv))}',sub)
print('PLAY patch regionsVersion',rv,s,json.dumps(d)[:1200])
play_after=play_welcome()

# ---- Apply Apple: USA price point 14.99, equalized territories ----
s,d=asc('GET',f'/v1/subscriptions/{APPLE_SUB}/pricePoints?filter[territory]=USA&limit=200')
print('APPLE pricePoints USA',s,'count',len(d.get('data',[])))
points=d.get('data',[])
match=[p for p in points if str(p['attributes'].get('customerPrice')) in ('14.99','14.990')]
print('APPLE 14.99 points',[(p['id'],p['attributes']) for p in match])
if match:
    pp=match[0]
    # equalizations with pagination
    eq=[]; path=f"/v1/subscriptionPricePoints/{pp['id']}/equalizations?limit=200"
    while path:
        s,d=asc('GET',path)
        print('APPLE equalizations page',s,len(d.get('data',[])))
        if s>=400: print(json.dumps(d)[:1000]); break
        eq+=d.get('data',[])
        nxt=(d.get('links') or {}).get('next')
        path=nxt.replace('https://api.appstoreconnect.apple.com','') if nxt else None
    def ter_of(e):
        t=(e.get('relationships',{}).get('territory',{}).get('data') or {}).get('id') or e['attributes'].get('territory')
        if not t:
            try:
                pad='='*(-len(e['id'])%4)
                t=json.loads(base64.urlsafe_b64decode(e['id']+pad)).get('t')
            except Exception: t=None
        return t
    targets=[(pp,'USA')]+[(e,ter_of(e)) for e in eq if ter_of(e)]
    print('APPLE price targets',len(targets))
    ok=0; fails=[]
    for epp,ter in targets:
        body={'data':{'type':'subscriptionPrices','attributes':{'preserveCurrentPrice':False},
          'relationships':{'subscription':{'data':{'type':'subscriptions','id':APPLE_SUB}},
                           'subscriptionPricePoint':{'data':{'type':'subscriptionPricePoints','id':epp['id']}},
                           'territory':{'data':{'type':'territories','id':ter}}}}}
        s,d=asc('POST','/v1/subscriptionPrices',body)
        if s<300: ok+=1
        else: fails.append((ter,s,json.dumps(d)[:300]))
    print('APPLE prices created',ok,'/',len(targets),'fails sample',fails[:5])
else:
    print('APPLE BLOCKER no USA 14.99 price point; sample',[p['attributes'].get('customerPrice') for p in points[:10]])
apple_state('AFTER'); rc_state('AFTER')
