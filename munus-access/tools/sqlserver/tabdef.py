"""Spaltendefinitionen aus CREATE-TABLE-Skripten lesen."""
import re
def spalten(pfad):
    t=open(pfad,encoding='utf-8-sig').read()
    kopf=t[t.index('CREATE TABLE'):]
    kopf=kopf[:kopf.index('CONSTRAINT') if 'CONSTRAINT' in kopf.split(') ON [PRIMARY]')[0] else kopf.index(') ON [PRIMARY]')]
    res=[]
    for m in re.finditer(r'^\s*\[([^\]]+)\] (\[?\w+\]?(?:\([^)]*\))?)( IDENTITY\(1,1\))? (NOT NULL|NULL)',kopf,re.M):
        res.append(dict(name=m.group(1),typ=m.group(2).replace('[','').replace(']',''),ident=bool(m.group(3)),notnull=m.group(4)=='NOT NULL'))
    defaults=dict((b,a) for a,b in re.findall(r'DEFAULT \((.*)\) FOR \[([^\]]+)\]',t))
    for r in res: r['default']=defaults.get(r['name'])
    return res
