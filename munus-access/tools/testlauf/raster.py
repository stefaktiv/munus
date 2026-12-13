"""Erzeugt tools/testlauf/Testraster.csv: das Raster für den automatischen Testlauf in Access
(Modul Testlauf_Modul). Stufe 1: jedes Menü mit Testdatensatz öffnen, jeden Reiter zeigen,
die Berichte der Menüs in der Vorschau öffnen; nach jedem Schritt ein Screenshot.

Aufruf aus dem Repository-Wurzelordner:  python3 -I tools/testlauf/raster.py
Spalten: Nr;Bereich;Formular;Aktion;Aufruf;Parameter;Steuerelement;Wert;Antworten;Bild;Freigabe;Bemerkung
  Aktion     Prozedur (Application.Run Aufruf, Parameter mit | getrennt), Formular (öffnen),
             Reiter (Seite Wert des Registers Steuerelement zeigen), Klick (Klick-Ereignis Aufruf
             des Formulars auslösen, Steuerelement = Schaltfläche), Bericht (Berichterstellung),
             Schließen (Formular bzw. alle Berichte), Wert (Steuerelement auf Wert setzen, {Jahr} =
             laufendes Jahr), Warten (Wert in ms), Bild (nur Screenshot)
  Antworten  Antworten auf Meldungen in diesem Schritt, mit | getrennt (Ja, Nein, OK, Abbrechen ...);
             ohne Angabe gilt die sichere Standardantwort (Nein bzw. Abbrechen)
  Bild       Dateiname des Screenshots nach dem Schritt (leer = kein Bild)
  Freigabe   ja/nein (nein = Schritt wird übersprungen und protokolliert)
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from formulare import lesen, baum, suche, beschriftung

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FORMULARE = os.path.join(REPO, 'access-export', 'formulare')
ZIEL = os.path.join(REPO, 'tools', 'testlauf', 'Testraster.csv')

# Formular, Bereich, Aktion, Aufruf, Parameter, ID für Berichte, Freigabe, Bemerkung
# IDs: Testdaten aus sql-server/daten/munus_testdaten.sql bzw. Grunddaten
MENUES = [
    ('Hauptmenü',                'Hauptmenü',          None,       '',                                  '',       0,    'ja', 'nach der Anmeldung geöffnet'),
    ('Person Menü',              'Personen',           'Prozedur', 'Aufruf_Personenmenü',               '4001|1', 4001, 'ja', ''),
    ('Adresse Menü',             'Personen',           'Prozedur', 'Aufruf_Adressmenü',                 '6001',   6001, 'ja', ''),
    ('Rufnummer Menü',           'Personen',           'Prozedur', 'Aufruf_Rufnummermenü',              '1',      1,    'ja', ''),
    ('Email Menü',               'Personen',           'Prozedur', 'Aufruf_Emailmenü',                  '1',      1,    'ja', ''),
    ('Konto Menü',               'Personen',           'Prozedur', 'Aufruf_Kontomenü',                  '703',    703,  'ja', ''),
    ('Freizeit Menü',            'Freizeiten',         'Prozedur', 'Aufruf_Freizeitmenü',               '1001|1', 1001, 'ja', ''),
    ('Freizeitoption Menü',      'Freizeiten',         'Prozedur', 'Freizeitoption_Menü_aufrufen',      '501',    501,  'ja', ''),
    ('Auswahlmöglichkeit Menü',  'Freizeiten',         'Prozedur', 'Auswahlmöglichkeit_Menü_aufrufen',  '5011',   5011, 'ja', ''),
    ('Anmeldung Menü',           'Anmeldungen',        'Prozedur', 'Aufruf_Anmeldemenü',                '7001|1', 7001, 'ja', ''),
    ('Import Menü',              'Anmeldungen',        'Prozedur', 'Aufruf_Importmenü',                 '901',    901,  'ja', 'Online-Anmeldung 901'),
    ('Gemeinde Menü',            'Gemeinden',          'Prozedur', 'Aufruf_Gemeindemenü',               '5001|1', 5001, 'ja', ''),
    ('Gemeindemitarbeiter Menü', 'Gemeinden',          'Prozedur', 'Aufruf_Gemeindemitarbeiter_Menü',   '3001|1', 3001, 'ja', ''),
    ('Verband Menü',             'Verbände',           'Prozedur', 'Aufruf_VER_Menü',                   '1|1',    1,    'ja', ''),
    ('Jugendring Menü',          'Jugendringe',        'Prozedur', 'Aufruf_JUR_Menü',                   '801|1',  801,  'ja', ''),
    ('Organisation Menü',        'Organisationen',     'Prozedur', 'Aufruf_Organisationsmenü',          '901|1',  901,  'ja', ''),
    ('Kalender Menü',            'Kalender',           'Prozedur', 'Aufruf_Kalendermenü',               '951|1',  951,  'ja', ''),
    ('Finanzmenü',               'Finanzen',           'Prozedur', 'Aufruf_Finanzmenü',                 '',       0,    'ja', ''),
    ('Barkasse Menü',            'Finanzen',           'Prozedur', 'Aufruf_Barkasse_Menü',              '701',    701,  'ja', ''),
    ('Datenbankabrechnungsmenü', 'Finanzen',           'Prozedur', 'Aufruf_Datenbankabrechnungsmenü',   '',       0,    'ja', ''),
    ('Führungszeugnis Menü',     'Qualifikationen',    'Prozedur', 'Aufruf_Führungszeugnis_Menü',       '',       0,    'ja', ''),
    ('Qualifikationen Menü',     'Qualifikationen',    'Prozedur', 'Aufruf_Qualifikationen_Menü',       '',       0,    'ja', ''),
    ('QS Menü',                  'Qualitätssicherung', 'Prozedur', 'Aufruf_QS_Menü',                    '',       0,    'ja', ''),
    ('Newsletter Menü',          'Newsletter',         'Prozedur', 'Button_Newsletterliste',            'Nothing', 0,   'ja', 'wie die Schaltfläche im Menüband'),
    ('Druckmenü',                'Berichte',           'Prozedur', 'Aufruf_Druckmenü',                  '',       0,    'ja', ''),
    ('Datenschutzmenü',          'Datenschutz',        'Prozedur', 'Aufruf_Datenschutzmenü',            '',       0,    'ja', ''),
    ('Katalogverwaltung Menü',   'Verwaltung',         'Prozedur', 'Button_Katalogverwaltung',          'Nothing', 0,   'ja', 'wie die Schaltfläche im Menüband'),
    ('Benutzer Menü',            'Verwaltung',         'Prozedur', 'Aufruf_Benutzermenü',               '1',      1,    'ja', ''),
    ('Datenbankmenü',            'Verwaltung',         'Prozedur', 'Aufruf_Datenbankmenue',             '',       0,    'ja', ''),
]


# Werte, die vor den Klicks eines Menüs gesetzt werden (wie eine Auswahl des Benutzers);
# {Jahr} = laufendes Jahr. Finanzkonto: Testkonto 702 (munus_testdaten.sql, Stufe 2)
VORHER = {
    'Finanzmenü': [('Finanzkontenauswahl', '0532013000'), ('Finanzkontenauswahl_lang', '0532013000'), ('Buchungsjahr', '{Jahr}')],
}

# Weitere Aufrufe des Anmeldemenüs: je Testfall die Schaltflächen, die nur dann erscheinen
# (Anmeldungen 7008-7017 aus munus_testdaten.sql, Stufe 2)
ANMELDUNGEN = [
    (7008, 'Warteliste'), (7009, 'Storno'), (7010, 'Anzahlung offen'), (7011, 'Zahlung kurz vor Beginn'),
    (7012, 'Event Überweisung'), (7013, 'Event Barzahlung'), (7014, 'Elternbestätigung angefordert'),
    (7015, 'Mitarbeiter Zahlung offen'), (7016, 'Mitarbeiter minderjährig'), (7017, 'Mitarbeiter Zahlungserinnerung'),
]


def dateiname(*teile):
    s = '_'.join(t for t in teile if t)
    s = re.sub(r'[\\/:*?"<>|.;]', '', s)
    return re.sub(r'\s+', '_', s).strip('_')[:120] + '.png'


def args_of(text, i):
    """text[i] == '(' -> Liste der Argumente als Text."""
    i += 1; tiefe = 0; s = False; cur = ''; out = []
    while i < len(text):
        c = text[i]
        if s:
            cur += c
            if c == '"': s = False
        elif c == '"': s = True; cur += c
        elif c == '(': tiefe += 1; cur += c
        elif c == ')':
            if tiefe == 0: out.append(cur); return out
            tiefe -= 1; cur += c
        elif c == ',' and tiefe == 0: out.append(cur); cur = ''
        else: cur += c
        i += 1
    return out


def wert(arg, id_test):
    a = re.sub(r'\s+', ' ', arg.replace('_\r\n', ' ')).strip()
    if re.fullmatch(r'-?\d+', a): return a
    if re.fullmatch(r'"[^"]*"', a): return a[1:-1]
    if re.fullmatch(r'Me[.!]\w+_ID(\.Value)?', a): return str(id_test)
    return ''


def berichte(text, ausgabeart='0'):
    """Schaltflächen, deren Klick-Ereignis einen Bericht erzeugt (Berichterstellung mit der
    Ausgabeart, 0 = Vorschau, 9 = E-Mail mit PDF ohne Vorschau). Der Testlauf löst das
    Ereignis aus wie ein Klick."""
    code = text.split('CodeBehindForm')[-1] if 'CodeBehindForm' in text else ''
    erg = []
    for m in re.finditer(r'(?m)^Public Sub (\w+)_Click\(\)(.*?)^End Sub', code, re.S):
        körper = m.group(2)
        for b in re.finditer(r'\bBerichterstellung\(', körper):
            a = args_of(körper, b.end() - 1)
            if len(a) >= 6 and a[1].strip() == ausgabeart:
                titel = wert(a[5], 0) or wert(a[4], 0) or m.group(1)
                erg.append((m.group(1), titel))
                break
    return erg


zeilen = []
nr = 0
def neu(*spalten):
    global nr
    nr += 10
    zeilen.append([str(nr)] + [str(x).replace(';', ',') for x in spalten])
    return nr

for formular, bereich, aktion, aufruf, param, id_test, freigabe, bem in MENUES:
    pfad = os.path.join(FORMULARE, formular + '.form.txt')
    text = lesen(pfad)
    b = baum(text)
    if aktion:
        n = nr + 10
        neu(bereich, formular, aktion, aufruf, param, '', '', '', dateiname(f'{n:04d}', bereich, formular), freigabe, bem)
    for tab in suche(b, 'Tab'):
        name = tab[1].get('Name')
        if not name: continue
        seiten = [k for k in tab[2] if k[0] == 'Page'] + \
                 [p for k in tab[2] if k[0] == '' for p in k[2] if p[0] == 'Page']
        for i, s in enumerate(seiten):
            idx = s[1].get('PageIndex', str(i))
            titel = beschriftung(s[1].get('Caption', '') or s[1].get('Name', ''))
            n = nr + 10
            neu(bereich, formular, 'Reiter', '', '', name, idx, '', dateiname(f'{n:04d}', bereich, formular, titel), freigabe,
                'unsichtbar gespeichert' if s[1].get('Visible') == '0' else '')
    for steuerelement, w in VORHER.get(formular, []):
        neu(bereich, formular, 'Wert', '', '', steuerelement, w, '', '', freigabe, 'Auswahl wie ein Benutzer')
    for schaltfläche, titel in berichte(text):
        n = nr + 10
        neu(bereich, formular, 'Klick', schaltfläche + '_Click', '', schaltfläche, '', '', dateiname(f'{n:04d}', bereich, 'Bericht', titel), freigabe, 'Berichtsvorschau')
        neu(bereich, formular, 'Schließen', '', '', 'Berichte', '', '', '', freigabe, '')
    if formular != 'Hauptmenü':
        neu(bereich, formular, 'Schließen', '', '', '', '', '', '', freigabe, '')

# Testfälle des Anmeldemenüs: öffnen, sichtbare Formbriefe anklicken, schließen
text = lesen(os.path.join(FORMULARE, 'Anmeldung Menü.form.txt'))
for persfz, fall in ANMELDUNGEN:
    n = nr + 10
    neu('Anmeldungen', 'Anmeldung Menü', 'Prozedur', 'Aufruf_Anmeldemenü', f'{persfz}|1', '', '', '',
        dateiname(f'{n:04d}', 'Anmeldungen', 'Anmeldung', fall), 'ja', f'Testfall {persfz}: {fall}')
    for schaltfläche, titel in berichte(text):
        n = nr + 10
        neu('Anmeldungen', 'Anmeldung Menü', 'Klick', schaltfläche + '_Click', '', schaltfläche, '', '',
            dateiname(f'{n:04d}', 'Anmeldungen', fall, titel), 'ja', 'Berichtsvorschau')
        neu('Anmeldungen', 'Anmeldung Menü', 'Schließen', '', '', 'Berichte', '', '', '', 'ja', '')
    neu('Anmeldungen', 'Anmeldung Menü', 'Schließen', '', '', '', '', '', '', 'ja', '')

# Stufe 3, Mailversand: in jedem Menü die Schaltflächen "E-Mail mit PDF ohne Vorschau"
# (Ausgabeart 9). Im Testlauf gehen die Mails nur an die Testdomain aus Testlauf.ini
# (Maildomain=); ohne Eintrag wird nichts versendet, die Mail steht nur im Protokoll.
for formular, bereich, aktion, aufruf, param, id_test, freigabe, bem in MENUES:
    if not aktion: continue
    text = lesen(os.path.join(FORMULARE, formular + '.form.txt'))
    mails = berichte(text, '9')
    if not mails: continue
    neu('Aktionen Mailversand', formular, aktion, aufruf, param, '', '', '', '', freigabe, bem)
    for schaltfläche, titel in mails:
        n = nr + 10
        neu('Aktionen Mailversand', formular, 'Klick', schaltfläche + '_Click', '', schaltfläche, '', '',
            dateiname(f'{n:04d}', 'Mailversand', formular, titel), freigabe, 'E-Mail mit PDF (ohne Vorschau)')
        neu('Aktionen Mailversand', formular, 'Schließen', '', '', 'Berichte', '', '', '', freigabe, '')
    neu('Aktionen Mailversand', formular, 'Schließen', '', '', '', '', '', '', freigabe, '')

# Stufe 3: Aktionen aus Szenarien.csv, danach die Schritte für die Handbuchbilder aus Handbuch.csv
# (beide von Hand gepflegt; Spalten wie das Raster ohne Nr und Freigabe, Bild nur als Kurzname)
for quelle in ('Szenarien.csv', 'Handbuch.csv'):
    with open(os.path.join(REPO, 'tools', 'testlauf', quelle), encoding='cp1252') as d:
        for z in list(d)[1:]:
            sp = z.rstrip('\r\n').split(';')
            if len(sp) < 10 or not sp[0]: continue
            bereich, formular, aktion, aufruf, param, st, w, antw, bild, bem = sp[:10]
            n = nr + 10
            neu(bereich, formular, aktion, aufruf, param, st, w, antw, dateiname(f'{n:04d}', bereich, bild) if bild else '', 'ja', bem)

kopf = 'Nr;Bereich;Formular;Aktion;Aufruf;Parameter;Steuerelement;Wert;Antworten;Bild;Freigabe;Bemerkung'
with open(ZIEL, 'w', encoding='cp1252', newline='\r\n') as d:
    d.write(kopf + '\n')
    for z in zeilen:
        d.write(';'.join(z) + '\n')
from collections import Counter
c = Counter(z[3] for z in zeilen)
print(f'{len(zeilen)} Schritte, {sum(1 for z in zeilen if z[9])} Bilder:', dict(c))
