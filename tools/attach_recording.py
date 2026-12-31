import os,sys,json,urllib.request,urllib.error
sys.path.insert(0,'tools')
from store_inspect import asc
RD='b9ae3560-2cd5-4a00-a927-b4ae90c4310a'
path=sys.argv[1] if len(sys.argv)>1 else 'review-recording.mp4'
size=os.path.getsize(path); name=os.path.basename(path)
print('file',name,size)
s,d=asc('GET',f'/v1/appStoreReviewDetails/{RD}/appStoreReviewAttachments?limit=20')
print('existing',s,[(x['id'],x['attributes']) for x in d.get('data',[])])
body={'data':{'type':'appStoreReviewAttachments','attributes':{'fileName':name,'fileSize':size},
 'relationships':{'appStoreReviewDetail':{'data':{'type':'appStoreReviewDetails','id':RD}}}}}
s,d=asc('POST','/v1/appStoreReviewAttachments',body)
print('reserve',s,json.dumps(d)[:1500])
assert s in (200,201),d
att=d['data']; aid=att['id']; ops=att['attributes'].get('uploadOperations') or []
print('attachment',aid,'ops',len(ops))
data=open(path,'rb').read()
for op in ops:
 chunk=data[op['offset']:op['offset']+op['length']]
 req=urllib.request.Request(op['url'],data=chunk,method=op.get('method','PUT'))
 for h in op.get('requestHeaders',[]): req.add_header(h['name'],h['value'])
 try:
  with urllib.request.urlopen(req,timeout=300) as r: print('chunk',op['offset'],op['length'],r.status)
 except urllib.error.HTTPError as e:
  print('chunk FAIL',e.code,e.read()[:500]); raise
s,d=asc('PATCH',f'/v1/appStoreReviewAttachments/{aid}',
 {'data':{'type':'appStoreReviewAttachments','id':aid,'attributes':{'uploaded':True}}})
print('commit',s,json.dumps(d)[:1000])
s,d=asc('GET',f'/v1/appStoreReviewDetails/{RD}/appStoreReviewAttachments?limit=20')
print('readback',s,[(x['id'],x['attributes']) for x in d.get('data',[])])
