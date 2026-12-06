"""Zählt die Werte der positionsgebundenen Aufrufe von Prod_Update_Datenbankeinstellungen
(Datenbankmenü, Funktionen_Modul) gegen die Parameterliste der Prozedur.
Aufruf aus dem Repository-Wurzelordner: python3 -I tools/sqlserver/positionen.py"""
import re,sys
def args_of(text, start):
    i=text.index('(',start)+1; tiefe=0; s=False; cur=''; out=[]
    while True:
        c=text[i]
        if s:
            cur+=c
            if c=='"': s=False
        elif c=='"': s=True; cur+=c
        elif c=='(': tiefe+=1; cur+=c
        elif c==')':
            if tiefe==0: out.append(cur); return out
            tiefe-=1; cur+=c
        elif c==',' and tiefe==0: out.append(cur); cur=''
        else: cur+=c
        i+=1
def clean(a): return re.sub(r'\s+',' ',a.replace('_\r\n',' ')).strip()
proc=open('sql-server/prozeduren/Prod_Update_Datenbankeinstellungen.sql',encoding='utf-8-sig').read()
kopf=proc[:proc.upper().index('\nAS')]
params=re.findall(r'^\s*(@\w+)',kopf,re.M)
print('Parameter:',len(params))
form=open('access-export/formulare/Datenbankmenü.form.txt','rb').read()[2:].decode('utf-16-le')
mod=open('access-export/module/Funktionen_Modul.bas',encoding='cp1252').read()
for name,t in (('Formular',form),('Funktionen_Modul',mod)):
    for m in re.finditer(r'SPAktionsabfrage\("Prod_Update_Datenbankeinstellungen"',t):
        a=[clean(x) for x in args_of(t,m.start())][2:]  # ohne Name, Rückgabeart
        print(name,'Werte:',len(a))
        for k,(pa,v) in enumerate(zip(params,a),1):
            if v and v!='Null' or pa.lower() in('@strde_hmac_schluessel',): 
                if 'Me.' not in v or 'HMAC' in v or k>len(params)-3: print(f'  {k:2} {pa:40} {v}')
