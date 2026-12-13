"""Erzeugt die neutralen Word-Vorlagen in vorlagen/:

  Verband offizielles Schreiben.dotx   (Berichte_Modul.Funktion_Formbrief_erstellen)
  Verband Fahrtkostenabrechnung.dotx   (Funktionen_Modul, Fahrtkostenabrechnung)

Munus füllt die Vorlagen über Formularfelder (Word: Legacy-Textformularfelder); die Namen
der Felder müssen genau zu den Aufrufen WordDoc.FormFields("…") im Code passen. Texte in
eckigen Klammern ersetzt jeder Verband einmal durch seine eigenen Angaben (Logo, Name,
Anschrift, Bankverbindung) und speichert die Vorlage im Programmordner von Munus.

Aufruf aus dem Repository-Wurzelordner (benötigt python-docx):
  python3 -I tools/vorlagen/erzeugen.py
"""
import io, os, zipfile
from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

ZIEL = 'vorlagen'
_bm = [100]


def arial(doc):
    for st in doc.styles:
        try:
            st.font.name = 'Arial'
        except (AttributeError, ValueError):
            continue
        rpr = st.element.get_or_add_rPr()
        fonts = rpr.find(qn('w:rFonts'))
        if fonts is None:
            fonts = OxmlElement('w:rFonts'); rpr.insert(0, fonts)
        for a in ('w:ascii', 'w:hAnsi', 'w:cs', 'w:eastAsia'):
            fonts.set(qn(a), 'Arial')
    doc.styles['Normal'].font.size = Pt(11)
    doc.styles['Normal'].paragraph_format.space_after = Pt(0)
    for s in doc.sections:
        s.page_height, s.page_width = Cm(29.7), Cm(21.0)
        s.left_margin, s.right_margin = Cm(2.5), Cm(2.0)
        s.top_margin, s.bottom_margin = Cm(2.0), Cm(2.0)


def _run(p, xml_kind, **attr):
    r = OxmlElement('w:r'); p._p.append(r); return r


def feld(p, name, breite=20, fett=False):
    """Textformularfeld mit Lesezeichen 'name' an den Absatz p anhängen."""
    _bm[0] += 1
    bs = OxmlElement('w:bookmarkStart'); bs.set(qn('w:id'), str(_bm[0])); bs.set(qn('w:name'), name)
    p._p.append(bs)

    def lauf():
        r = OxmlElement('w:r')
        if fett:
            rpr = OxmlElement('w:rPr'); b = OxmlElement('w:b'); rpr.append(b); r.append(rpr)
        p._p.append(r); return r
    r = lauf(); fc = OxmlElement('w:fldChar'); fc.set(qn('w:fldCharType'), 'begin')
    ff = OxmlElement('w:ffData')
    n = OxmlElement('w:name'); n.set(qn('w:val'), name); ff.append(n)
    ff.append(OxmlElement('w:enabled'))
    c = OxmlElement('w:calcOnExit'); c.set(qn('w:val'), '0'); ff.append(c)
    ti = OxmlElement('w:textInput'); ff.append(ti)
    fc.append(ff); r.append(fc)
    r = lauf(); it = OxmlElement('w:instrText'); it.set(qn('xml:space'), 'preserve'); it.text = ' FORMTEXT '; r.append(it)
    r = lauf(); fc = OxmlElement('w:fldChar'); fc.set(qn('w:fldCharType'), 'separate'); r.append(fc)
    r = lauf(); t = OxmlElement('w:t'); t.set(qn('xml:space'), 'preserve'); t.text = ' ' * 5; r.append(t)
    r = lauf(); fc = OxmlElement('w:fldChar'); fc.set(qn('w:fldCharType'), 'end'); r.append(fc)
    be = OxmlElement('w:bookmarkEnd'); be.set(qn('w:id'), str(_bm[0])); p._p.append(be)


def datumsfeld(p):
    for art, text in (('begin', None), (None, ' DATE \\@ "dd.MM.yyyy" '), ('separate', None), (None, '01.01.2000'), ('end', None)):
        r = OxmlElement('w:r')
        if art:
            fc = OxmlElement('w:fldChar'); fc.set(qn('w:fldCharType'), art); r.append(fc)
        elif text.startswith(' DATE'):
            it = OxmlElement('w:instrText'); it.set(qn('xml:space'), 'preserve'); it.text = text; r.append(it)
        else:
            t = OxmlElement('w:t'); t.text = text; r.append(t)
        p._p.append(r)


def text(p, s, groesse=None, fett=False, grau=False):
    r = p.add_run(s); r.bold = fett
    if groesse: r.font.size = Pt(groesse)
    if grau: r.font.color.rgb = RGBColor(0x60, 0x60, 0x60)
    return r


def als_vorlage(doc, pfad):
    buf = io.BytesIO(); doc.save(buf); buf.seek(0)
    zin = zipfile.ZipFile(buf)
    with zipfile.ZipFile(pfad, 'w', zipfile.ZIP_DEFLATED) as zout:
        for i in zin.infolist():
            daten = zin.read(i.filename)
            if i.filename == '[Content_Types].xml':
                daten = daten.replace(b'wordprocessingml.document.main+xml', b'wordprocessingml.template.main+xml')
            if i.filename == 'docProps/core.xml':
                daten = daten.replace(b'<dc:creator>python-docx</dc:creator>', b'<dc:creator>Munus</dc:creator>')
                daten = daten.replace(b'<cp:lastModifiedBy>python-docx</cp:lastModifiedBy>', b'<cp:lastModifiedBy>Munus</cp:lastModifiedBy>')
            zout.writestr(i, daten)


