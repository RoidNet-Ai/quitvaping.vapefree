import os,json,time,base64,urllib.request,urllib.error,urllib.parse
# ASC JWT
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
 sig=r.to_bytes(32,'big')+s.to_bytes(32,'big')
 return f'{head}.{pay}.{b64u(sig)}'
TOK=asc_token()
def call(method,url,body=None,headers=None):
 data=json.dumps(body).encode() if body is not None else None
 h={'Content-Type':'application/json'}; h.update(headers or {})
 req=urllib.request.Request(url,data=data,method=method,headers=h)
 try:
  with urllib.request.urlopen(req,timeout=60) as resp:
   raw=resp.read().decode(); return resp.status,(json.loads(raw) if raw else {})
 except urllib.error.HTTPError as e:
  raw=e.read().decode('utf-8','replace')
  try: return e.code,json.loads(raw)
  except: return e.code,{'raw':raw[:800]}
def asc(method,path,body=None): return call(method,'https://api.appstoreconnect.apple.com'+path,body,{'Authorization':'Bearer '+TOK})
BUNDLE='com.roidnet.quitvaping.vapefree'
s,d=asc('GET',f'/v1/apps?filter[bundleId]={BUNDLE}&limit=5')
print('ASC apps',s)
app=d['data'][0]; aid=app['id']; print('APP',aid,app['attributes'])
s,d=asc('GET',f'/v1/apps/{aid}/appStoreVersions?limit=10')
for v in d.get('data',[]): print('VERSION',v['id'],v['attributes'].get('versionString'),v['attributes'].get('appStoreState'),v['attributes'].get('releaseType'))
s,d=asc('GET',f'/v1/apps/{aid}/inAppPurchasesV2?limit=50')
print('IAPs',s)
for x in d.get('data',[]): print(' IAP',x['id'],x['attributes'].get('productId'),x['attributes'].get('name'),x['attributes'].get('state'),x['attributes'].get('inAppPurchaseType'))
s,d=asc('GET',f'/v1/apps/{aid}/subscriptionGroups?limit=10')
print('GROUPS',s)
for g in d.get('data',[]):
 print(' GROUP',g['id'],g['attributes'])
 s2,d2=asc('GET',f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
 for x in d2.get('data',[]): print('  SUB',x['id'],x['attributes'].get('productId'),x['attributes'].get('name'),x['attributes'].get('state'),x['attributes'].get('subscriptionPeriod'))
s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={aid}&limit=10')
print('SUBMISSIONS',s)
for x in d.get('data',[]): print(' RS',x['id'],x['attributes'])
# RevenueCat v2
rc=os.environ.get('REVENUECAT_DEV_KEY','')
print('RC key present',bool(rc))
if rc:
 for path in ['/v2/projects/projdafe3b33/apps?limit=20','/v2/projects/projdafe3b33/products?limit=100','/v2/projects/projdafe3b33/entitlements?limit=50','/v2/projects/projdafe3b33/offerings?limit=50']:
  s,d=call('GET','https://api.revenuecat.com'+path,headers={'Authorization':'Bearer '+rc})
  print('RC',path,s,json.dumps(d)[:6000])
# RC public offerings with shipped iOS key (public key, print product ids only)
pub=os.environ.get('RC_IOS_KEY','')
print('RC_IOS_KEY present',bool(pub),'prefix',pub[:5])
if pub:
 s,d=call('GET','https://api.revenuecat.com/v1/subscribers/$RCAnonymousID:diagnostic/offerings',headers={'Authorization':'Bearer '+pub,'X-Platform':'ios'})
 print('RC public offerings',s,json.dumps(d)[:8000])
