import os,sys,json,time
sys.path.insert(0,'tools')
from store_inspect import asc,call
AID='6839991050'; VID='17538391-3b30-4dce-a785-3251b974875b'
MODE=sys.argv[1] if len(sys.argv)>1 else 'inspect'
def builds():
 s,d=asc('GET',f'/v1/builds?filter[app]={AID}&sort=-uploadedDate&limit=10')
 print('builds',s)
 for b in d.get('data',[]): print(' BUILD',b['id'],b['attributes'].get('version'),b['attributes'].get('processingState'),b['attributes'].get('uploadedDate'))
 return d.get('data',[])
def version():
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}')
 print('version',s,d.get('data',{}).get('attributes'))
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/build')
 print('attached',s,(d.get('data') or {}).get('id'),(d.get('data') or {}).get('attributes'))
 return d
if MODE=='inspect':
 version(); builds()
 s,d=asc('GET',f'/v1/apps/{AID}/appAvailabilitiesV2?limit=5'); print('availV2',s,json.dumps(d)[:1500])
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail')
 print('reviewDetail',s,json.dumps(d)[:2000])
 s,d=asc('GET',f'/v1/apps/{AID}/ageRatingDeclaration'); print('age',s,json.dumps(d)[:2000])
elif MODE=='matrix':
 # Read-only: US price of every Apple product + availability + attachments.
 import urllib.parse
 subs=[('6840000989','pro_weekly'),('6840001287','pro_monthly'),('6840001200','pro_yearly'),('6840001475','pro_yearly_welcome')]
 for sid,name in subs:
  s,d=asc('GET',f'/v1/subscriptions/{sid}/prices?include=subscriptionPricePoint,territory&limit=200')
  inc={x['id']:x for x in d.get('included',[])}
  for p in d.get('data',[]):
   rel=p.get('relationships',{})
   terr=(rel.get('territory',{}).get('data') or {}).get('id')
   if terr=='USA':
    pp=(rel.get('subscriptionPricePoint',{}).get('data') or {}).get('id')
    print('APPLE_PRICE',name,(inc.get(pp) or {}).get('attributes'),p['attributes'])
 for iid,name in [('6839999925','pro_lifetime'),('6843436285','remove_ads')]:
  for path in [f'/v2/inAppPurchases/{iid}/inAppPurchasePriceSchedule?include=manualPrices,automaticPrices,baseTerritory',
               f'/v1/inAppPurchasePriceSchedules/{iid}?include=manualPrices,automaticPrices,baseTerritory']:
   s,d=asc('GET',path); print('APPLE_IAP_SCHEDULE',name,path.split('?')[0],s,json.dumps(d)[:2500])
   if s==200:
    import base64 as b64mod
    for x in d.get('included',[]):
     if x['type']!='inAppPurchasePrices': continue
     try: dec=json.loads(b64mod.urlsafe_b64decode(x['id']+'=='))
     except Exception: dec={}
     if dec.get('t')=='USA':
      print('APPLE_IAP_USA',name,dec,x.get('attributes'))
      s3,d3=asc('GET',f"/v1/inAppPurchasePricePoints/{dec.get('p')}")
      print('APPLE_IAP_POINT',name,s3,(d3.get('data') or {}).get('attributes'))
    break
 for path in [f'/v2/appAvailabilities?filter[app]={AID}&limit=5',
              f'/v1/apps/{AID}/appAvailabilityV2',
              f'/v2/apps/{AID}/appAvailabilityV2?include=territoryAvailabilities']:
  s,d=asc('GET',path); print('AVAIL',path,s,json.dumps(d)[:1200])
  if s==200:
   s2,d2=asc('GET',f'/v2/appAvailabilities/{AID}/territoryAvailabilities?limit=200')
   items=d2.get('data',[]); avail=[x for x in items if x.get('attributes',{}).get('available')]
   print('TERRITORIES',s2,'total',len(items),'available',len(avail))
   for x in items:
    if not x.get('attributes',{}).get('available'): print('TERRITORY_UNAVAILABLE',x['id'],x.get('attributes'),x.get('relationships'))
   break
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail')
 rd=(d.get('data') or {}).get('id'); print('RD',rd)
 if rd:
  s,d=asc('GET',f'/v1/appStoreReviewDetails/{rd}/appStoreReviewAttachments?limit=20')
  print('ATTACHMENTS',s,json.dumps(d)[:2000])
 version()
