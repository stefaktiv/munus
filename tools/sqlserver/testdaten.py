"""Erzeugt sql-server/daten/munus_testdaten.sql: erfundene Beispieldaten, abgestimmt auf sql/testdaten.sql.
Aufruf (aus dem Repository-Wurzelordner): python3 -I tools/sqlserver/testdaten.py ."""
import sys, os, re
REPO = sys.argv[1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sqldaten, tabdef
from sqldaten import Roh

SQLS = os.path.join(REPO, 'sql-server')
WER = 'Beispieldaten'
HEUTE = Roh('CONVERT(date, GETDATE())')


def tage(n):
    return Roh(f'DATEADD(DAY, {n}, CONVERT(date, GETDATE()))')


def d(s):
    return Roh(f"CAST(N'{s}T00:00:00.000' AS DateTime)")


def r(x):
    return Roh(str(x))



def int_bearbeiter(defs, zeilen):
    """Bearbeiterspalten vom Typ int (*_angelegt_durch, *_geändert_durch, *_online_durch,
    *_importiert_durch, Benutzerspalten der Logtabellen usw.) erhalten die Benutzer-ID 1 (Admin Munus)."""
    for d in defs:
        if re.search(r'_durch$|^Log\w*_Benutzer$', d['name']) and d['typ'].split('(')[0] == 'int':
            for z in zeilen:
                if isinstance(z.get(d['name']), str) and not isinstance(z.get(d['name']), Roh):
                    z[d['name']] = Roh('1')

def block(tab, zeilen, titel):
    defs = [c for c in tabdef.spalten(os.path.join(SQLS, 'tabellen', tab + '.sql')) if c['typ'] != 'timestamp']
    namen = [c['name'] for c in defs]
    sp = [n for n in namen if any(n in z for z in zeilen)]
    for z in zeilen:
        assert not set(z) - set(namen), (tab, set(z) - set(namen))
        for c in defs:   # Pflichtfelder ohne Standardwert müssen gesetzt sein
            if c['notnull'] and not c['default'] and not c['ident']:
                assert c['name'] in z, (tab, c['name'])
    ident = any(c['ident'] for c in defs)
    int_bearbeiter(defs, zeilen)
    return f"-- --- {titel} ({len(zeilen)}) ---\r\n" + sqldaten.inserts(tab, sp, zeilen, ident, defs) + "\r\n"


def angelegt(z, pr):
    z.update({f'{pr}_Anlagedatum': HEUTE, f'{pr}_angelegt_durch': WER, f'{pr}_Letzte_Änderung': HEUTE, f'{pr}_geändert_durch': WER})
    return z


teile = ["﻿/*****************************************************************************\r\n"
         " * Munus - Beispieldaten für die SQL-Server-Datenbank\r\n *\r\n"
         " * Einspielen nach munus_grunddaten.sql, nur in einer Test- oder Neuinstallation.\r\n"
         " * Alle Namen, Adressen und Rufnummern sind erfunden; Mailadressen auf\r\n"
         " * example.org. Die Termine werden beim Einspielen aus dem aktuellen Datum\r\n"
         " * berechnet und liegen in der Zukunft.\r\n *\r\n"
         " * Abgestimmt auf sql/testdaten.sql der Onlinekomponente: Freizeit 1001,\r\n"
         " * Freizeitoption 501 mit Ressourcen 5011-5013, Newsletter 1 und 2,\r\n"
         " * Person 4001 in Gemeinde 5001 (PersGmd 3001, Aufgaben 601/602).\r\n"
         " *****************************************************************************/\r\n"
         "GO\r\n\r\n"
         "USE [Munus]\r\nGO\r\nSET NOCOUNT ON\r\nGO\r\n\r\n"]

# --- Gemeinden -----------------------------------------------------------------
gmd = [
    (5001, 'Beispielgemeinde', 'Musterstadt', 'Freikirche', 'Bezirk Nord'),
    (5002, 'Gemeinde am See', 'Musterhausen', 'Evangelisch-Lutherische Kirche', 'Bezirk Nord'),
    (5003, 'Christusgemeinde', 'Beispieldorf', 'Freie evangelische Gemeinde', 'Bezirk Süd'),
]
teile.append(block('Gemeinden', [angelegt(dict(Gmd_ID=r(i), Gmd_Name=n, Gmd_Ort=o, Gmd_Konfession=k, Gmd_Erwachsenenverband='Musterland',
                                              Gmd_Bezirk=b, Gmd_Homepage='https://www.example.org', Gmd_aktuell=r(1)), 'Gmd')
                                 for i, n, o, k, b in gmd], 'Gemeinden'))

# --- zweiter Benutzer (ohne Entwicklerrecht) ---------------------------------------
# Wie "Admin Munus" (Grunddaten), aber ohne Entwickler, Berechtigungen setzen und
# Katalogverwaltung - zum Testen der normalen Bürosicht.
ben2 = {c['name']: Roh('1') for c in tabdef.spalten(os.path.join(SQLS, 'tabellen', 'Benutzer.sql')) if c['typ'] == 'bit'}
ben2.update(Benutzer_ID=r(2), VER_ID=r(1), Benutzer_Vorname='Mitarbeiter', Benutzer_Nachname='Munus',
            Benutzer_Funktion='Büro', Benutzer_Emailadresse='buero@example.org', Benutzer_Ort='Musterstadt',
            Benutzer_Systemname='BUERO', Benutzer_Computername='RECHNER2', Benutzer_Hinweiston=r(2),
            Benutzer_Kennwort='PBKDF2$100000$300FBC5B0DAF77690FF970A213F3C21D$285613159A8873BD3E6D27117E85C0BFD82234DABF0D296E6CF774FC00AAE8C0',  # Kennwort: munus (PBKDF2)
             Benutzer_inaktiv=r(0), Benutzer_Newsletter=r(0), Benutzer_Geburtstagsmail=r(0),
            Benutzer_Entwickler=r(0), Benutzer_Berechtigungen_setzen=r(0), Benutzer_Katalogverwaltung=r(0),
            Benutzer_Programmpfad='C:\\Munus\\', Benutzer_Speicherpfad='C:\\Munus\\Dokumente\\')
teile.append(block('Benutzer', [angelegt(ben2, 'Benutzer')], 'Benutzer'))

# --- Personen --------------------------------------------------------------------
# ID, Nachname, Vorname, Geburtsdatum, Geschlecht (Kat 23), Adresse, Telefon, Mail
# Pers_Status ist der Datenschutzstatus (1 = normal, 300 = anonymisiert): alle Personen 1,
# sonst lassen sie sich nicht aufrufen.
pers = [
    (4001, 'Beispiel', 'Robin', '1990-05-12', 30, 6001, '987654', 'robin.beispiel'),
    (4002, 'Beispiel', 'Alex', '1985-03-03', 30, 6003, '555123', 'alex.beispiel'),
    (4003, 'Muster', 'Erika', '1980-07-21', 20, 6002, '246810', 'erika.muster'),
    (4004, 'Muster', 'Max', '1979-11-02', 10, 6002, None, 'max.muster'),
    (4005, 'Muster', 'Lena', '2014-04-15', 20, 6002, None, None),
    (4006, 'Muster', 'Paul', '2016-08-30', 10, 6002, None, None),
    (4007, 'Probe', 'Mia', '2013-01-09', 20, 6004, '112233', 'familie.probe'),
    (4008, 'Test', 'Jonas', '2015-06-18', 10, 6005, '445566', 'familie.test'),
    (4009, 'Vorlage', 'Sara', '2000-02-02', 20, 6006, '778899', 'sara.vorlage'),
    (4010, 'Fiktiv', 'Tim', '2004-09-09', 10, 6006, None, 'tim.fiktiv'),
]
teile.append(block('Personen', [angelegt(dict(Pers_ID=r(i), Pers_Nachname=n, Pers_Vorname=v, Pers_Geburtsdatum=d(g),
                                              Pers_Geburtsland=r(0), Pers_Geschlecht=r(s), Pers_Religion=r(1), Pers_Status=r(1)), 'Pers')
                                 for i, n, v, g, s, *_ in pers], 'Personen'))

orte = {'77777': ('Musterstadt', '08999001'), '77778': ('Musterhausen', '08999002'),
        '77779': ('Beispieldorf', '08999003'), '77780': ('Testingen', '08999004')}
adr = [(6001, 'Kirchweg', 3, None, '77777'), (6002, 'Am Seeufer', 12, None, '77778'), (6003, 'Lindenallee', 5, 'b', '77779'),
       (6004, 'Bahnhofstraße', 1, None, '77780'), (6005, 'Gartenweg', 8, None, '77777'), (6006, 'Ringstraße', 20, None, '77778')]
teile.append(block('Adressen', [angelegt(dict(Adr_ID=r(i), Adr_Straße=s, Adr_Nr_von=r(n), Adr_Buchstabe=b, Adr_PLZ=p,
                                              Adr_Ort=orte[p][0], Adr_Land='Deutschland', Adr_aktuell=r(1),
                                              Adr_Bundesland_Schlüssel='08', Adr_Bundesland_Klartext='Baden-Württemberg',
                                              Adr_Kreis_Schlüssel='08999', Adr_Kreis_Klartext='Musterkreis',
                                              Adr_Gemeinde_Schlüssel=orte[p][1], Adr_Gemeinde_Klartext=orte[p][0],
                                              Adr_Quelle=WER), 'Adr')
                                 for i, s, n, b, p in adr], 'Adressen'))
teile.append(block('PersAdr', [angelegt(dict(PersAdr_ID=r(k), Pers_ID=r(p[0]), Adr_ID=r(p[5]), PersAdr_Quelle=WER), 'PersAdr')
                               for k, p in enumerate(pers, 1)], 'Personen - Adressen'))

tel = [p for p in pers if p[6]]
teile.append(block('Rufnummern', [angelegt(dict(Tel_ID=r(k), Tel_Landesvorwahl='0049', Tel_Vorwahl='0777', Tel_Rufnummer=p[6],
                                                Tel_Privat=r(1), Tel_Aktuell=r(1)), 'Tel') for k, p in enumerate(tel, 1)], 'Rufnummern'))
teile.append(block('PersTel', [angelegt(dict(PersTel_ID=r(k), Pers_ID=r(p[0]), Tel_ID=r(k), PersTel_Quelle=WER), 'PersTel')
                               for k, p in enumerate(tel, 1)], 'Personen - Rufnummern'))

mail = [p for p in pers if p[7]]
teile.append(block('Emailadressen', [angelegt(dict(Email_ID=r(k), Email_Adresse=p[7] + '@example.org', Email_Privat=r(1),
                                                   Email_Aktuell=r(1)), 'Email') for k, p in enumerate(mail, 1)], 'E-Mail-Adressen'))
teile.append(block('PersEmail', [angelegt(dict(PersEmail_ID=r(k), Pers_ID=r(p[0]), Email_ID=r(k), PersEmail_Quelle=WER), 'PersEmail')
                                 for k, p in enumerate(mail, 1)], 'Personen - E-Mail-Adressen'))
# Kinder erreichbar über die Eltern: Mail der Mutter auch bei Lena und Paul
teile[-1] = teile[-1]  # (bewusst keine weiteren Verknüpfungen)

# Zweiter Verband (Erwachsenenverband); der erste steht in den Grunddaten
teile.append(block('Verbände', [angelegt(dict(VER_ID=r(2), VER_Name='Mustererwachsenenverband', VER_Kürzel='MEV',
                                              VER_Homepage='https://www.example.org', VER_Art=r(20), VER_Zentralaustausch=r(1)), 'VER')],
                   'Verbände'))

teile.append(block('PersVER', [
    dict(PersVER_ID=r(1), VER_ID=r(1), Pers_ID=r(4002), PersVER_Arbeitsbereich='Jugend', PersVER_Funktion='Leiter',
         PersVER_Vorstand=r(1), PersVER_aktuell=r(1), PersVER_aktuell_seit=d('2021-01-01'),
         PersVER_Anlagedatum=HEUTE, PersVER_angelegt_durch=WER),
    dict(PersVER_ID=r(2), VER_ID=r(1), Pers_ID=r(4009), PersVER_Arbeitsbereich='Kinder', PersVER_Funktion='Mitglied',
         PersVER_aktuell=r(1), PersVER_aktuell_seit=d('2023-01-01'), PersVER_Anlagedatum=HEUTE, PersVER_angelegt_durch=WER),
    dict(PersVER_ID=r(3), VER_ID=r(1), Pers_ID=r(4001), PersVER_Arbeitsbereich='Gesamtverband', PersVER_Funktion='Jugendpastor',
         PersVER_Vorstand=r(1), PersVER_Hauptamtlich=r(1), PersVER_Hauptamtlich_Stundenzahl=r(20), PersVER_aktuell=r(1),
         PersVER_aktuell_seit=d('2020-09-01'), PersVER_Anlagedatum=HEUTE, PersVER_angelegt_durch=WER),
    dict(PersVER_ID=r(4), VER_ID=r(2), Pers_ID=r(4003), PersVER_Arbeitsbereich='Gemeindeentwicklung', PersVER_Funktion='Stellvertreter',
         PersVER_Vorstand=r(1), PersVER_gewählt=r(1), PersVER_letzte_Wahl=d('2024-03-01'), PersVER_aktuell=r(1),
         PersVER_aktuell_seit=d('2024-03-01'), PersVER_Anlagedatum=HEUTE, PersVER_angelegt_durch=WER),
    ], 'Mitarbeit in Verbänden (Vorstand, ehrenamtlich, hauptamtlich)'))

# --- Gemeindemitarbeiter -----------------------------------------------------------
pg = [(3001, 4001, 5001, dict(PersGmd_Mitarbeiter=r(1), PersGmd_Jugendarbeit=r(1), PersGmd_Musik=r(1),
                               PersGmd_Link_ZC='BEISPIELZUGANGSCODE1234567890', PersGmd_Link_letzte_Abfrage=HEUTE,
                               PersGmd_Link_letzte_Abfrage_durch=WER)),
      (3002, 4002, 5003, dict(PersGmd_Hauptamtlicher=r(1), PersGmd_Pastor=r(1))),
      (3003, 4003, 5002, dict(PersGmd_Mitarbeiter=r(1), PersGmd_Kinderarbeit=r(1))),
      (3004, 4009, 5001, dict(PersGmd_Mitarbeiter=r(1), PersGmd_Musik=r(1)))]
teile.append(block('PersGmd', [angelegt(dict(PersGmd_ID=r(i), Pers_ID=r(p), Gmd_ID=r(g), PersGmd_Mitglied=r(1),
                                             PersGmd_Mitglied_seit=d('2015-01-01'), PersGmd_Quelle=WER, **x), 'PersGmd')
                               for i, p, g, x in pg], 'Personen in Gemeinden'))
# Art (Kat 35): 10 ehrenamtlich, 20 hauptamtlich; Funktion (Kat 36): 10100 Kinderarbeit, 10400 Jugendarbeit, 30100 Pastor, 50100 Musik
pgma = [(601, 3001, 10, 10400, '2020-09-01'), (602, 3001, 10, 50100, '2022-01-01'), (603, 3003, 10, 10100, '2019-03-01'),
        (604, 3004, 10, 50100, '2023-05-01'), (605, 3002, 20, 30100, '2018-08-01')]
teile.append(block('PersGmd_Mitarbeiter', [angelegt(dict(PGMA_ID=r(i), PersGmd_ID=r(p), PGMA_Art=r(a), PGMA_Funktion=r(f),
                                                         PGMA_Beginn=Roh(f"CAST(N'{b}' AS Date)")), 'PGMA')
                                           for i, p, a, f, b in pgma], 'Aufgaben der Gemeindemitarbeiter'))

# --- Freizeiten ------------------------------------------------------------------
fz_basis = dict(VER_ID=r(1), BUK_ID_Einnahmen=r(3), BUK_ID_Ausgaben=r(13), FZ_Land='Deutschland', FZ_Status=r(1),
                FZ_Bestätigungsart=r(203), FZ_online=r(1), FZ_online_am=HEUTE, FZ_online_durch=WER,
                FZ_online_Mail_VER=r(1), FZ_online_Mail_TN=r(1), FZ_online_Einzelanmeldung=r(1))
fz = [
    dict(FZ_ID=r(1001), FZ_Gruppen=r(1), FZ_weitere_Veranstalter=r(1), FZ_separates_Konto=r(1), FZ_Art=r(1000), FZ_Titel='Sommerfreizeit am See', FZ_Titel_Geschlecht='die', FZ_Ort='Musterhausen',
         FZ_Abfahrtsort='Musterstadt', FZ_Alter_min=r(10), FZ_Alter_max=r(14), FZ_Altersgruppe='10 bis 14 Jahre',
         FZ_Beginn=tage(90), FZ_Ende=tage(97), FZ_Anmeldeschluss=tage(60), FZ_Preis=r(290), FZ_Anzahlung=r(50),
         FZ_Mitarbeiterpreis=r(150), FZ_Frühbucherrabatt=r(1), FZ_Frühbucherrabatt_Datum=tage(30), FZ_Frühbucherrabatt_Preis=r(260),
         FZ_TN_max=r(40), FZ_TN_min=r(15), FZ_TN_Geschlecht_egal=r(1), FZ_Leitung='Alex Beispiel',
         FZ_Beschreibung='Eine Woche Zeltlager mit Spielen, Baden, Lagerfeuer und Andachten.',
         FZ_online_Status_Person=r(1), FZ_online_Gruppe=r(1), FZ_online_Gruppenanmeldung=r(1),
         FZ_online_Optionsfeld_1=r(1), FZ_online_Optionsfeld_1_Beschr='Ich bin Vegetarier',
         FZ_online_MA_ZC='BEISPIELCODE1234', FZ_online_MA_Code='MUSTER23', FZ_Logo=r(2), FZ_Profil=r(20), FZ_Schwimmbadbesuch=r(1)),
    dict(FZ_ID=r(1002), FZ_Art=r(2000), FZ_Titel='Jungschartag', FZ_Titel_Geschlecht='der', FZ_Ort='Beispieldorf',
         FZ_Alter_min=r(8), FZ_Alter_max=r(12), FZ_Beginn=tage(45), FZ_Ende=tage(45), FZ_Anmeldeschluss=tage(35),
         FZ_Preis=r(15), FZ_TN_max=r(60), FZ_TN_Geschlecht_egal=r(1), FZ_Leitung='Sara Vorlage',
         FZ_Beschreibung='Ein Tag mit Geländespiel, Basteln und Grillen.', FZ_Logo=r(3), FZ_Profil=r(20)),
    dict(FZ_ID=r(1003), FZ_Art=r(3000), FZ_Titel='Grundkurs Mitarbeiter', FZ_Titel_Geschlecht='der', FZ_Ort='Musterstadt',
         FZ_Alter_min=r(15), FZ_Beginn=tage(120), FZ_Ende=tage(122), FZ_Anmeldeschluss=tage(100), FZ_Preis=r(80),
         FZ_TN_max=r(20), FZ_TN_Geschlecht_egal=r(1), FZ_Leitung='Alex Beispiel', QF_Art=r(1010),
         FZ_Beschreibung='Wochenendschulung für neue Mitarbeiter in Kinder- und Jugendarbeit.',
         FZ_Führungszeugnis_erforderlich=r(0), FZ_Logo=r(5), FZ_Profil=r(20)),
]
teile.append(block('Freizeiten', [angelegt({**fz_basis, **f}, 'FZ') for f in fz], 'Freizeiten'))
teile.append(block('Freizeitoptionen', [angelegt(dict(FZO_ID=r(501), FZ_ID=r(1001), FZO_Titel='T-Shirt-Größe',
                    FZO_Beschreibung='Jeder Teilnehmer erhält ein Freizeit-T-Shirt.',
                    FZO_Anzahl_pro_Person=r(1), FZO_Online=r(1), FZO_Anzahl_Felder_online=r(1),
                    FZO_oberste_Auswahl_als_Standard=r(1), FZO_aktuell=r(1)), 'FZO')], 'Freizeitoptionen'))
teile.append(block('Ressourcen', [angelegt(dict(Res_ID=r(i), FZO_ID=r(501), FZ_ID=r(1001), Res_Sortierung=r(k), Res_Zielgruppe=r(7),
                                                Res_Kategorie=r(200), Res_Titel=t, Res_Geschlecht_egal=r(1), Res_aktuell=r(1)), 'Res')
                                  for k, (i, t) in enumerate([(5011, 'Größe S'), (5012, 'Größe M'), (5013, 'Größe L')], 1)],
                   'Auswahlmöglichkeiten (Ressourcen)'))

# --- Anmeldungen -------------------------------------------------------------------
# PersFZ_ID, Person, Freizeit, Status (100 TN, 300 MA), Leitung, Küche, Größe, Tage vor heute
anm = [(7001, 4005, 1001, 100, 0, 0, 5011, 20), (7002, 4006, 1001, 100, 0, 0, 5011, 20),
       (7003, 4007, 1001, 100, 0, 0, 5012, 12), (7004, 4008, 1001, 100, 0, 0, 5012, 5),
       (7005, 4002, 1001, 300, 1, 0, 5013, 30), (7006, 4009, 1001, 300, 0, 1, 5012, 25),
       (7007, 4010, 1003, 100, 0, 0, None, 3)]
teile.append(block('PersFZ', [angelegt(dict(PersFZ_ID=r(i), Pers_ID=r(p), FZ_ID=r(f), PersFZ_Status_Person=r(s),
                                            PersFZ_Freizeitleiter=r(l), PersFZ_Küche=r(k), PersFZ_Anmeldedatum=tage(-t),
                                            PersFZ_Quelle=WER, PersFZ_Optionsfeld_1_Titel='Ich bin Vegetarier' if f == 1001 else None,
                                            PersFZ_Optionsfeld_1_Inhalt=('Ja' if i == 7003 else 'Nein') if f == 1001 else None), 'PersFZ')
                              for i, p, f, s, l, k, res, t in anm], 'Anmeldungen'))
teile.append(block('PersFZRes', [angelegt(dict(PersFZRes_ID=r(k), Res_ID=r(res), PersFZ_ID=r(i)), 'PersFZRes')
                                 for k, (i, p, f, s, l, kü, res, t) in enumerate([a for a in anm if a[6]], 1)], 'Gewählte T-Shirt-Größen'))

# --- Buchungen ---------------------------------------------------------------------
# BUA 51 Teilnehmergebühren (Forderung), 54 Mitarbeitergebühren, 11 Zahlung Teilnehmergebühren, 101 Ausgabe, 1 Einnahme
bu, n = [], 0
def buchung(bua, betrag, text, fz, persfz=None, pers=None, tag=0):
    global n
    n += 1
    bu.append(angelegt(dict(BU_ID=r(n), BUA_ID=r(bua), FZ_ID=r(fz), PersFZ_ID=r(persfz) if persfz else None,
                            Pers_ID=r(pers) if pers else None, BU_Datum=tage(-tag), BU_Betrag=r(betrag), BU_Text=text), 'BU'))
for i, p, f, s, *_ in anm:
    if f != 1001: continue
    if s == 100:
        buchung(51, 290, 'Teilnehmergebühr Sommerfreizeit', 1001, i, p, 20)
    else:
        buchung(54, 150, 'Mitarbeitergebühr Sommerfreizeit', 1001, i, p, 20)
buchung(11, 290, 'Überweisung Familie Muster (Lena)', 1001, 7001, 4005, 15)
buchung(11, 290, 'Überweisung Familie Muster (Paul)', 1001, 7002, 4006, 15)
buchung(11, 50, 'Anzahlung Mia Probe', 1001, 7003, 4007, 8)
buchung(11, 150, 'Überweisung Alex Beispiel', 1001, 7005, 4002, 10)
buchung(101, -2400, 'Miete Zeltplatz', 1001, tag=40)
buchung(101, -350, 'Lebensmittel Vorbestellung', 1001, tag=7)
buchung(1, 500, 'Zuschuss Kreisjugendring', 1001, tag=14)
teile.append(block('Buchungen', bu, 'Buchungen zur Sommerfreizeit'))

teile.append(block('Newsletter', [angelegt(dict(NL_ID=r(1), VER_ID=r(1), NL_Titel='Freizeitinfo', NL_aktuell=r(1),
                                                NL_Beschreibung='Informationen zu neuen Freizeiten und Veranstaltungen.'), 'NL'),
                                  angelegt(dict(NL_ID=r(2), VER_ID=r(1), NL_Titel='Mitarbeiter', NL_aktuell=r(1),
                                                NL_Beschreibung='Neuigkeiten für ehrenamtliche Mitarbeiter.'), 'NL')], 'Newsletter'))

# ======================================================================================
# Stufe 2 des Testlaufs (tools/testlauf): Daten für alle Menüs und für die Schaltflächen,
# die nur in bestimmten Fällen erscheinen (Warteliste, Storno, offene Beträge, Events,
# Elternbestätigung, Mitarbeiter). Eigene ID-Bereiche, damit sie sich in bestehende
# Datenbanken nachtragen lassen (daten/munus_testdaten_stufe2.sql).
# ======================================================================================
stufe2_beginn = len(teile)

# --- weitere Person (minderjähriger Mitarbeiter) ------------------------------------
teile.append(block('Personen', [angelegt(dict(Pers_ID=r(4011), Pers_Nachname='Muster', Pers_Vorname='Noah',
                                              Pers_Geburtsdatum=d('2010-05-05'), Pers_Geburtsland=r(0), Pers_Geschlecht=r(10),
                                              Pers_Religion=r(1), Pers_Status=r(1)), 'Pers')], 'Personen (Stufe 2)'))
teile.append(block('PersAdr', [angelegt(dict(PersAdr_ID=r(1011), Pers_ID=r(4011), Adr_ID=r(6002), PersAdr_Quelle=WER), 'PersAdr')],
                   'Personen - Adressen (Stufe 2)'))

# --- E-Mail-Adressen der Kinder (Anmeldungen 7001, 7002, 7010, 7011, 7016), damit der
# Testlauf auch deren Formbriefe per E-Mail verschickt (eigener ID-Bereich 9101 ff.)
mail2 = [(9101, 4005, 'lena.muster'), (9102, 4006, 'paul.muster'), (9103, 4011, 'noah.muster')]
teile.append(block('Emailadressen', [angelegt(dict(Email_ID=r(i), Email_Adresse=a + '@example.org', Email_Privat=r(1),
                                                   Email_Aktuell=r(1)), 'Email') for i, _, a in mail2], 'E-Mail-Adressen (Stufe 2)'))
teile.append(block('PersEmail', [angelegt(dict(PersEmail_ID=r(i), Pers_ID=r(pe), Email_ID=r(i), PersEmail_Quelle=WER), 'PersEmail')
                                 for i, pe, _ in mail2], 'Personen - E-Mail-Adressen (Stufe 2)'))

# --- Anschrift des Verbands in den Datenbankeinstellungen (Absenderzeile der Briefe,
# Berichtsköpfe); wie DE_VER_Straße/DE_VER_Ort der Grunddaten, Verknüpfung über PersAdr.DE_ID
teile.append(block('Adressen', [angelegt(dict(Adr_ID=r(6007), Adr_Straße='Musterstraße', Adr_Nr_von=r(7), Adr_Buchstabe='a', Adr_PLZ='77777',
                                              Adr_Ort='Musterstadt', Adr_Land='Deutschland', Adr_aktuell=r(1),
                                              Adr_Bundesland_Schlüssel='08', Adr_Bundesland_Klartext='Baden-Württemberg',
                                              Adr_Kreis_Schlüssel='08999', Adr_Kreis_Klartext='Musterkreis',
                                              Adr_Gemeinde_Schlüssel='08999001', Adr_Gemeinde_Klartext='Musterstadt',
                                              Adr_Quelle=WER), 'Adr')], 'Adressen (Stufe 2)'))
teile.append(block('PersAdr', [angelegt(dict(PersAdr_ID=r(1012), DE_ID=r(1), Adr_ID=r(6007), PersAdr_Quelle=WER), 'PersAdr')],
                   'Datenbankeinstellungen - Adresse (Stufe 2)'))

# --- weitere Freizeiten: kurz vor Beginn, Event mit Barzahlung -------------------------
fz2 = [
    dict(FZ_ID=r(1004), FZ_Art=r(1000), FZ_Titel='Herbstfreizeit', FZ_Titel_Geschlecht='die', FZ_Ort='Beispieldorf',
         FZ_Alter_min=r(8), FZ_Alter_max=r(17), FZ_Beginn=tage(40), FZ_Ende=tage(45), FZ_Anmeldeschluss=tage(20),
         FZ_Preis=r(190), FZ_Anzahlung=r(50), FZ_Mitarbeiterpreis=r(90), FZ_TN_max=r(30), FZ_TN_Geschlecht_egal=r(1),
         FZ_Leitung='Sara Vorlage', FZ_Beschreibung='Fünf Tage im Freizeitheim mit Werkstätten und Ausflügen.', FZ_Logo=r(2), FZ_Profil=r(20)),
    dict(FZ_ID=r(1005), FZ_Art=r(1000), FZ_Titel='Wochenendfreizeit', FZ_Titel_Geschlecht='die', FZ_Ort='Testingen',
         FZ_Alter_min=r(8), FZ_Alter_max=r(17), FZ_Beginn=tage(10), FZ_Ende=tage(12), FZ_Anmeldeschluss=tage(3),
         FZ_Preis=r(120), FZ_Anzahlung=r(30), FZ_Mitarbeiterpreis=r(60), FZ_TN_max=r(25), FZ_TN_Geschlecht_egal=r(1),
         FZ_Leitung='Alex Beispiel', FZ_Beschreibung='Ein Wochenende im Zeltlager.', FZ_Logo=r(2), FZ_Profil=r(20)),
    dict(FZ_ID=r(1006), FZ_Art=r(2000), FZ_Titel='Familientag', FZ_Titel_Geschlecht='der', FZ_Ort='Musterstadt',
         FZ_Beginn=tage(30), FZ_Ende=tage(30), FZ_Anmeldeschluss=tage(25), FZ_Preis=r(10), FZ_TN_max=r(100),
         FZ_TN_Geschlecht_egal=r(1), FZ_Leitung='Erika Muster', FZ_Bestätigungsart=r(209),
         FZ_Beschreibung='Ein Tag für die ganze Familie, Bezahlung vor Ort.', FZ_Logo=r(3), FZ_Profil=r(20)),
]
teile.append(block('Freizeiten', [angelegt({**fz_basis, **f}, 'FZ') for f in fz2], 'Freizeiten (Stufe 2)'))

# --- Anmeldungen für alle Formbriefe -----------------------------------------------------
# PersFZ_ID, Person, Freizeit, Status, Zusatzangaben, Zweck
anm2 = [
    (7008, 4007, 1001, 100, dict(PersFZ_Warteliste=r(1)), 'Warteliste'),
    (7009, 4008, 1001, 100, dict(PersFZ_Stornierung=r(1), PersFZ_Stornierung_am=tage(-2), PersFZ_Absage_Grund='Krankheit'), 'Storno mit offenen Stornokosten'),
    (7010, 4005, 1004, 100, {}, 'Anzahlung und Zahlungserinnerung offen'),
    (7011, 4006, 1005, 100, {}, 'Zahlungsaufforderung kurz vor Beginn'),
    (7012, 4007, 1002, 100, {}, 'Event mit Überweisung, minderjährig'),
    (7013, 4008, 1006, 100, {}, 'Event mit Barzahlung'),
    (7014, 4007, 1004, 100, dict(PersFZ_Elternbestätigung_angefordert_am=tage(-5)), 'Elternbestätigung angefordert, nicht zurück'),
    (7015, 4010, 1005, 300, {}, 'Mitarbeiter mit offener Zahlung kurz vor Beginn'),
    (7016, 4011, 1001, 300, dict(PersFZ_Elternbestätigung_angefordert_am=tage(-3)), 'minderjähriger Mitarbeiter'),
    (7017, 4009, 1004, 300, dict(PersFZ_Freizeitleiter=r(1)), 'Mitarbeiter mit offener Zahlung, Freizeitleiterin'),
]
teile.append(block('PersFZ', [angelegt(dict(PersFZ_ID=r(i), Pers_ID=r(p), FZ_ID=r(f), PersFZ_Status_Person=r(s),
                                            PersFZ_Anmeldedatum=tage(-10), PersFZ_Quelle=WER, PersFZ_Hinweistext='Testfall: ' + zweck, **x), 'PersFZ')
                              for i, p, f, s, x, zweck in anm2], 'Anmeldungen (Stufe 2)'))
bu2, n2 = [], 100
def buchung2(bua, betrag, text, fz, persfz, pers, tag):
    global n2
    n2 += 1
    bu2.append(angelegt(dict(BU_ID=r(n2), BUA_ID=r(bua), FZ_ID=r(fz), PersFZ_ID=r(persfz), Pers_ID=r(pers),
                             BU_Datum=tage(-tag), BU_Betrag=r(betrag), BU_Text=text), 'BU'))
preis = {1001: (290, 150), 1002: (15, 0), 1004: (190, 90), 1005: (120, 60), 1006: (10, 0)}
for i, p, f, s, x, zweck in anm2:
    betrag = preis[f][0 if s < 300 else 1]
    if betrag: buchung2(51 if s < 300 else 54, betrag, ('Teilnehmergebühr' if s < 300 else 'Mitarbeitergebühr'), f, i, p, 10)
buchung2(53, 50, 'Stornogebühr', 1001, 7009, 4008, 2)
buchung2(11, 190, 'Überweisung Elternbestätigung-Testfall', 1004, 7014, 4007, 4)
buchung2(11, 150, 'Überweisung Mitarbeitergebühr', 1001, 7016, 4011, 4)
teile.append(block('Buchungen', bu2, 'Buchungen (Stufe 2)'))

# --- Jugendringe ---------------------------------------------------------------------
teile.append(block('Jugendringe', [
    angelegt(dict(JUR_ID=r(801), JUR_Art='Kreisjugendring', JUR_Ort='Musterkreis', JUR_Bezirk='Nord',
                  JUR_Homepage='https://www.example.org', JUR_aktuell=r(1)), 'JUR'),
    angelegt(dict(JUR_ID=r(802), JUR_Art='Stadtjugendring', JUR_Ort='Musterstadt', JUR_Bezirk='Süd',
                  JUR_Homepage='https://www.example.org', JUR_aktuell=r(1)), 'JUR')], 'Jugendringe'))
teile.append(block('PersJUR', [angelegt(dict(PersJUR_ID=r(801), Pers_ID=r(4002), JUR_ID=r(801), PersJUR_Funktion='Delegierter',
                                             PersJUR_VER_Vertreter=r(1), PersJUR_aktuell=r(1), PersJUR_Vertreter_seit=d('2023-01-01')), 'PersJUR')],
                   'Personen in Jugendringen'))
teile.append(block('GmdJUR', [angelegt(dict(GmdJUR_ID=r(801), JUR_ID=r(801), Gmd_ID=r(5001), GmdJUR_ist_Mitglied=r(1),
                                            GmdJUR_ist_Mitglied_seit=d('2018-01-01')), 'GmdJUR')], 'Gemeinden in Jugendringen'))

# --- Organisationen --------------------------------------------------------------------
teile.append(block('Organisationen', [
    angelegt(dict(Org_ID=r(901), Org_Name='Musterstiftung', Org_Rechtsform=r(3), Org_Art=r(1),
                  Org_Homepage='https://www.example.org', Org_aktuell=r(1)), 'Org'),
    angelegt(dict(Org_ID=r(902), Org_Name='Beispiel-Busreisen', Org_Rechtsform=r(1), Org_Art=r(1),
                  Org_Homepage='https://www.example.org', Org_aktuell=r(1)), 'Org')], 'Organisationen'))
teile.append(block('OrgVerknüpfung', [angelegt(dict(OrgVer_ID=r(901), Org_ID=r(901), Pers_ID=r(4003), OrgVer_Art=r(3),
                                                    OrgVer_aktuell=r(1)), 'OrgVer')], 'Personen in Organisationen'))

# --- Kalender -------------------------------------------------------------------------
teile.append(block('Kalender', [
    angelegt(dict(Kal_ID=r(951), Kal_UID='munus-test-951@example.org', Kal_Titel='Mitarbeitertreffen', Kal_Typ=r(50), Kal_Ort='Gemeindehaus Musterstadt',
                  Kal_Beginn_Datum=tage(20), Kal_Beginn_Zeit=Roh("CAST(N'19:00' AS time)"), Kal_Ende_Datum=tage(20),
                  Kal_Ende_Zeit=Roh("CAST(N'21:00' AS time)"), Kal_Beschreibung='Planung der Herbstfreizeit.', Kal_aktuell=r(1)), 'Kal'),
    angelegt(dict(Kal_ID=r(952), Kal_UID='munus-test-952@example.org', Kal_Titel='Vorstandssitzung', Kal_Typ=r(50),
                  Kal_Beginn_Datum=tage(35), Kal_Ende_Datum=tage(35), Kal_Ganzer_Tag=r(1), Kal_aktuell=r(1)), 'Kal'),
    # Serien (Katalog 46): wöchentlich montags und donnerstags (Wochentage 2 + 16), jährlich am selben Tag
    angelegt(dict(Kal_ID=r(953), Kal_UID='munus-test-953@example.org', Kal_Titel='Gruppenstunde', Kal_Typ=r(50), Kal_Ort='Jugendraum',
                  Kal_Beginn_Datum=tage(-14), Kal_Beginn_Zeit=Roh("CAST(N'17:00' AS time)"), Kal_Ende_Datum=tage(-14),
                  Kal_Ende_Zeit=Roh("CAST(N'18:30' AS time)"), Kal_Serie=r(1), Kal_Serienmuster=r(20), Kal_Serienmuster_Anzahl=r(1),
                  Kal_Serienmuster_Tage=r(18), Kal_Serienende_Datum=tage(56), Kal_aktuell=r(1)), 'Kal'),
    angelegt(dict(Kal_ID=r(954), Kal_UID='munus-test-954@example.org', Kal_Titel='Jahresfest', Kal_Typ=r(60),
                  Kal_Beginn_Datum=tage(-355), Kal_Ende_Datum=tage(-355), Kal_Ganzer_Tag=r(1), Kal_Serie=r(1), Kal_Serienmuster=r(40),
                  Kal_Serienmuster_Anzahl=r(1), Kal_aktuell=r(1)), 'Kal')], 'Kalender'))   # Tag und Monat leer: wie Beginn
teile.append(block('KalVerknüpfung', [angelegt(dict(KalPers_ID=r(951), VER_ID=r(1), Kal_ID=r(951), KalVer_inaktuell=r(0)), 'KalVer'),
                                      angelegt(dict(KalPers_ID=r(952), VER_ID=r(1), Kal_ID=r(952), KalVer_inaktuell=r(0)), 'KalVer'),
                                      angelegt(dict(KalPers_ID=r(953), Pers_ID=r(4001), Kal_ID=r(951), KalVer_inaktuell=r(0)), 'KalVer'),
                                      angelegt(dict(KalPers_ID=r(954), Pers_ID=r(4001), Kal_ID=r(953), KalVer_inaktuell=r(0)), 'KalVer')],
                   'Kalender - Verknüpfungen'))

# --- Konten, Umsätze ------------------------------------------------------------------
# Beispiel-IBAN aus der Dokumentation des IBAN-Formats (kein echtes Konto)
teile.append(block('Konten', [
    angelegt(dict(Kto_ID=r(701), Kto_Inhaber='Musterjugendverband e.V.', Kto_Bank='Barkasse', Kto_Barkonto=r(1), Kto_aktuell=r(1),
                  Kto_Zusatz='Barkasse der Geschäftsstelle'), 'Kto'),
    angelegt(dict(Kto_ID=r(702), Kto_Inhaber='Musterjugendverband e.V.', Kto_Nr='0532013000', Kto_BLZ='37040044',
                  Kto_IBAN='DE89370400440532013000', Kto_Bank='Beispielbank', Kto_Bank_Ort='Musterstadt',
                  Kto_Onlinebanking=r(1), Kto_aktuell=r(1)), 'Kto'),
    angelegt(dict(Kto_ID=r(703), Kto_Inhaber='Max Muster', Kto_Nr='0000123456', Kto_BLZ='37040044',
                  Kto_IBAN='DE64370400440000123456', Kto_Bank='Beispielbank', Kto_Bank_Ort='Musterstadt', Kto_aktuell=r(1)), 'Kto')],
    'Konten'))
teile.append(block('PersKto', [angelegt(dict(PersKto_ID=r(701), VER_ID=r(1), Kto_ID=r(701)), 'PersKto'),
                               angelegt(dict(PersKto_ID=r(702), VER_ID=r(1), Kto_ID=r(702)), 'PersKto'),
                               angelegt(dict(PersKto_ID=r(703), Pers_ID=r(4004), Kto_ID=r(703)), 'PersKto'),
                               # Konto des Verbands in den Datenbankeinstellungen (Überweisungsdaten, QR-Code)
                               angelegt(dict(PersKto_ID=r(704), DE_ID=r(1), Kto_ID=r(702)), 'PersKto')], 'Konten - Verknüpfungen'))
ums = [(7101, 290, 'Max Muster', 'Sommerfreizeit Lena Muster', 15), (7102, 50, 'Familie Probe', 'Anzahlung Mia Probe', 8),
       (7103, -2400, 'Zeltplatz Beispielsee', 'Miete Zeltplatz', 40)]
teile.append(block('Umsätze', [dict(Ums_ID=r(i), Ums_ID_extern=r(i), Kto_ID=r(702), Ums_Kontonummer='0532013000', Ums_BLZ='37040044',
                                    Ums_Betrag=r(b), Ums_Währung='EUR', Ums_Buchungsdatum=tage(-t), Ums_Auftraggeber=a,
                                    Ums_Verwendungszweck=v, Ums_letzte_Änderung=HEUTE) for i, b, a, v, t in ums], 'Umsätze'))

# --- Online-Anmeldung zum Einlesen (Import Menü) --------------------------------------
teile.append(block('XML', [angelegt(dict(ID=r(901), XML_ID=r(901), XML_Freizeit=r(1001), XML_FZ_ID=r(1001), XML_Status_Person=r(100),
                                         XML_Nachname='Neu', XML_Vorname='Kim', XML_Geburtstag=d('2012-03-04'), XML_Geschlecht=r(20),
                                         XML_Straße='Gartenweg', XML_Nr_von=r(9), XML_PLZ='77777', XML_Ort='Musterstadt',
                                         XML_Emailadresse='kim.neu@example.org', XML_Tel_Landesvorwahl='0049', XML_Tel_Vorwahl='0777',
                                         XML_Telefon='135790', XML_Anmeldedatum=tage(-1), XML_Anmeldezeit='18:30', XML_Konfession=r(1),
                                         XML_Aufmerksam=r(80), XML_Hinweis='Testfall für das Import Menü'), 'XML')],
                   'Online-Anmeldung zum Einlesen'))

# --- Daten für die Bilder des Handbuchs (Robin Beispiel mit Konto, Beziehung, Qualifikation und
# Führungszeugnis; eine Gruppe zur Sommerfreizeit). Auch als munus_testdaten_handbuch.sql.
handbuch_beginn = len(teile)
HB = 'Beispieldaten für das Handbuch'
teile.append(block('Konten', [angelegt(dict(Kto_ID=r(705), Kto_Inhaber='Robin Beispiel', Kto_Nr='0000654321', Kto_BLZ='37040044',
                                            Kto_IBAN='DE11370400440000654321', Kto_Bank='Beispielbank', Kto_Bank_Ort='Musterstadt',
                                            Kto_aktuell=r(1)), 'Kto')], 'Konten (Handbuch)'))
teile.append(block('PersKto', [angelegt(dict(PersKto_ID=r(705), Pers_ID=r(4001), Kto_ID=r(705)), 'PersKto')],
                   'Konten - Verknüpfungen (Handbuch)'))
# Robin Beispiel ist Onkel/Tante (Katalog 41, Wert 203) von Lena Muster
teile.append(block('PersPers', [angelegt(dict(PersPers_ID=r(801), Pers_ID=r(4001), Pers_ID_Bezugsperson=r(4005),
                                              PersPers_Beziehung=r(203), PersPers_Hinweistext=HB), 'PersPers')],
                   'Beziehungen (Handbuch)'))
# Qualifikation Juleica-Inhaber (Katalog 18, Wert 1100) und Führungszeugnis, ohne Eintrag in der Zentraldatei
teile.append(block('Qualifikationen', [angelegt(dict(QF_ID=r(801), Pers_ID=r(4001), VER_ID=r(1), QF_Status=r(1), QF_Art=r(1100),
                                                     QF_beschränkte_Gültigkeit=r(1), QF_gültig_von=tage(-200), QF_gültig_bis=tage(900),
                                                     QF_Hinweistext=HB), 'QF')], 'Qualifikationen (Handbuch)'))
teile.append(block('Führungszeugnisse', [angelegt(dict(FÜZ_ID=r(801), Pers_ID=r(4001), VER_ID=r(1), FÜZ_Status=r(1),
                                                       FÜZ_Ausstellungsdatum=tage(-40), FÜZ_eingesehen_am=tage(-30),
                                                       FÜZ_eingesehen_durch='Admin Munus', FÜZ_72a_Abs1_SGB_8=r(1),
                                                       FÜZ_ohne_Einträge=r(1), FÜZ_Hinweistext=HB), 'FÜZ')],
                   'Führungszeugnisse (Handbuch)'))
# Gruppe zur Sommerfreizeit (Ressource der Kategorie 100 ohne Freizeitoption, wie "Neue Gruppe")
teile.append(block('Ressourcen', [angelegt(dict(Res_ID=r(5021), FZ_ID=r(1001), Res_Sortierung=r(1), Res_Zielgruppe=r(0),
                                                Res_Zugangscode='GRUPPE1', Res_Geschlecht_egal=r(1), Res_Kategorie=r(100),
                                                Res_Titel='Gruppe Adler', Res_aktuell=r(1)), 'Res')], 'Freizeitgruppen (Handbuch)'))
# Jugendring 801: hauptamtlicher Mitarbeiter, Adresse, E-Mail und Rufnummer (Reiter des Jugendring-Menüs)
teile.append(block('PersJUR', [angelegt(dict(PersJUR_ID=r(802), Pers_ID=r(4003), JUR_ID=r(801), PersJUR_Hauptamtlich=r(1),
                                             PersJUR_Funktion='Geschäftsführer', PersJUR_VER_Vertreter=r(0), PersJUR_aktuell=r(1),
                                             PersJUR_Zusatz=HB), 'PersJUR')], 'Jugendring - Mitarbeiter (Handbuch)'))
teile.append(block('Adressen', [angelegt(dict(Adr_ID=r(6801), Adr_Straße='Jugendweg', Adr_Nr_von=r(1), Adr_PLZ='77777',
                                              Adr_Ort='Musterstadt', Adr_Land='Deutschland', Adr_aktuell=r(1),
                                              Adr_Bundesland_Schlüssel='08', Adr_Bundesland_Klartext='Baden-Württemberg',
                                              Adr_Kreis_Schlüssel='08999', Adr_Kreis_Klartext='Musterkreis',
                                              Adr_Gemeinde_Schlüssel='08999001', Adr_Gemeinde_Klartext='Musterstadt',
                                              Adr_Quelle=WER), 'Adr')], 'Jugendring - Adresse (Handbuch)'))
teile.append(block('PersAdr', [angelegt(dict(PersAdr_ID=r(801), JUR_ID=r(801), Adr_ID=r(6801), PersAdr_Quelle=WER,
                                             PersAdr_Hinweistext=HB), 'PersAdr')], 'Jugendring - Adresse verknüpfen (Handbuch)'))
teile.append(block('Rufnummern', [angelegt(dict(Tel_ID=r(801), Tel_Landesvorwahl='0049', Tel_Vorwahl='0777', Tel_Rufnummer='123450',
                                                Tel_Dienstlich=r(1), Tel_Aktuell=r(1)), 'Tel')], 'Jugendring - Rufnummer (Handbuch)'))
teile.append(block('PersTel', [angelegt(dict(PersTel_ID=r(801), JUR_ID=r(801), Tel_ID=r(801), PersTel_Quelle=WER,
                                             PersTel_Hinweistext=HB), 'PersTel')], 'Jugendring - Rufnummer verknüpfen (Handbuch)'))
teile.append(block('Emailadressen', [angelegt(dict(Email_ID=r(801), Email_Adresse='kreisjugendring@example.org', Email_Dienstlich=r(1),
                                                   Email_Aktuell=r(1)), 'Email')], 'Jugendring - E-Mail-Adresse (Handbuch)'))
teile.append(block('PersEmail', [angelegt(dict(PersEmail_ID=r(801), JUR_ID=r(801), Email_ID=r(801), PersEmail_Quelle=WER,
                                               PersEmail_Hinweistext=HB), 'PersEmail')], 'Jugendring - E-Mail verknüpfen (Handbuch)'))
# Sommerfreizeit: Mitveranstalter (zweiter Verband) und separates Konto (Reiter des Freizeit-Menüs)
teile.append(block('FZVER', [dict(FZVER_ID=r(801), FZ_ID=r(1001), VER_ID=r(2), FZVER_Anlagedatum=HEUTE, FZVER_angelegt_durch=WER)],
                   'Freizeit - weitere Veranstalter (Handbuch)'))
teile.append(block('Konten', [angelegt(dict(Kto_ID=r(706), Kto_Inhaber='Sommerfreizeit am See', Kto_Nr='0000777001', Kto_BLZ='37040044',
                                            Kto_IBAN='DE07370400440000777001', Kto_Bank='Beispielbank', Kto_Bank_Ort='Musterstadt',
                                            Kto_aktuell=r(1), Kto_Zusatz=HB), 'Kto')], 'Freizeit - Konto (Handbuch)'))
teile.append(block('PersKto', [angelegt(dict(PersKto_ID=r(706), FZ_ID=r(1001), Kto_ID=r(706)), 'PersKto')],
                   'Freizeit - Konto verknüpfen (Handbuch)'))
# Dokumente zur Sommerfreizeit (Reiter Dokumente; Inhalt ist ein kurzer Text)
def dok(i, name, endung, zweck, versand):
    inhalt = ('Beispieldokument ' + name).encode('utf-8').hex().upper()
    return angelegt(dict(DS_ID=r(i), FZ_ID=r(1001), FZ_Versand=r(versand), DS_Verwendungszweck=r(zweck), DS_Dokument=r('0x' + inhalt),
                         DS_Dateiname=name, DS_Dateiendung=endung), 'DS')
teile.append(block('Dokumentenspeicher', [dok(801, 'Packliste Sommerfreizeit', 'pdf', 200, 1),
                                          dok(802, 'Teilnehmerschreiben', 'pdf', 200, 1),
                                          dok(803, 'Titelbild Sommerfreizeit', 'jpg', 100, 0)], 'Freizeit - Dokumente (Handbuch)'))
# Gemeinde 5001, Organisation 901 und Verband 1: Adresse, E-Mail, Rufnummer, Konto und Spende
# (Reiter der Menüs; Verband 1 hat Adresse und Konto bereits in den Grunddaten bzw. oben)
kontakt = [  # (Schlüssel, ID, Nr, Straße, Mail, Rufnummer, Kontoinhaber, Kontonr, mit Adresse/Konto/Buchung)
    ('Gmd_ID', 5001, 2, 'Kirchplatz', 'gemeinde.muster@example.org', '234560', 'Beispielgemeinde', '0000777002', True),
    ('Org_ID', 901, 3, 'Stiftungsweg', 'stiftung@example.org', '345670', 'Musterstiftung', '0000777003', True),
    ('VER_ID', 1, 4, None, 'verband@example.org', '456780', None, None, False)]
def iban(nr):
    b = '37040044' + nr
    return 'DE%02d' % (98 - int(b + '131400') % 97) + b
adr_hb, padr_hb, tel_hb, ptel_hb, mail_hb, pmail_hb, kto_hb, pkto_hb, bu_hb = ([] for _ in range(9))
for sch, i, k, strasse, mail, tel, inh, ktonr, voll in kontakt:
    if strasse:
        adr_hb.append(angelegt(dict(Adr_ID=r(6800 + k), Adr_Straße=strasse, Adr_Nr_von=r(k), Adr_PLZ='77777', Adr_Ort='Musterstadt',
                                    Adr_Land='Deutschland', Adr_aktuell=r(1), Adr_Bundesland_Schlüssel='08',
                                    Adr_Bundesland_Klartext='Baden-Württemberg', Adr_Kreis_Schlüssel='08999',
                                    Adr_Kreis_Klartext='Musterkreis', Adr_Gemeinde_Schlüssel='08999001',
                                    Adr_Gemeinde_Klartext='Musterstadt', Adr_Quelle=WER), 'Adr'))
        padr_hb.append(angelegt({'PersAdr_ID': r(800 + k), sch: r(i), 'Adr_ID': r(6800 + k), 'PersAdr_Quelle': WER,
                                 'PersAdr_Hinweistext': HB}, 'PersAdr'))
    tel_hb.append(angelegt(dict(Tel_ID=r(800 + k), Tel_Landesvorwahl='0049', Tel_Vorwahl='0777', Tel_Rufnummer=tel,
                                Tel_Dienstlich=r(1), Tel_Aktuell=r(1)), 'Tel'))
    ptel_hb.append(angelegt({'PersTel_ID': r(800 + k), sch: r(i), 'Tel_ID': r(800 + k), 'PersTel_Quelle': WER,
                             'PersTel_Hinweistext': HB}, 'PersTel'))
    mail_hb.append(angelegt(dict(Email_ID=r(800 + k), Email_Adresse=mail, Email_Dienstlich=r(1), Email_Aktuell=r(1)), 'Email'))
    pmail_hb.append(angelegt({'PersEmail_ID': r(800 + k), sch: r(i), 'Email_ID': r(800 + k), 'PersEmail_Quelle': WER,
                              'PersEmail_Hinweistext': HB}, 'PersEmail'))
    if voll:
        kto_hb.append(angelegt(dict(Kto_ID=r(705 + k), Kto_Inhaber=inh, Kto_Nr=ktonr, Kto_BLZ='37040044', Kto_IBAN=iban(ktonr),
                                    Kto_Bank='Beispielbank', Kto_Bank_Ort='Musterstadt', Kto_aktuell=r(1), Kto_Zusatz=HB), 'Kto'))
        pkto_hb.append(angelegt({'PersKto_ID': r(705 + k), sch: r(i), 'Kto_ID': r(705 + k)}, 'PersKto'))
        bu_hb.append(angelegt({'BU_ID': r(8000 + k), 'BUA_ID': r(21), sch: r(i), 'BU_Datum': tage(-30), 'BU_Betrag': r(100 * k),
                               'BU_Text': 'Spende ' + inh}, 'BU'))
teile.append(block('Adressen', adr_hb, 'Gemeinde/Organisation - Adressen (Handbuch)'))
teile.append(block('PersAdr', padr_hb, 'Gemeinde/Organisation - Adressen verknüpfen (Handbuch)'))
teile.append(block('Rufnummern', tel_hb, 'Gemeinde/Organisation/Verband - Rufnummern (Handbuch)'))
teile.append(block('PersTel', ptel_hb, 'Gemeinde/Organisation/Verband - Rufnummern verknüpfen (Handbuch)'))
teile.append(block('Emailadressen', mail_hb, 'Gemeinde/Organisation/Verband - E-Mail-Adressen (Handbuch)'))
teile.append(block('PersEmail', pmail_hb, 'Gemeinde/Organisation/Verband - E-Mail verknüpfen (Handbuch)'))
teile.append(block('Konten', kto_hb, 'Gemeinde/Organisation - Konten (Handbuch)'))
teile.append(block('PersKto', pkto_hb, 'Gemeinde/Organisation - Konten verknüpfen (Handbuch)'))
teile.append(block('Buchungen', bu_hb, 'Gemeinde/Organisation - Spenden (Handbuch)'))
# Robin Beispiel (Personenmenü 4001): Jugendring-Vertreter und eine Spende
teile.append(block('PersJUR', [angelegt(dict(PersJUR_ID=r(803), Pers_ID=r(4001), JUR_ID=r(802), PersJUR_Hauptamtlich=r(0),
                                             PersJUR_Funktion='Delegierter', PersJUR_VER_Vertreter=r(1), PersJUR_aktuell=r(1),
                                             PersJUR_Vertreter_seit=tage(-400), PersJUR_Zusatz=HB), 'PersJUR')],
                   'Person - Jugendring (Handbuch)'))
teile.append(block('Buchungen', [angelegt(dict(BU_ID=r(8010), BUA_ID=r(21), Pers_ID=r(4001), BU_Datum=tage(-20), BU_Betrag=r(50),
                                               BU_Text='Spende Robin Beispiel'), 'BU')], 'Person - Spende (Handbuch)'))
handbuch = teile[handbuch_beginn:]

stufe2 = teile[stufe2_beginn:]

ausgabe = ''.join(teile)
open(os.path.join(SQLS, 'daten', 'munus_testdaten.sql'), 'wb').write(ausgabe.encode('utf-8'))
print('munus_testdaten.sql', len(ausgabe), 'Zeichen,', ausgabe.count('INSERT [dbo]'), 'Datensätze')

# Nachtrag für bestehende Datenbanken: nur die Daten der Stufe 2, jede Zeile nur, wenn ihre ID fehlt
import re
def nur_fehlende(text):
    def f(m):
        return f"IF NOT EXISTS (SELECT 1 FROM [dbo].[{m.group(1)}] WHERE [{m.group(2)}] = {m.group(3)}) " + m.group(0)
    return re.sub(r"INSERT \[dbo\]\.\[([^\]]+)\] \(\[([^\]]+)\][^)]*\) VALUES \((\d+)", f, text)
kopf2 = ("\ufeff/*****************************************************************************\r\n"
         " * Munus - Testdaten Stufe 2 nachtragen (bestehende Datenbank)\r\n *\r\n"
         " * Gleiche Daten wie im zweiten Teil von munus_testdaten.sql: weitere Freizeiten,\r\n"
         " * Anmeldungen für alle Formbriefe, Jugendringe, Organisationen, Kalender, Konten\r\n"
         " * mit Umsätzen, eine Online-Anmeldung zum Einlesen. Erfundene Werte, Mailadressen\r\n"
         " * auf example.org. Jede Zeile wird nur eingefügt, wenn ihre ID noch fehlt.\r\n"
         " * Kann mehrfach ausgeführt werden.\r\n"
         " *****************************************************************************/\r\n"
         "GO\r\n\r\nUSE [Munus]\r\nGO\r\nSET NOCOUNT ON\r\nGO\r\n\r\n")
nachtrag = kopf2 + nur_fehlende(''.join(stufe2))
# Änderungen an bereits vorhandenen Datensätzen (werden von nur_fehlende übersprungen)
nachtrag += ('-- Sara Vorlage ist Freizeitleiterin der Freizeit 1004 (Mailversand der Freizeitlisten)\r\n'
             'UPDATE [dbo].[PersFZ] SET [PersFZ_Freizeitleiter] = 1 WHERE [PersFZ_ID] = 7017 AND [PersFZ_Freizeitleiter] = 0\r\nGO\r\n')
open(os.path.join(SQLS, 'daten', 'munus_testdaten_stufe2.sql'), 'wb').write(nachtrag.encode('utf-8'))
print('munus_testdaten_stufe2.sql', nachtrag.count('INSERT [dbo]'), 'Datensätze')

kopf3 = ("\ufeff/*****************************************************************************\r\n"
         " * Munus - Testdaten für die Bilder des Handbuchs nachtragen (bestehende Datenbank)\r\n *\r\n"
         " * Gleiche Daten wie am Ende von munus_testdaten.sql: Robin Beispiel (4001) mit Konto,\r\n"
         " * Beziehung, Qualifikation und Führungszeugnis, eine Gruppe zur Freizeit 1001\r\n"
         " * (dazu wird bei der Freizeit die Arbeit mit Gruppen eingeschaltet).\r\n"
         " * Erfundene Werte. Jede Zeile wird nur eingefügt, wenn ihre ID noch fehlt.\r\n"
         " * Kann mehrfach ausgeführt werden.\r\n"
         " *****************************************************************************/\r\n"
         "GO\r\n\r\nUSE [Munus]\r\nGO\r\nSET NOCOUNT ON\r\nGO\r\n\r\n")
hb = kopf3 + nur_fehlende(''.join(handbuch))
# Die Sommerfreizeit arbeitet mit Gruppen, weiteren Veranstaltern und separatem Konto (sonst sind die Reiter ausgeblendet)
hb += ('-- Die Freizeit 1001 zeigt die Reiter Gruppen, weitere Veranstalter und Konto im Freizeit Menü\r\n'
       'UPDATE [dbo].[Freizeiten] SET [FZ_Gruppen] = 1, [FZ_weitere_Veranstalter] = 1, [FZ_separates_Konto] = 1 WHERE [FZ_ID] = 1001\r\nGO\r\n')
open(os.path.join(SQLS, 'daten', 'munus_testdaten_handbuch.sql'), 'wb').write(hb.encode('utf-8'))
print('munus_testdaten_handbuch.sql', hb.count('INSERT [dbo]'), 'Datensätze')
