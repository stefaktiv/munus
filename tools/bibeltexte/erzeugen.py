"""Erzeugt die Standard-Bibeltexte (366 Tage, Bezugsjahr 2000) aus der Menge-Bibel (1939).

Der Bibeltext von Hermann Menge in der Fassung von 1939 ist gemeinfrei (Menge starb 1939).
Quelle der Textdatei: scrollmapper/bible_databases, formats/json/GerMenge.json
(wird nicht ins Repository übernommen).

Aufruf aus dem Repository-Wurzelordner:
  python3 -I tools/bibeltexte/erzeugen.py <GerMenge.json>
Ergebnis:
  tools/bibeltexte/bibeltexte_2000.txt     Importdatei für Access (Bibeltexte einlesen)
  sql-server/daten/zentral_bibeltexte.sql  Datenskript für die Zentraldatei
"""
import datetime, json, os, re, sys

HIER = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HIER))

BUECHER = {
    '1Mo': 'Genesis', '2Mo': 'Exodus', '3Mo': 'Leviticus', '4Mo': 'Numbers', '5Mo': 'Deuteronomy',
    'Jos': 'Joshua', 'Ri': 'Judges', 'Rut': 'Ruth', '1Sam': 'I Samuel', '2Sam': 'II Samuel',
    '1Kön': 'I Kings', '2Kön': 'II Kings', 'Neh': 'Nehemiah', 'Hiob': 'Job', 'Ps': 'Psalms',
    'Spr': 'Proverbs', 'Pred': 'Ecclesiastes', 'Jes': 'Isaiah', 'Jer': 'Jeremiah', 'Klgl': 'Lamentations',
    'Hes': 'Ezekiel', 'Dan': 'Daniel', 'Hos': 'Hosea', 'Joel': 'Joel', 'Am': 'Amos', 'Jona': 'Jonah',
    'Mi': 'Micah', 'Hab': 'Habakkuk', 'Zeph': 'Zephaniah', 'Sach': 'Zechariah', 'Mal': 'Malachi',
    'Mt': 'Matthew', 'Mk': 'Mark', 'Lk': 'Luke', 'Joh': 'John', 'Apg': 'Acts', 'Röm': 'Romans',
    '1Kor': 'I Corinthians', '2Kor': 'II Corinthians', 'Gal': 'Galatians', 'Eph': 'Ephesians',
    'Phil': 'Philippians', 'Kol': 'Colossians', '1Thess': 'I Thessalonians', '2Thess': 'II Thessalonians',
    '1Tim': 'I Timothy', '2Tim': 'II Timothy', 'Tit': 'Titus', 'Hebr': 'Hebrews', 'Jak': 'James',
    '1Petr': 'I Peter', '2Petr': 'II Peter', '1Joh': 'I John', 'Jud': 'Jude', 'Offb': 'Revelation of John',
}
ANZEIGE = {'1Mo': '1. Mose', '2Mo': '2. Mose', '3Mo': '3. Mose', '4Mo': '4. Mose', '5Mo': '5. Mose'}


def stelle_anzeigen(buch, kap, v1, v2):
    b = ANZEIGE.get(buch, re.sub(r'^(\d)', r'\1. ', buch))
    return f'{b} {kap},{v1}' + (f'-{v2}' if v2 else '')


def text_bereinigen(t):
    t = re.sub(r'\s+', ' ', t).strip()
    t = re.sub(r'\s*\[[^\]]*\]', '', t)                 # Menge: [unsichere Textteile]
    return t


def fuer_tageslese(t, buch, v1):
    """Behutsam an die Form eines Tagesverses anpassen (wie bei Tagesversen üblich):
    Psalmüberschrift weg, Anfang groß, Satzende mit Punkt, Anführungszeichen ausgeglichen."""
    if buch == 'Ps' and v1 == 1:
        m = re.match(r'([^.]*(?:Psalm|David|Asaph|Korah|Chormeister|Lied|Salomo)[^.]*\.)\s+(.+)$', t)
        if m:
            t = m.group(2)
    t = re.sub(r'[\s–,;:]+$', '', t)
    t = re.sub(r'\s*–\s*([.!?])$', r'\1', t)
    for auf, zu in (('»', '«'), ('›', '‹')):
        while t.count(auf) > t.count(zu):
            i = t.rfind(auf); t = (t[:i] + t[i + 1:]).replace('  ', ' ')
        while t.count(zu) > t.count(auf):
            i = t.find(zu); t = (t[:i] + t[i + 1:]).replace('  ', ' ')
    t = t.strip()
    if not re.search(r'[.!?][«‹)]*$', t):
        t += '.'
    return t[0].upper() + t[1:]