elif MODE=='prepare':
 # attach build 14, versionString 1.1.2, notes, release type. NO submit.
 bs=[b for b in builds() if b['attributes'].get('version')=='14' and b['attributes'].get('processingState')=='VALID']
 assert bs,'build 14 VALID not found'
 bid=bs[0]['id']; print('attach',bid)
 s,d=asc('PATCH',f'/v1/appStoreVersions/{VID}/relationships/build',{'data':{'type':'builds','id':bid}}); print('attach resp',s,json.dumps(d)[:500])
 notes=open('docs/store/app-review-notes.txt').read()
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail')
 rd=d['data']; print('rd',rd['id'],rd['attributes'])
 attrs=dict(rd['attributes']); attrs['notes']=notes
 s,d=asc('PATCH',f"/v1/appStoreReviewDetails/{rd['id']}",{'data':{'type':'appStoreReviewDetails','id':rd['id'],'attributes':attrs}}); print('notes patch',s)
 s,d=asc('PATCH',f'/v1/appStoreVersions/{VID}',{'data':{'type':'appStoreVersions','id':VID,'attributes':{'releaseType':'AFTER_APPROVAL','versionString':'1.1.2'}}}); print('releaseType+versionString',s,json.dumps(d)[:600])
 version()
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail'); print('notes len',len(d['data']['attributes'].get('notes') or ''))
elif MODE=='submit':
 # cancel unresolved AND empty ready drafts, wait COMPLETE
 s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={AID}&limit=20')
 for x in d.get('data',[]):
  st=x['attributes'].get('state')
  if st in ('UNRESOLVED_ISSUES','READY_FOR_REVIEW'):
   s2,items_d=asc('GET',f"/v1/reviewSubmissions/{x['id']}/items?limit=50")
   n=len(items_d.get('data',[]))
   print('existing',x['id'],st,'items',n)
   if st=='UNRESOLVED_ISSUES' or n==0:
    s3,d3=asc('PATCH',f"/v1/reviewSubmissions/{x['id']}",{'data':{'type':'reviewSubmissions','id':x['id'],'attributes':{'canceled':True}}})
    print(' cancel',x['id'],s3,json.dumps(d3)[:300])
 for i in range(60):
  s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={AID}&limit=20')
  states=[x['attributes'].get('state') for x in d.get('data',[])]
  print('states',states)
  if not any(st in ('UNRESOLVED_ISSUES','CANCELING') for st in states): break
  time.sleep(10)
 else:
  raise SystemExit('old submission never COMPLETE')
 def pick_version(path,label):
  s,d=asc('GET',path)
  print(label,'versions',s,[(v['id'],v['attributes']) for v in d.get('data',[])])
  vs=d.get('data',[])
  for pref in ('PREPARE_FOR_SUBMISSION','READY_FOR_REVIEW','WAITING_FOR_REVIEW'):
   for v in vs:
    if v['attributes'].get('state')==pref: return v['id']
  return vs[0]['id'] if vs else None
 items=[('appStoreVersions',VID,'appStoreVersion')]
 s,d=asc('GET',f'/v1/apps/{AID}/inAppPurchasesV2?limit=50')
 for x in d['data']:
  vid=pick_version(f"/v2/inAppPurchases/{x['id']}/versions?limit=20",'iap '+x['id'])
  assert vid,'no iap version '+x['id']
  items.append(('inAppPurchaseVersions',vid,'inAppPurchaseVersion'))
 s,d=asc('GET',f'/v1/apps/{AID}/subscriptionGroups?limit=10')
 for g in d['data']:
  vid=pick_version(f"/v1/subscriptionGroups/{g['id']}/versions?limit=20",'group '+g['id'])
  assert vid,'no group version'
  items.append(('subscriptionGroupVersions',vid,'subscriptionGroupVersion'))
  s2,d2=asc('GET',f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
  for x in d2['data']:
   vid=pick_version(f"/v1/subscriptions/{x['id']}/versions?limit=20",'sub '+x['id'])
   assert vid,'no sub version '+x['id']
   items.append(('subscriptionVersions',vid,'subscriptionVersion'))
 print('items',items)
 assert len(items)==8,'expected 8 items got %d'%len(items)
 s,d=asc('POST','/v1/reviewSubmissions',{'data':{'type':'reviewSubmissions','attributes':{'platform':'IOS'},'relationships':{'app':{'data':{'type':'apps','id':AID}}}}})
 print('create submission',s,json.dumps(d)[:500]); assert s in (200,201),d
 sub=d['data']['id']; print('SUBMISSION',sub)
 for typ,iid,rel in items:
  body={'data':{'type':'reviewSubmissionItems','relationships':{'reviewSubmission':{'data':{'type':'reviewSubmissions','id':sub}},rel:{'data':{'type':typ,'id':iid}}}}}
  s,d=asc('POST','/v1/reviewSubmissionItems',body); print(' add',rel,iid,s,json.dumps(d)[:400])
  assert s in (200,201),d
 s,d=asc('PATCH',f'/v1/reviewSubmissions/{sub}',{'data':{'type':'reviewSubmissions','id':sub,'attributes':{'submitted':True}}})
 print('submitted patch',s,json.dumps(d)[:800]); assert s==200,d
 time.sleep(8)
 s,d=asc('GET',f'/v1/reviewSubmissions/{sub}'); print('readback',s,d['data']['attributes'])
 s,d=asc('GET',f'/v1/reviewSubmissions/{sub}/items?limit=50&include=appStoreVersion,inAppPurchaseVersion,subscriptionVersion,subscriptionGroupVersion')
 for x in d.get('data',[]): print(' ITEM',x['id'],x['attributes'],json.dumps(x.get('relationships',{}))[:500])
 version()
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail')
 print('notes len',len((d.get('data') or {}).get('attributes',{}).get('notes') or ''))
