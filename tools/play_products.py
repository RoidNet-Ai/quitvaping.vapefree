import os,json,time,urllib.request,urllib.error,urllib.parse
import jwt
info=json.loads(os.environ['PLAY_SA_JSON']); now=int(time.time())
claim={'iss':info['client_email'],'scope':'https://www.googleapis.com/auth/androidpublisher','aud':'https://oauth2.googleapis.com/token','iat':now,'exp':now+3600}
assertion=jwt.encode(claim,info['private_key'],algorithm='RS256')
data=urllib.parse.urlencode({'grant_type':'urn:ietf:params:oauth:grant-type:jwt-bearer','assertion':assertion}).encode()
req=urllib.request.Request('https://oauth2.googleapis.com/token',data=data,method='POST')
with urllib.request.urlopen(req,timeout=60) as resp: tok=json.loads(resp.read())['access_token']
for path in ['subscriptions','oneTimeProducts']:
 url=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.roidnet.quitvaping.vapefree/{path}?pageSize=50'
 req=urllib.request.Request(url,headers={'Authorization':'Bearer '+tok})
 try:
  with urllib.request.urlopen(req,timeout=60) as resp: print('PLAY',path,resp.status,resp.read().decode()[:6000])
 except urllib.error.HTTPError as e: print('PLAY',path,e.code,e.read().decode()[:1000])