def main():
    bibel = json.load(open(sys.argv[1], encoding='utf-8'))
    assert '1939' in bibel['translation'], bibel['translation']
    buecher = {b['name']: b for b in bibel['books']}

    fest, frei = {}, []
    for z in open(os.path.join(HIER, 'verse.txt'), encoding='utf-8'):
        z = z.strip()
        if not z or z.startswith('#'):
            continue
        m = re.match(r'(?:(\d\d)\.(\d\d)\.\s+)?(\S+)\s+(\d+),(\d+)(?:-(\d+))?$', z)
        assert m, z
        tag, monat, buch, kap, v1, v2 = m.groups()
        stelle = (buch, int(kap), int(v1), int(v2) if v2 else None)
        if tag:
            fest[datetime.date(2000, int(monat), int(tag))] = stelle
        else:
            frei.append(stelle)

    alle = list(fest.values()) + frei
    doppelt = {s for s in alle if alle.count(s) > 1}
    assert not doppelt, ('doppelt', doppelt)

    tage = [datetime.date(2000, 1, 1) + datetime.timedelta(days=i) for i in range(366)]
    offen = [d for d in tage if d not in fest]
    assert len(frei) >= len(offen), ('zu wenige Verse', len(frei), len(offen))
    if len(frei) > len(offen):
        print('Hinweis:', len(frei) - len(offen), 'Verse am Ende der Liste werden nicht verwendet')
    zuordnung = dict(fest)
    zuordnung.update(zip(offen, frei))

    zeilen = []
    for d in tage:
        buch, kap, v1, v2 = zuordnung[d]
        verse = buecher[BUECHER[buch]]['chapters'][kap - 1]['verses']
        nach_nr = {v['verse']: v['text'] for v in verse}
        text = ' '.join(text_bereinigen(nach_nr[n]) for n in range(v1, (v2 or v1) + 1))
        text = fuer_tageslese(text, buch, v1)
        assert 0 < len(text) <= 500, (buch, kap, v1, len(text))
        zeilen.append((d, stelle_anzeigen(buch, kap, v1, v2), text))

    # Importdatei (Tabulator, Kopfzeile, UTF-8 mit BOM)
    with open(os.path.join(HIER, 'bibeltexte_2000.txt'), 'w', encoding='utf-8-sig', newline='\n') as f:
        f.write('Datum\tWochentag\tSonntag\tVers\tText\tVers2\tText2\n')
        for d, s, t in zeilen:
            f.write(f'{d:%d.%m.%Y}\t\t\t{s}\t{t}\t\t\n')

    # Datenskript für die Zentraldatei
    q = lambda s: "N'" + s.replace("'", "''") + "'"
    sql = ['/*****************************************************************************',
           ' * Munus - Standard-Bibeltexte (Zentraldatei)',
           ' *',
           ' * 366 Verse für das Bezugsjahr 2000 (Schaltjahr). Gibt es für ein Datum keinen',
           ' * eigenen Bibeltext, verwendet Prod_Aufruf_Bibeltext denselben Tag im Jahr 2000.',
           ' * Text: Menge-Bibel, Fassung von 1939 (gemeinfrei).',
           ' * Erzeugt mit tools/bibeltexte/erzeugen.py. Kann mehrfach ausgeführt werden.',
           ' *****************************************************************************/',
           'USE [Zentraldateien]', 'GO', 'SET NOCOUNT ON', 'GO',
           "DELETE FROM [dbo].[Bibeltexte] WHERE Bib_Datum >= '20000101' AND Bib_Datum < '20010101'", 'GO']
    for d, s, t in zeilen:
        sql.append(f"INSERT [dbo].[Bibeltexte] ([Bib_Datum], [Bib_Vers], [Bib_Text]) VALUES ('{d:%Y%m%d}', {q(s)}, {q(t)})")
    sql += ['GO', '']
    open(os.path.join(REPO, 'sql-server', 'daten', 'zentral_bibeltexte.sql'), 'wb').write(
        b'\xef\xbb\xbf' + '\r\n'.join(sql).encode('utf-8'))
    print(len(zeilen), 'Bibeltexte erzeugt')


if __name__ == '__main__':
    main()
