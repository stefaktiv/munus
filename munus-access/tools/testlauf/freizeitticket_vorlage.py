"""Erzeugt tools/testlauf/Dateien/Vorlagen/Freizeitticket_1001.dotx: eine einfache Wordvorlage
für das externe Freizeitticket der Testfreizeit 1001 (Anmeldungen_Modul.Externes_Freizeitticket).
Die Formularfelder tragen die Spaltennamen aus Prod_Bericht_Anmeldung_Listen (Bericht 201),
die Textmarke "Freizeitoptionen" nimmt die Tabelle der Zusatzoptionen auf.
Der Testlauf kopiert die Vorlage in den Ordner Vorlagen neben dem Frontend, falls sie dort fehlt.
Aufruf (aus dem Repository-Wurzelordner): python3 -I tools/testlauf/freizeitticket_vorlage.py ."""
import os, sys, zipfile

REPO = sys.argv[1] if len(sys.argv) > 1 else '.'
ZIEL = os.path.join(REPO, 'tools', 'testlauf', 'Dateien', 'Vorlagen', 'Freizeitticket_1001.dotx')
W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'

nr = [0]


def feld(name):
    """Textformularfeld (FORMTEXT) mit gleichnamiger Textmarke, damit FormFields(name) es findet."""
    nr[0] += 1
    return (f'<w:bookmarkStart w:id="{nr[0]}" w:name="{name}"/>'
            f'<w:r><w:fldChar w:fldCharType="begin"><w:ffData><w:name w:val="{name}"/><w:enabled/>'
            f'<w:calcOnExit w:val="0"/><w:textInput/></w:ffData></w:fldChar></w:r>'
            f'<w:r><w:instrText xml:space="preserve"> FORMTEXT </w:instrText></w:r>'
            f'<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
            f'<w:r><w:t xml:space="preserve">     </w:t></w:r>'
            f'<w:r><w:fldChar w:fldCharType="end"/></w:r>'
            f'<w:bookmarkEnd w:id="{nr[0]}"/>')


def text(t, fett=False):
    rpr = '<w:rPr><w:b/></w:rPr>' if fett else ''
    return f'<w:r>{rpr}<w:t xml:space="preserve">{t}</w:t></w:r>'


def absatz(*teile):
    return '<w:p>' + ''.join(teile) + '</w:p>'


nr[0] += 1
textmarke = (f'<w:p><w:bookmarkStart w:id="{nr[0]}" w:name="Freizeitoptionen"/>'
             f'<w:bookmarkEnd w:id="{nr[0]}"/></w:p>')

koerper = ''.join([
    absatz(text('Freizeitticket (Testvorlage)', True)),
    absatz(text('Anmeldung Nr. '), feld('PersFZ_ID')),
    absatz(text('Teilnehmer: '), feld('Pers_Vorname'), text(' '), feld('Pers_Nachname')),
    absatz(text('Freizeit: '), feld('FZ_Titel'), text(' in '), feld('FZ_Ort')),
    absatz(text('Beginn: '), feld('FZ_Beginn'), text(', Ende: '), feld('FZ_Ende')),
    absatz(text('Gruppe: '), feld('Gruppe_Titel')),
    absatz(text('Offener Betrag: '), feld('Offener_Betrag')),
    absatz(text('Zusatzoptionen:', True)),
    textmarke,
    absatz(text('Diese Vorlage dient nur dem automatischen Testlauf.')),
])

dokument = (f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            f'<w:document xmlns:w="{W}"><w:body>{koerper}'
            f'<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>'
            f'<w:pgMar w:top="1417" w:right="1417" w:bottom="1134" w:left="1417" w:header="708" w:footer="708" w:gutter="0"/>'
            f'</w:sectPr></w:body></w:document>')

inhaltstypen = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
                '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
                '<Default Extension="xml" ContentType="application/xml"/>'
                '<Override PartName="/word/document.xml" '
                'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.template.main+xml"/>'
                '</Types>')

beziehungen = ('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
               '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
               '<Relationship Id="rId1" '
               'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
               'Target="word/document.xml"/></Relationships>')

os.makedirs(os.path.dirname(ZIEL), exist_ok=True)
with zipfile.ZipFile(ZIEL, 'w', zipfile.ZIP_DEFLATED) as z:
    for name, inhalt in (('[Content_Types].xml', inhaltstypen), ('_rels/.rels', beziehungen),
                         ('word/document.xml', dokument)):
        info = zipfile.ZipInfo(name, date_time=(2026, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        z.writestr(info, inhalt.encode('utf-8'))
print(ZIEL)
