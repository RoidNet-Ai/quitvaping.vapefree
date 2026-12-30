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
elif MODE=='prepare':
 # attach build 13, notes, release type
 bs=[b for b in builds() if b['attributes'].get('version')=='13' and b['attributes'].get('processingState')=='VALID']
 assert bs,'build 13 VALID not found'
 bid=bs[0]['id']; print('attach',bid)
 s,d=asc('PATCH',f'/v1/appStoreVersions/{VID}/relationships/build',{'data':{'type':'builds','id':bid}}); print('attach resp',s,json.dumps(d)[:500])
 notes=open('docs/store/app-review-notes.txt').read()
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail')
 rd=d['data']; print('rd',rd['id'],rd['attributes'])
 attrs=dict(rd['attributes']); attrs['notes']=notes
 s,d=asc('PATCH',f"/v1/appStoreReviewDetails/{rd['id']}",{'data':{'type':'appStoreReviewDetails','id':rd['id'],'attributes':attrs}}); print('notes patch',s)
 s,d=asc('PATCH',f'/v1/appStoreVersions/{VID}',{'data':{'type':'appStoreVersions','id':VID,'attributes':{'releaseType':'AFTER_APPROVAL'}}}); print('releaseType',s)
 version()
 s,d=asc('GET',f'/v1/appStoreVersions/{VID}/appStoreReviewDetail'); print('notes len',len(d['data']['attributes'].get('notes') or ''))
elif MODE=='submit':
 # cancel unresolved
 s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={AID}&limit=10')
 for x in d.get('data',[]):
  if x['attributes'].get('state')=='UNRESOLVED_ISSUES':
   print('cancel',x['id'])
   s2,d2=asc('PATCH',f"/v1/reviewSubmissions/{x['id']}",{'data':{'type':'reviewSubmissions','id':x['id'],'attributes':{'canceled':True}}}); print(' cancel resp',s2,json.dumps(d2)[:400])
 for i in range(30):
  s,d=asc('GET',f'/v1/reviewSubmissions?filter[app]={AID}&limit=10')
  states=[x['attributes'].get('state') for x in d.get('data',[])]
  print('states',states)
  if 'UNRESOLVED_ISSUES' not in states: break
  time.sleep(10)
 # collect items
 items=[('appStoreVersions',VID,'appStoreVersion')]
 s,d=asc('GET',f'/v1/apps/{AID}/inAppPurchasesV2?limit=50')
 for x in d['data']: items.append(('inAppPurchases',x['id'],'inAppPurchase'))
 s,d=asc('GET',f'/v1/apps/{AID}/subscriptionGroups?limit=10')
 for g in d['data']:
  items.append(('subscriptionGroups',g['id'],'subscriptionGroup'))
  s2,d2=asc('GET',f"/v1/subscriptionGroups/{g['id']}/subscriptions?limit=50")
  for x in d2['data']: items.append(('subscriptions',x['id'],'subscription'))
 print('items',items)
 s,d=asc('POST','/v1/reviewSubmissions',{'data':{'type':'reviewSubmissions','attributes':{'platform':'IOS'},'relationships':{'app':{'data':{'type':'apps','id':AID}}}}})
 print('create submission',s,json.dumps(d)[:800]); sub=d['data']['id']; print('SUBMISSION',sub)
 for typ,iid,rel in items:
  body={'data':{'type':'reviewSubmissionItems','relationships':{'reviewSubmission':{'data':{'type':'reviewSubmissions','id':sub}},rel:{'data':{'type':typ,'id':iid}}}}}
  s,d=asc('POST','/v1/reviewSubmissionItems',body); print(' add',rel,iid,s,json.dumps(d)[:300])
 s,d=asc('PATCH',f'/v1/reviewSubmissions/{sub}',{'data':{'type':'reviewSubmissions','id':sub,'attributes':{'submitted':True}}})
 print('submitted patch',s,json.dumps(d)[:800])
 time.sleep(5)
 s,d=asc('GET',f'/v1/reviewSubmissions/{sub}'); print('readback',s,d['data']['attributes'])
 s,d=asc('GET',f'/v1/reviewSubmissions/{sub}/items?limit=50')
 for x in d.get('data',[]): print(' ITEM',x['id'],x['attributes'])
 version()
