"""Append keys to all six string tables.
Usage: python3 tool/i18n/addkeys.py keys.txt
keys.txt: blocks "@lang" followed by key=value lines (langs en ar tr es de fr).
Every language must define the same keys; existing keys are rejected."""
import sys,pathlib,re
root=pathlib.Path(__file__).resolve().parents[2]
L={};cur=None
for line in open(sys.argv[1],encoding='utf-8').read().split('\n'):
    if line.startswith('@'): cur=line[1:].strip(); L[cur]={}; continue
    if line.strip() and cur: k,v=line.split('=',1); L[cur][k]=v
base=set(L['en'])
for c,d in L.items(): assert set(d)==base,(c,set(d)^base)
assert set(L)=={'en','ar','tr','es','de','fr'}
q=lambda s:"'"+s.replace("\\","\\\\").replace("'","\\'")+"'"
sp=root/'lib/core/l10n/strings.dart'; s=sp.read_text()
for k in base: assert f"'{k}':" not in s,k
blk=lambda c:''.join(f"      {q(k)}: {q(v)},\n" for k,v in L[c].items())
i=s.index("    },\n    'ar': {"); s=s[:i]+blk('en')+s[i:]
j=s.index("    },\n",s.index("    'ar': {")+10); s=s[:j]+blk('ar')+s[j:]
sp.write_text(s)
for c in ['tr','es','de','fr']:
    f=root/f'lib/core/l10n/strings_{c}.dart'; d=f.read_text(); k=d.rindex('};')
    f.write_text(d[:k]+''.join(f"  {q(a)}: {q(b)},\n" for a,b in L[c].items())+d[k:])
    with open(root/f'tool/i18n/{c}.txt','a') as o: o.write(''.join(f"{a}={b}\n" for a,b in L[c].items()))