def kopf_fuss(doc):
    s = doc.sections[0]
    p = s.header.paragraphs[0]; p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    text(p, '[Logo]  [Name des Verbands]', 14, fett=True)
    p = s.header.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    text(p, '[Straße Nr.] · [PLZ Ort] · [Internetadresse]', 9, grau=True)
    p = s.footer.paragraphs[0]; p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    text(p, '[Name des Verbands] · [Bank] · IBAN [DE00 0000 0000 0000 0000 00] · [Registergericht, Vereinsregisternummer]', 8, grau=True)


def schreiben():
    doc = Document(); arial(doc); kopf_fuss(doc)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(36)
    text(p, '[Name des Verbands] · [Straße Nr.] · [PLZ Ort]', 7, grau=True)
    tab = doc.add_table(rows=1, cols=2); tab.autofit = False
    links, rechts = tab.rows[0].cells
    links.width, rechts.width = Cm(9.5), Cm(7.0)
    for i, name in enumerate(('Name', 'Straße', 'Ort', 'Land')):
        p = links.paragraphs[0] if i == 0 else links.add_paragraph(); feld(p, name)
    zeilen = [('Ansprechpartner: ', None), ('', 'Funktion'), ('', 'Telefon_VER'), ('Durchwahl ', 'Durchwahl_VER'),
              ('', 'Telefax_VER'), ('Durchwahl ', 'Durchwahl2_VER'), ('', 'Email1_VER')]
    for i, (vor, name) in enumerate(zeilen):
        p = rechts.paragraphs[0] if i == 0 else rechts.add_paragraph()
        r = text(p, vor, 9)
        if name:
            feld(p, name)
            for rr in p._p.findall(qn('w:r')):
                rpr = rr.find(qn('w:rPr'))
                if rpr is None: rpr = OxmlElement('w:rPr'); rr.insert(0, rpr)
                sz = OxmlElement('w:sz'); sz.set(qn('w:val'), '18'); rpr.append(sz)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(24); p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    feld(p, 'Ort_Brief_VER'); text(p, ', '); datumsfeld(p)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(24); feld(p, 'Betreff', fett=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18); feld(p, 'Anrede')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(12)
    text(p, '[Hier steht der Text des Schreibens.]', grau=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18); feld(p, 'MfG')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(36); feld(p, 'Unterzeichner')
    # "Funktion" steht schon im Infoblock (Feldnamen müssen eindeutig sein)
    als_vorlage(doc, os.path.join(ZIEL, 'Verband offizielles Schreiben.dotx'))


def fahrtkosten():
    doc = Document(); arial(doc); kopf_fuss(doc)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18)
    text(p, 'Fahrtkostenabrechnung', 16, fett=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18); text(p, 'Name: ', fett=True); feld(p, 'Name')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(6); text(p, 'Anschrift: ', fett=True); feld(p, 'Anschrift')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18)
    text(p, 'Erstattet wird ein Satz von [0,30] € je gefahrenem Kilometer (nach Beschluss des Verbands).', 9, grau=True)
    kopf = ('Datum', 'Anlass / Veranstaltung', 'Strecke (von – nach)', 'km', 'Betrag in €')
    tab = doc.add_table(rows=11, cols=5); tab.style = 'Table Grid'
    for c, w in zip(range(5), (Cm(2.4), Cm(5.0), Cm(5.0), Cm(1.6), Cm(2.5))):
        for row in tab.rows: row.cells[c].width = w
    for c, k in enumerate(kopf):
        text(tab.rows[0].cells[c].paragraphs[0], k, 9, fett=True)
    text(tab.rows[10].cells[2].paragraphs[0], 'Summe', 9, fett=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18); text(p, 'Bitte überweisen auf folgendes Konto:', fett=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(6); text(p, 'Bank: '); feld(p, 'Bank')
    p = doc.add_paragraph(); text(p, 'IBAN: '); feld(p, 'IBAN')
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(18)
    text(p, 'Ich versichere, dass die Angaben richtig sind und die Fahrten nicht anderweitig erstattet werden.', 9)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(36)
    feld(p, 'Ort'); text(p, ', '); feld(p, 'Datum_Unterschrift'); text(p, '\t\t______________________________')
    p = doc.add_paragraph(); text(p, 'Ort, Datum\t\t\t\t\tUnterschrift', 8, grau=True)
    p = doc.add_paragraph(); p.paragraph_format.space_before = Pt(24)
    text(p, 'Sachlich richtig: ______________________    Angewiesen: ______________________', 9)
    als_vorlage(doc, os.path.join(ZIEL, 'Verband Fahrtkostenabrechnung.dotx'))


if __name__ == '__main__':
    os.makedirs(ZIEL, exist_ok=True)
    schreiben(); fahrtkosten()
    print('Vorlagen erzeugt in', ZIEL)
