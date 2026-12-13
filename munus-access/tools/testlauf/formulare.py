"""Liest den Access-Export (SaveAsText) eines Formulars als Baum von Steuerelementen."""
import re


def lesen(pfad):
    b = open(pfad, 'rb').read()
    return b[2:].decode('utf-16-le')


def baum(text):
    """Liste (typ, eigenschaften, kinder) für den Formularteil (ohne Code)."""
    teil = text.split('CodeBehindForm')[0]
    wurzel = ['Wurzel', {}, []]
    stapel = [wurzel]
    zeilen = teil.split('\r\n')
    i = 0
    while i < len(zeilen):
        s = zeilen[i].strip()
        m = re.match(r'Begin (\w+)$', s)
        if m or s == 'Begin':
            knoten = [m.group(1) if m else '', {}, []]
            stapel[-1][2].append(knoten)
            stapel.append(knoten)
        elif re.match(r'\w+ = Begin$', s):          # Binärwerte (GUID, PrtMip ...)
            stapel.append(['Wert', {}, []])
        elif s == 'End':
            stapel.pop()
        else:
            m = re.match(r'(\w+) =(.*)$', s)
            if m and len(stapel) > 1:
                wert = m.group(2).strip()
                # Fortsetzungszeilen von Texten ("..." in der nächsten Zeile)
                while wert.startswith('"') and i + 1 < len(zeilen) and zeilen[i + 1].strip().startswith('"') \
                        and not re.match(r'\w+ =', zeilen[i + 1].strip()):
                    i += 1
                    wert = wert[:-1] + zeilen[i].strip()[1:]
                stapel[-1][1].setdefault(m.group(1), wert.strip('"'))
            else:
                m = re.match(r'(\w+) = NotDefault$', s)
                if m and len(stapel) > 1:
                    stapel[-1][1][m.group(1)] = 'NotDefault'
        i += 1
    return wurzel


def suche(knoten, typ):
    """Alle Knoten eines Typs (Tiefensuche, Reihenfolge wie im Export)."""
    erg = []
    for k in knoten[2]:
        if k[0] == typ:
            erg.append(k)
        erg.extend(suche(k, typ))
    return erg


def beschriftung(text):
    return text.replace('\\015\\012', ' ').replace('&&', '\0').replace('&', '').replace('\0', '&').strip()
