import os,json,time,urllib.request,urllib.parse
import jwt
info=json.loads(os.environ['PLAY_SA_JSON']); now=int(time.time())
claim={'iss':info['client_email'],'scope':'https://www.googleapis.com/auth/androidpublisher','aud':'https://oauth2.googleapis.com/token','iat':now,'exp':now+3600}
assertion=jwt.encode(claim,info['private_key'],algorithm='RS256')
data=urllib.parse.urlencode({'grant_type':'urn:ietf:params:oauth:grant-type:jwt-bearer','assertion':assertion}).encode()
req=urllib.request.Request('https://oauth2.googleapis.com/token',data=data,method='POST')
with urllib.request.urlopen(req,timeout=60) as resp: tok=json.loads(resp.read())['access_token']
def get(path):
 req=urllib.request.Request(f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.roidnet.quitvaping.vapefree/{path}?pageSize=50',headers={'Authorization':'Bearer '+tok})
 with urllib.request.urlopen(req,timeout=60) as resp: return json.loads(resp.read())
d=get('subscriptions')
for s in d.get('subscriptions',[]):
 for bp in s.get('basePlans',[]):
  us=[r for r in bp.get('regionalConfigs',[]) if r['regionCode']=='US']
  print('PLAY_SUB',s['productId'],bp['basePlanId'],bp.get('state'),us)
d=get('oneTimeProducts')
for s in d.get('oneTimeProducts',[]):
 print('PLAY_OTP',s['productId'],json.dumps(s)[:1200])
