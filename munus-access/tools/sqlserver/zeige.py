"""Datei maskiert anzeigen (Datenbanknamen, Bezeichner in [...], Texte, Mailadressen, Pfade).
Für das Sichten fremder Exporte, ohne echte Werte auszugeben.
Aufruf: python3 -I zeige.py datei [von bis]"""
import sys,re
t=open(sys.argv[1],encoding='utf-8-sig').read().splitlines()
von,bis=(int(sys.argv[2]),int(sys.argv[3])) if len(sys.argv)>3 else (1,len(t))
namen={}
def db(m):
    n=m.group(2)
    if n in ('Zentraldateien','master','msdb','tempdb','sys','Munus'): return m.group(0)
    namen.setdefault(n,'DB_%d'%(len(namen)+1)); return m.group(1)+namen[n]+m.group(3)
import glob,os
_SQL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "sql-server")
erlaubt={'dbo','Zentraldateien','Munus','master','PRIMARY','sys','name','XML'}
for g in glob.glob(os.path.join(_SQL, 'tabellen', '*.sql'))+glob.glob(os.path.join(_SQL, 'typen', '*.sql')):
    if 'aufbau' in g or 'aenderungen' in g: continue
    erlaubt|=set(re.findall(r'\[([^\]\[]+)\]',open(g,encoding='utf-8-sig').read()))
def klammer(m):
    s=m.group(1); return '['+(s if s in erlaubt else s[:2]+'***')+']'
for i in range(von-1,min(bis,len(t))):
    l=t[i]
    l=re.sub(r"(\[?)([\w\-]+)(\]?\.\[?dbo\]?)",db,l)
    l=re.sub(r"(USE \[)([^\]]+)(\])",db,l)
    l=re.sub(r"\[([^\]\[]+)\]",klammer,l)
    l=re.sub(r"[\w.\-]+@[\w.\-]+",'MAIL***',l)
    l=re.sub(r"[A-Za-z]:\\[^'\"\s]*",'PFAD***',l)
    l=re.sub(r"'([^']{2,})'",lambda m: "'"+(m.group(1) if m.group(1) in('Zentraldateien','Munus') or re.fullmatch(r'[\d.,:%\- ]*|[A-Z_]+|\s*',m.group(1)) else m.group(1)[:2]+'***')+"'",l)
    print(f"{i+1:4} {l}")
