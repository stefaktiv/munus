Option Compare Database
Option Explicit



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Kalendermenü
' Datum          : 04.11.2023, überarbeitet 03.12.2026
' Beschreibung   : Ruft das Kalendermenü auf (Aufrufart 0 = ansehen, 1 = ändern)
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Kalendermenü(intKal_ID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler

Dim frm As Form


'Fehler abfangen
If intKal_ID = 0 Then GoTo sprUngültig
If SPCount("Kal_ID", "Kalender", "Kal_ID=" & intKal_ID) = 0 Then GoTo sprUngültig


'Die Datengrundlage für das Unterformular mit den verknüpften Personen laden
If SPRecordsource("Prod_Aufruf_KalPers", vbNullString, intKal_ID) = vbNullString Then GoTo sprFehler


'Das Kalendermenü versteckt öffnen
DoCmd.OpenForm "Kalender Menü", acNormal, , , acFormEdit, acHidden
Set frm = Forms("Kalender Menü")

'Die Aufrufart übergeben
frm.Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(frm, "Prod_Aufruf_Kalender", intKal_ID) = False Then Exit Function

'Das Dropdownfeld Typ auswählen und die Uhrzeitfelder nach "Ganzer Tag" einstellen
frm.Kal_Typ_Klartext.Value = frm.Kal_Typ.Value
Call frm.Zeitfelder_anpassen

'Serie: Muster und Wochentage übernehmen, Felder nach dem Muster einblenden
frm.Kal_Serienmuster_Klartext.Value = frm.Kal_Serienmuster.Value
Call frm.Wochentage_setzen
Call frm.Serie_anpassen

'Die verknüpften Personen laden und die Schaltflächen nach der Aufrufart einstellen
frm.Kal_Unterformular_Personen.Form.Requery
Call frm.Kal_Unterformular_Personen.Form.Schaltflächen_anpassen


'Jetzt das Kalendermenü anpassen
frm.Button_Abbrechen.enabled = CBool(intAufrufart)
frm.Button_Löschen.enabled = CBool(intAufrufart)
frm.Button_Abbrechen.visible = CBool(intAufrufart)
frm.Button_Löschen.visible = CBool(intAufrufart)

If intAufrufart = 0 Then
   frm.Button_Übernehmen.Caption = "Schließen"
   Else
   frm.Button_Übernehmen.Caption = "Übernehmen"
   End If


'Jetzt das Formular anzeigen
frm.visible = True
If intAufrufart = 0 Then frm.Button_Übernehmen.SetFocus


'Funktion erfolgreich durchlaufen
Aufruf_Kalendermenü = True

Set frm = Nothing
Exit Function


sprUngültig:
Call Erfolgsmeldung(2, "Fehler! Es wurde keine gültige ID des Kalendereintrags übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
Aufruf_Kalendermenü = True
Exit Function

sprFehler:
Set frm = Nothing
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Aufruf_Kalendermenü")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_Termin_öffnen
' Datum          : 04.12.2026
' Beschreibung   : Öffnet eine Zeile der Terminliste (Formular Kalendereinträge):
'                    Zeilenart 1  Eintrag bzw. ganze Serie im Kalendermenü
'                    Zeilenart 2  Termin einer Serie: Rückfrage, ob nur dieser Termin (er wird als
'                                 Einzeltermin herausgelöst, Prod_Insert_KalAusnahme) oder die
'                                 ganze Serie geöffnet werden soll; im Lesemodus immer die Serie
'                    Zeilenart 3  Geburtstag: Personenmenü der Person
'---------------------------------------------------------------------------------------
'
Public Function Kalender_Termin_öffnen(varKal_ID As Variant, varDatum As Variant, intZeilenart As Integer, _
                                       varPers_ID As Variant, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler

Dim lngNeu As Long


Select Case intZeilenart

       Case 3
            If IsNull(varPers_ID) = True Then Exit Function
            If Aufruf_Personenmenü(CLng(varPers_ID), intAufrufart) = False Then Exit Function

       Case 2
            If IsNull(varKal_ID) = True Then Exit Function
            If intAufrufart <> 0 And IsDate(varDatum) = True Then
               Select Case Meldung("Dieser Termin am " & Format(varDatum, "dd.mm.yyyy") & " gehört zu einer Terminserie." & vbCrLf & vbCrLf & _
                                   "Ja: nur diesen Termin ändern oder löschen (er wird als Einzeltermin aus der Serie herausgelöst)" & vbCrLf & _
                                   "Nein: die ganze Serie öffnen", vbYesNoCancel + vbQuestion, "Termin aus einer Serie")
                      Case vbYes
                           lngNeu = SPAktionsabfrage("Prod_Insert_KalAusnahme", 1, CLng(varKal_ID), SQLDatum(varDatum), TempVars("Benutzer_ID").Value)
                           If lngNeu = 0 Then
                              Call Erfolgsmeldung(2, "Der Termin konnte nicht aus der Serie herausgelöst werden.", 2, True, False)
                              Exit Function
                              End If
                           Call Kalenderlisten_aktualisieren
                           If Aufruf_Kalendermenü(lngNeu, intAufrufart) = False Then Exit Function
                      Case vbNo
                           If Aufruf_Kalendermenü(CLng(varKal_ID), intAufrufart) = False Then Exit Function
                      Case Else
                           Exit Function
                      End Select
               Else
               If Aufruf_Kalendermenü(CLng(varKal_ID), intAufrufart) = False Then Exit Function
               End If

       Case Else
            If IsNull(varKal_ID) = True Then Exit Function
            If Aufruf_Kalendermenü(CLng(varKal_ID), intAufrufart) = False Then Exit Function

       End Select


Kalender_Termin_öffnen = True

Exit Function

sprFehler:
Kalender_Termin_öffnen = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Kalender_Termin_öffnen")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_Serie_Text
' Datum          : 04.12.2026
' Beschreibung   : Beschreibt eine Serie in Worten, z. B. "jährlich am 03.12., ab 03.12.1990" oder
'                  "alle 2 Wochen am Mo, Do, ab 05.01.2027, 10 Termine". Muster wie Katalog 46
'                  (10 täglich, 20 wöchentlich, 30/31 monatlich, 40/41 jährlich), Wochentage als
'                  Summe wie in Outlook (So 1, Mo 2, Di 4, Mi 8, Do 16, Fr 32, Sa 64).
'                  Gegenstück auf dem Server: dbo.Kalender_Serie_Text
'---------------------------------------------------------------------------------------
'
Public Function Kalender_Serie_Text(varMuster As Variant, varIntervall As Variant, varTage As Variant, varTag As Variant, _
                                    varMonat As Variant, varInstanz As Variant, varBeginn As Variant, _
                                    varEnde As Variant, varAnzahl As Variant) As String

On Error GoTo sprFehler

Dim lngIntervall As Long
Dim lngTage As Long
Dim strTage As String
Dim strInstanz As String
Dim strWochentag As String
Dim strText As String


If IsNumeric(varIntervall) = True Then lngIntervall = CLng(varIntervall)
If lngIntervall < 1 Then lngIntervall = 1
If IsNumeric(varTage) = True Then lngTage = CLng(varTage)

If (lngTage And 2) <> 0 Then strTage = strTage & ", Mo"
If (lngTage And 4) <> 0 Then strTage = strTage & ", Di"
If (lngTage And 8) <> 0 Then strTage = strTage & ", Mi"
If (lngTage And 16) <> 0 Then strTage = strTage & ", Do"
If (lngTage And 32) <> 0 Then strTage = strTage & ", Fr"
If (lngTage And 64) <> 0 Then strTage = strTage & ", Sa"
If (lngTage And 1) <> 0 Then strTage = strTage & ", So"
If Len(strTage) > 0 Then strTage = Mid$(strTage, 3) Else strTage = "?"

Select Case Nz(varInstanz, 0)
       Case 1, 2, 3, 4: strInstanz = varInstanz & "."
       Case Else:       strInstanz = "letzten"
       End Select

Select Case lngTage
       Case 1:  strWochentag = "Sonntag"
       Case 2:  strWochentag = "Montag"
       Case 4:  strWochentag = "Dienstag"
       Case 8:  strWochentag = "Mittwoch"
       Case 16: strWochentag = "Donnerstag"
       Case 32: strWochentag = "Freitag"
       Case 64: strWochentag = "Samstag"
       Case Else: strWochentag = "?"
       End Select

Select Case Nz(varMuster, 0)
       Case 10
            strText = IIf(lngIntervall = 1, "täglich", "alle " & lngIntervall & " Tage")
       Case 20
            strText = IIf(lngIntervall = 1, "wöchentlich", "alle " & lngIntervall & " Wochen") & " am " & strTage
       Case 30
            strText = IIf(lngIntervall = 1, "monatlich", "alle " & lngIntervall & " Monate") & " am " & Nz(varTag, "?") & "."
       Case 31
            strText = IIf(lngIntervall = 1, "monatlich", "alle " & lngIntervall & " Monate") & " am " & strInstanz & " " & strWochentag
       Case 40
            strText = IIf(lngIntervall = 1, "jährlich", "alle " & lngIntervall & " Jahre") & " am " & _
                      Format(Nz(varTag, 0), "00") & "." & Format(Nz(varMonat, 0), "00") & "."
       Case 41
            strText = IIf(lngIntervall = 1, "jährlich", "alle " & lngIntervall & " Jahre") & " am " & strInstanz & " " & strWochentag & _
                      IIf(IsNumeric(varMonat), " im " & Format(DateSerial(2000, Nz(varMonat, 1), 1), "mmmm"), "")
       Case Else
            Exit Function
       End Select

If IsDate(varBeginn) = True Then strText = strText & ", ab " & Format(varBeginn, "dd.mm.yyyy")

If IsNumeric(varAnzahl) = True Then
   strText = strText & ", " & varAnzahl & " Termine"
   ElseIf IsDate(varEnde) = True Then
   strText = strText & ", bis " & Format(varEnde, "dd.mm.yyyy")
   End If

Kalender_Serie_Text = strText

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Kalender_Serie_Text")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_Excelimport
' Datum          : 03.12.2026
' Beschreibung   : Liest Termine aus einer Excelliste in den Kalender ein. Die Spalten werden
'                  nach ihrer Position gelesen, die Überschriften sind beliebig:
'                    A  Datum (TT.MM.JJJJ, ganztägiger Termin)
'                    B  Wochentag (wird nicht gelesen, er ergibt sich aus dem Datum)
'                    C  Typ (Klartext aus Katalog 45, z. B. "Schule")
'                    D  Personen als Pers_ID, mehrere mit Semikolon oder Komma getrennt
'                    E  Titel (bis 100 Zeichen; längere Texte kommen vollständig in die Beschreibung)
'                    F  Beschreibung
'                  Zeilen ohne gültiges Datum am Anfang gelten als Überschrift. Zuerst wird die
'                  ganze Liste geprüft; bei Fehlern wird nichts eingelesen. Fehlende Typen können
'                  im Katalog angelegt werden. Termine mit gleichem Datum und Titel, die schon im
'                  Kalender stehen, werden übersprungen (die Liste kann mehrfach eingelesen werden).
'---------------------------------------------------------------------------------------
'
Public Function Kalender_Excelimport(Optional ByVal strDatei As String) As Boolean

On Error GoTo sprFehler

Dim con As ADODB.Connection
Dim rst As ADODB.Recordset
Dim rstBlatt As ADODB.Recordset
Dim rstKat As DAO.Recordset
Dim dicTyp As Object
Dim dicFehlend As Object
Dim colZeilen As Collection
Dim varZeile As Variant
Dim varPers As Variant
Dim varSchlüssel As Variant

Dim strBlätter As String
Dim strBlatt As String
Dim strFehler As String
Dim strTitel As String
Dim strBeschreibung As String
Dim strTyp As String
Dim strPersonen As String
Dim strText As String

Dim dDatum As Date
Dim varDatum As Variant
Dim varTyp As Variant
Dim lngZeile As Long
Dim lngFehler As Long
Dim lngVorhanden As Long
Dim lngTermine As Long
Dim lngVerknüpfungen As Long
Dim lngKal_ID As Long
Dim lngWert As Long
Dim i As Integer
Dim bKopf As Boolean


'Datei auswählen
If Len(strDatei) = 0 Then
   strDatei = Dateiauswahl(Application.CurrentProject.Path, "Bitte wählen Sie die Excelliste mit den Terminen aus " & _
                           "(Spalten: Datum, Wochentag, Typ, Personen-IDs, Titel, Beschreibung)", "*.xls*")
   End If
If Len(strDatei) = 0 Then Exit Function
If Len(Dir(strDatei)) = 0 Then
   Call Erfolgsmeldung(2, "Fehler: Die Datei " & strDatei & " wurde nicht gefunden.", 2, True, False)
   Exit Function
   End If


'Excelliste öffnen (ohne Überschriftenzeile, alle Werte als Text, damit gemischte Spalten vollständig sind)
Set con = New ADODB.Connection
If LCase$(Right$(strDatei, 4)) = ".xls" Then
   con.Open "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & strDatei & ";Extended Properties=""Excel 8.0;HDR=NO;IMEX=1"";"
   Else
   con.Open "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & strDatei & ";Extended Properties=""Excel 12.0 Xml;HDR=NO;IMEX=1"";"
   End If


'Arbeitsblatt bestimmen; bei mehreren Blättern nachfragen
Set rstBlatt = con.OpenSchema(adSchemaTables)
Do Until rstBlatt.EOF
   strText = Replace(rstBlatt.Fields("TABLE_NAME").Value, "'", "")
   If Right$(strText, 1) = "$" Then
      If Len(strBlatt) = 0 Then strBlatt = strText
      strBlätter = strBlätter & vbCrLf & "  " & Left$(strText, Len(strText) - 1)
      i = i + 1
      End If
   rstBlatt.MoveNext
   Loop
rstBlatt.Close
Set rstBlatt = Nothing

If i = 0 Then
   Call Erfolgsmeldung(2, "Fehler: In der Datei wurde kein Arbeitsblatt gefunden.", 2, True, False)
   GoTo sprAusstieg
   End If

If i > 1 Then
   strText = Eingabe("Die Datei enthält mehrere Arbeitsblätter:" & vbCrLf & strBlätter & vbCrLf & vbCrLf & _
                     "Aus welchem Blatt sollen die Termine eingelesen werden?", "Termine aus Excel einlesen", _
                     Left$(strBlatt, Len(strBlatt) - 1))
   If Len(Trim$(strText)) = 0 Then GoTo sprAusstieg
   strBlatt = Trim$(strText) & "$"
   End If

Set rst = New ADODB.Recordset
rst.Open "SELECT * FROM [" & strBlatt & "]", con, adOpenStatic, adLockReadOnly


'Die Typen aus Katalog 45 laden (Klartext in Kleinbuchstaben -> Wert)
Set dicTyp = CreateObject("Scripting.Dictionary")
Set dicFehlend = CreateObject("Scripting.Dictionary")
Call Kalender_Typen_laden(dicTyp)


'*** 1. Durchlauf: alle Zeilen prüfen ***
Set colZeilen = New Collection
bKopf = True
lngZeile = 0

Do Until rst.EOF
   lngZeile = lngZeile + 1

   varDatum = Kal_Excel_Feld(rst, 0)
   strTyp = Trim$(Nz(Kal_Excel_Feld(rst, 2), vbNullString))
   strPersonen = Trim$(Nz(Kal_Excel_Feld(rst, 3), vbNullString))
   strTitel = Trim$(Nz(Kal_Excel_Feld(rst, 4), vbNullString))
   strBeschreibung = Trim$(Nz(Kal_Excel_Feld(rst, 5), vbNullString))

   'Leere Zeilen überspringen
   If Len(Trim$(Nz(varDatum, vbNullString))) = 0 And Len(strTyp) = 0 And Len(strPersonen) = 0 And _
      Len(strTitel) = 0 And Len(strBeschreibung) = 0 Then GoTo sprNächsteZeile

   'Datum
   If Kal_Excel_Datum(varDatum, dDatum) = False Then
      'Zeilen vor dem ersten Termin gelten als Überschrift
      If bKopf = True Then GoTo sprNächsteZeile
      strFehler = strFehler & vbCrLf & "Zeile " & lngZeile & ": kein gültiges Datum (" & Nz(varDatum, "leer") & ")"
      lngFehler = lngFehler + 1
      GoTo sprNächsteZeile
      End If
   bKopf = False

   'Titel und Beschreibung
   If Len(strTitel) = 0 Then
      strTitel = strBeschreibung
      strBeschreibung = vbNullString
      End If
   If Len(strTitel) = 0 Then
      strFehler = strFehler & vbCrLf & "Zeile " & lngZeile & ": kein Titel und keine Beschreibung"
      lngFehler = lngFehler + 1
      GoTo sprNächsteZeile
      End If
   If Len(strTitel) > 100 Then
      strBeschreibung = strTitel & IIf(Len(strBeschreibung) > 0, vbCrLf & vbCrLf & strBeschreibung, vbNullString)
      strTitel = Left$(strTitel, 97) & "..."
      End If

   'Typ
   If Len(strTyp) > 0 Then
      If dicTyp.Exists(LCase$(strTyp)) = False And dicFehlend.Exists(LCase$(strTyp)) = False Then
         dicFehlend.Add LCase$(strTyp), strTyp
         End If
      End If

   'Personen (nur IDs)
   strPersonen = Replace(Replace(Replace(strPersonen, ",", ";"), " ", ";"), vbLf, ";")
   For Each varPers In Split(strPersonen, ";")
       If Len(varPers) > 0 Then
          If IsNumeric(varPers) = False Then
             strFehler = strFehler & vbCrLf & "Zeile " & lngZeile & ": Person '" & varPers & "' ist keine ID (bitte die Pers_ID eintragen)"
             lngFehler = lngFehler + 1
             ElseIf SPCount("Pers_ID", "Personen", "Pers_ID=" & CLng(varPers)) = 0 Then
             strFehler = strFehler & vbCrLf & "Zeile " & lngZeile & ": Person mit der ID " & varPers & " gibt es nicht"
             lngFehler = lngFehler + 1
             End If
          End If
       Next varPers

   'Bereits vorhandene Termine (gleiches Datum und gleicher Titel) überspringen
   If SPCount("Kal_ID", "Kalender", "Kal_Beginn_Datum='" & SQLDatum(dDatum) & "' AND Kal_Titel=N'" & _
              Replace(strTitel, "'", "''") & "'") > 0 Then
      lngVorhanden = lngVorhanden + 1
      GoTo sprNächsteZeile
      End If

   colZeilen.Add Array(dDatum, strTyp, strPersonen, strTitel, strBeschreibung, lngZeile)

sprNächsteZeile:
   rst.MoveNext
   Loop

rst.Close
Set rst = Nothing
con.Close
Set con = Nothing


'Fehler melden - dann wird nichts eingelesen
If lngFehler > 0 Then
   Call Meldung("Die Excelliste enthält " & lngFehler & " Fehler. Es wurde nichts eingelesen." & vbCrLf & _
                Kalender_Fehlerliste(strFehler, 25) & vbCrLf & vbCrLf & "Bitte die Liste korrigieren und erneut einlesen.", _
                vbExclamation, "Termine aus Excel einlesen")
   GoTo sprAusstieg
   End If

If colZeilen.count = 0 Then
   Call Meldung("In der Excelliste wurden keine neuen Termine gefunden" & _
                IIf(lngVorhanden > 0, " (" & lngVorhanden & " Termine stehen bereits im Kalender)", vbNullString) & ".", _
                vbInformation, "Termine aus Excel einlesen")
   GoTo sprAusstieg
   End If


'Fehlende Typen im Katalog anlegen
If dicFehlend.count > 0 Then
   strText = vbNullString
   For Each varSchlüssel In dicFehlend.Keys
       strText = strText & vbCrLf & "  " & dicFehlend(varSchlüssel)
       Next varSchlüssel
   Select Case Meldung("Folgende Typen gibt es im Katalog 45 ""Kalender: Typ"" noch nicht:" & vbCrLf & strText & vbCrLf & vbCrLf & _
                       "Sollen sie im Katalog angelegt werden? (Bei ""Nein"" wird nichts eingelesen.)", _
                       vbYesNo + vbQuestion, "Termine aus Excel einlesen")
          Case vbNo
               GoTo sprAusstieg
          End Select
   lngWert = Nz(SPMax("Kat_Wert", "Katalogwerte", "Kat_Schlüssel=45"), 0)
   For Each varSchlüssel In dicFehlend.Keys
       lngWert = (lngWert \ 10) * 10 + 10
       If SPAktionsabfrage("Prod_Insert_Katalogwerte", 1, 45, lngWert, vbNullString, CStr(dicFehlend(varSchlüssel)), _
                           vbNullString, 0, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
       Next varSchlüssel
   Call Kalender_Typen_laden(dicTyp)
   End If


'Rückfrage vor dem Einlesen
Select Case Meldung(colZeilen.count & " Termine werden in den Kalender eingelesen" & _
                    IIf(lngVorhanden > 0, " (" & lngVorhanden & " stehen bereits im Kalender und werden übersprungen)", vbNullString) & "." & _
                    vbCrLf & vbCrLf & "Jetzt einlesen?", vbYesNo + vbQuestion, "Termine aus Excel einlesen")
       Case vbNo
            GoTo sprAusstieg
       End Select


'*** 2. Durchlauf: Termine anlegen und Personen verknüpfen ***
DoCmd.Hourglass True
For Each varZeile In colZeilen

    If Len(varZeile(1)) > 0 Then
       varTyp = dicTyp(LCase$(varZeile(1)))
       Else
       varTyp = Null
       End If

    lngKal_ID = SPAktionsabfrage("Prod_Insert_Kalender", 1, vbNullString, CStr(varZeile(3)), SQLDatum(varZeile(0)), Null, _
                                 SQLDatum(varZeile(0)), Null, 1, 0, Null, Null, Null, Null, Null, CNullString(varZeile(4)), _
                                 1, TempVars("Benutzer_ID").Value, 1, varTyp, 0, Null)
    If lngKal_ID = 0 Then
       DoCmd.Hourglass False
       Call Erfolgsmeldung(2, "Fehler beim Anlegen des Termins aus Zeile " & varZeile(5) & ". " & lngTermine & _
                           " Termine wurden bis dahin eingelesen.", 2, True, False)
       GoTo sprAusstieg
       End If
    lngTermine = lngTermine + 1

    For Each varPers In Split(varZeile(2), ";")
        If Len(varPers) > 0 Then
           If SPAktionsabfrage("Prod_Insert_KalVerknüpfung", 1, lngKal_ID, CLng(varPers), TempVars("Benutzer_ID").Value, 1) > 0 Then
              lngVerknüpfungen = lngVerknüpfungen + 1
              End If
           End If
        Next varPers

    Next varZeile
DoCmd.Hourglass False


'Die Kalendereinträge im Hauptmenü und im Person Menü neu laden
Call Kalenderlisten_aktualisieren

Call Erfolgsmeldung(2, lngTermine & " Termine eingelesen, " & lngVerknüpfungen & " Personen verknüpft" & _
                    IIf(lngVorhanden > 0, ", " & lngVorhanden & " bereits vorhandene Termine übersprungen", vbNullString) & ".", 0, True, False)

Kalender_Excelimport = True


sprAusstieg:
DoCmd.Hourglass False
If Not rst Is Nothing Then
   If rst.State <> 0 Then rst.Close
   End If
If Not con Is Nothing Then
   If con.State <> 0 Then con.Close
   End If
Set rst = Nothing
Set con = Nothing
Set dicTyp = Nothing
Set dicFehlend = Nothing
Set colZeilen = Nothing
Exit Function

sprFehler:
DoCmd.Hourglass False
Kalender_Excelimport = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Kalender_Excelimport")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_Outlookimport
' Datum          : 04.12.2026
' Beschreibung   : Liest Termine ohne Anlagen aus Outlook in den Kalender ein, wahlweise aus
'                  einem Kalender der in Outlook geöffneten Postfächer und Datendateien oder aus
'                  einer PST-Datei (sie wird dafür kurz in Outlook eingebunden und danach wieder
'                  entfernt). Übernommen werden:
'                    - Titel, Beginn, Ende, ganztägig, Ort und Beschreibung (Text)
'                    - Serien mit Muster und Ende; ausgefallene Termine einer Serie werden als
'                      Ausnahme vermerkt, geänderte als Einzeltermin mit Ausnahme
'                    - die erste Outlook-Kategorie als Typ (Katalog 45); fehlende Typen können
'                      angelegt werden, sonst wird ohne sie eingelesen
'                    - Teilnehmer, deren E-Mail-Adresse genau einer Person gehört, werden mit
'                      dem Termin verknüpft (die eigenen Adressen nicht)
'                    - auf Wunsch wird eine Person (Pers_ID) mit allen Terminen verknüpft
'                  Die Outlook-Kennung (GlobalAppointmentID) kommt in Kal_UID; Termine, die schon
'                  im Kalender stehen, werden übersprungen (der Import kann wiederholt werden).
'                  strPST: PST-Datei ohne Rückfrage nach der Quelle (optional)
'---------------------------------------------------------------------------------------
'
Public Function Kalender_Outlookimport(Optional ByVal strPST As String) As Boolean

On Error GoTo sprFehler

Dim oNS As Object
Dim oStore As Object
Dim oOrdner As Object
Dim oItems As Object
Dim colOrdner As Collection
Dim colTermine As Collection
Dim dicTyp As Object
Dim dicFehlend As Object
Dim dicUID As Object
Dim dicMail As Object
Dim dicEigen As Object
Dim dicTermin As Object
Dim dicAusnahme As Object
Dim dicGeändert As Object
Dim varTermin As Variant
Dim varAusnahme As Variant
Dim varSchlüssel As Variant
Dim rst As DAO.Recordset

Dim strTitel As String
Dim strText As String
Dim strStandard As String
Dim dAb As Date
Dim bAb As Boolean
Dim bPST_eingebunden As Boolean
Dim lngVorhanden As Long
Dim lngUnlesbar As Long
Dim lngÄlter As Long
Dim lngTermine As Long
Dim lngSerien As Long
Dim lngAusnahmen As Long
Dim lngVerknüpfungen As Long
Dim lngOhneSerie As Long
Dim lngAbweichung As Long
Dim lngKal_ID As Long
Dim lngNeu As Long
Dim lngWert As Long
Dim lngAuswahl As Long
Dim lngPers_ID As Long
Dim i As Long

strTitel = "Termine aus Outlook einlesen"


'Quelle: Outlook oder PST-Datei
If Len(strPST) = 0 Then
   Select Case Meldung("Woher sollen die Termine eingelesen werden?" & vbCrLf & vbCrLf & _
                       "Ja: aus einem Kalender in Outlook" & vbCrLf & _
                       "Nein: aus einer PST-Datei (Outlook-Datendatei)", vbYesNoCancel + vbQuestion, strTitel)
          Case vbYes
               strPST = vbNullString
          Case vbNo
               strPST = Dateiauswahl(Application.CurrentProject.Path, "Bitte wählen Sie die PST-Datei mit den Terminen aus", "*.pst")
               If Len(strPST) = 0 Then Exit Function
          Case Else
               Exit Function
          End Select
   End If

If Len(strPST) > 0 Then
   If Len(Dir(strPST)) = 0 Then
      Call Erfolgsmeldung(2, "Fehler: Die Datei " & strPST & " wurde nicht gefunden.", 2, True, False)
      Exit Function
      End If
   End If


'Outlook öffnen
DoCmd.Hourglass True
Set oNS = Outlook_öffnen.GetNamespace("MAPI")


'Die Kalender sammeln: aus der PST-Datei (falls nötig vorher einbinden) oder aus allen Postfächern
'und Datendateien in Outlook (ohne Öffentliche Ordner)
Set colOrdner = New Collection

If Len(strPST) > 0 Then
   Set oStore = Kalender_PST_Store(oNS, strPST)
   If oStore Is Nothing Then
      oNS.AddStore strPST
      bPST_eingebunden = True
      Set oStore = Kalender_PST_Store(oNS, strPST)
      End If
   If oStore Is Nothing Then
      DoCmd.Hourglass False
      Call Erfolgsmeldung(2, "Fehler: Die Datei " & strPST & " konnte nicht in Outlook geöffnet werden.", 2, True, False)
      GoTo sprAusstieg
      End If
   Call Kal_Store_Kalender(oStore, colOrdner)
   Else
   For Each oStore In oNS.Stores
       Call Kal_Store_Kalender(oStore, colOrdner)
       Next oStore
   strStandard = Kal_Standardkalender(oNS)
   End If
DoCmd.Hourglass False

If colOrdner.count = 0 Then
   Call Meldung("Es wurde kein Kalender gefunden.", vbExclamation, strTitel)
   GoTo sprAusstieg
   End If


'Bei mehreren Kalendern nachfragen (vorgeschlagen wird der Standardkalender)
lngAuswahl = 1
If colOrdner.count > 1 Then
   strText = vbNullString
   For i = 1 To colOrdner.count
       strText = strText & vbCrLf & "  " & i & ": " & colOrdner(i).FolderPath & " (" & colOrdner(i).Items.count & " Einträge)"
       If Len(strStandard) > 0 And colOrdner(i).EntryID = strStandard Then lngAuswahl = i
       Next i
   strText = Eingabe("Es gibt mehrere Kalender:" & vbCrLf & strText & vbCrLf & vbCrLf & _
                     "Aus welchem Kalender sollen die Termine eingelesen werden? (Nummer)", strTitel, CStr(lngAuswahl))
   If Len(Trim$(strText)) = 0 Then GoTo sprAusstieg
   If IsNumeric(strText) = False Then GoTo sprUngültig
   lngAuswahl = CLng(strText)
   If lngAuswahl < 1 Or lngAuswahl > colOrdner.count Then GoTo sprUngültig
   End If
Set oOrdner = colOrdner(lngAuswahl)


'Zeitraum: alle Termine oder ab einem Datum (Serien, die bis dahin noch laufen, zählen mit)
strText = Trim$(Eingabe("Ab welchem Datum sollen Termine eingelesen werden?" & vbCrLf & vbCrLf & _
                        "Datum im Format TT.MM.JJJJ; leer lassen: alle Termine", strTitel, vbNullString))
If Len(strText) > 0 Then
   If IsDate(strText) = False Then GoTo sprUngültig
   dAb = DateValue(CDate(strText))
   bAb = True
   End If


'Optional eine Person, die mit allen eingelesenen Terminen verknüpft wird
strText = Trim$(Eingabe("Mit welcher Person sollen alle eingelesenen Termine zusätzlich verknüpft werden?" & vbCrLf & vbCrLf & _
                        "ID der Person (Pers_ID); leer lassen: keine", strTitel, vbNullString))
If Len(strText) > 0 Then
   If strText Like "*[!0-9]*" Or Len(strText) > 9 Then GoTo sprUngültig
   lngPers_ID = CLng(strText)
   If SPCount("Pers_ID", "Personen", "Pers_ID=" & lngPers_ID) = 0 Then
      Call Meldung("Eine Person mit der ID " & lngPers_ID & " gibt es nicht. Es wurde nichts eingelesen.", vbExclamation, strTitel)
      GoTo sprAusstieg
      End If
   If Meldung("Sollen alle eingelesenen Termine mit " & Pers_Name_zu_ID(lngPers_ID) & " (ID " & lngPers_ID & ") verknüpft werden?" & _
              vbCrLf & vbCrLf & "Nein: abbrechen", vbYesNo + vbQuestion, strTitel) <> vbYes Then GoTo sprAusstieg
   End If


'Vergleichslisten laden: Typen (Katalog 45), schon vorhandene Termine, E-Mail-Adressen der
'Personen und die eigenen Adressen in Outlook
DoCmd.Hourglass True
Set dicTyp = CreateObject("Scripting.Dictionary")
Set dicFehlend = CreateObject("Scripting.Dictionary")
Set dicUID = CreateObject("Scripting.Dictionary")
Set dicMail = CreateObject("Scripting.Dictionary")
Set dicEigen = CreateObject("Scripting.Dictionary")
Call Kalender_Typen_laden(dicTyp)

Set rst = SPRecordset("Prod_Aufruf_Kalender_UIDs", 0)
Do Until rst.EOF
   If dicUID.Exists(CStr(rst.Fields("Kal_UID").Value)) = False Then dicUID.Add CStr(rst.Fields("Kal_UID").Value), 1
   rst.MoveNext
   Loop
rst.Close

Set rst = SPRecordset("Prod_Aufruf_Kalender_Mailadressen", 0)
Do Until rst.EOF
   If dicMail.Exists(CStr(rst.Fields("Email_Adresse").Value)) = False Then
      dicMail.Add CStr(rst.Fields("Email_Adresse").Value), rst.Fields("Pers_ID").Value
      End If
   rst.MoveNext
   Loop
rst.Close
Set rst = Nothing

Call Kal_Eigene_Adressen(oNS, dicEigen)


'*** 1. Durchlauf: alle Termine lesen und prüfen ***
Set colTermine = New Collection
Set oItems = oOrdner.Items

For i = 1 To oItems.count

    Select Case Kal_Outlook_Termin(oItems.Item(i), dicMail, dicEigen, dicTermin)
           Case 0
                GoTo sprNächsterTermin          'kein Termin (z. B. eine Notiz im Kalender)
           Case 2
                lngUnlesbar = lngUnlesbar + 1
                GoTo sprNächsterTermin
           End Select

    'Schon im Kalender?
    If Len(dicTermin("UID")) > 0 Then
       If dicUID.Exists(dicTermin("UID")) = True Then
          lngVorhanden = lngVorhanden + 1
          GoTo sprNächsterTermin
          End If
       ElseIf SPCount("Kal_ID", "Kalender", "Kal_Beginn_Datum='" & SQLDatum(dicTermin("Beginn_Datum")) & "' AND Kal_Titel=N'" & _
                      Replace(dicTermin("Titel"), "'", "''") & "'") > 0 Then
       lngVorhanden = lngVorhanden + 1
       GoTo sprNächsterTermin
       End If

    'Älter als der gewählte Zeitraum?
    If bAb = True Then
       If dicTermin("Serie") = 1 Then
          If IsNull(dicTermin("Serienende")) = False Then
             If dicTermin("Serienende") < dAb Then lngÄlter = lngÄlter + 1: GoTo sprNächsterTermin
             End If
          ElseIf dicTermin("Ende_Datum") < dAb Then
          lngÄlter = lngÄlter + 1
          GoTo sprNächsterTermin
          End If
       End If

    'Kategorie, die es als Typ noch nicht gibt
    If Len(dicTermin("Kategorie")) > 0 Then
       If dicTyp.Exists(LCase$(dicTermin("Kategorie"))) = False And dicFehlend.Exists(LCase$(dicTermin("Kategorie"))) = False Then
          dicFehlend.Add LCase$(dicTermin("Kategorie")), dicTermin("Kategorie")
          End If
       End If

    If dicTermin("Serie") = 1 Then lngSerien = lngSerien + 1
    If dicTermin("Serie_unbekannt") = True Then lngOhneSerie = lngOhneSerie + 1
    If Len(dicTermin("UID")) > 0 Then dicUID.Add dicTermin("UID"), 1      'derselbe Termin in einem Lauf nur einmal
    colTermine.Add dicTermin

sprNächsterTermin:
    If i Mod 100 = 0 Then SysCmd acSysCmdSetStatus, "Termine aus Outlook lesen: " & i & " von " & oItems.count
    Next i

SysCmd acSysCmdClearStatus
DoCmd.Hourglass False


If colTermine.count = 0 Then
   Call Meldung("Im Kalender wurden keine neuen Termine gefunden" & _
                IIf(lngVorhanden > 0, " (" & lngVorhanden & " Termine stehen bereits im Kalender)", vbNullString) & _
                IIf(lngÄlter > 0, " (" & lngÄlter & " Termine liegen vor dem " & Format(dAb, "dd.mm.yyyy") & ")", vbNullString) & ".", _
                vbInformation, strTitel)
   GoTo sprAusstieg
   End If


'Fehlende Typen: anlegen, ohne sie einlesen oder abbrechen
If dicFehlend.count > 0 Then
   strText = vbNullString
   For Each varSchlüssel In dicFehlend.Keys
       strText = strText & vbCrLf & "  " & dicFehlend(varSchlüssel)
       Next varSchlüssel
   Select Case Meldung("Folgende Outlook-Kategorien gibt es im Katalog 45 ""Kalender: Typ"" noch nicht:" & vbCrLf & strText & vbCrLf & vbCrLf & _
                       "Ja: im Katalog anlegen und als Typ übernehmen" & vbCrLf & _
                       "Nein: Termine ohne diese Typen einlesen", vbYesNoCancel + vbQuestion, strTitel)
          Case vbYes
               lngWert = Nz(SPMax("Kat_Wert", "Katalogwerte", "Kat_Schlüssel=45"), 0)
               For Each varSchlüssel In dicFehlend.Keys
                   lngWert = (lngWert \ 10) * 10 + 10
                   If SPAktionsabfrage("Prod_Insert_Katalogwerte", 1, 45, lngWert, vbNullString, CStr(dicFehlend(varSchlüssel)), _
                                       vbNullString, 0, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
                   Next varSchlüssel
               Call Kalender_Typen_laden(dicTyp)
          Case vbNo
               'Die Termine werden ohne Typ eingelesen
          Case Else
               GoTo sprAusstieg
          End Select
   End If


'Rückfrage vor dem Einlesen
Select Case Meldung(colTermine.count & " Termine werden in den Kalender eingelesen" & _
                    IIf(lngSerien > 0, ", davon " & lngSerien & " Serien", vbNullString) & "." & _
                    IIf(lngVorhanden > 0, vbCrLf & lngVorhanden & " Termine stehen bereits im Kalender und werden übersprungen.", vbNullString) & _
                    IIf(lngÄlter > 0, vbCrLf & lngÄlter & " Termine liegen vor dem " & Format(dAb, "dd.mm.yyyy") & ".", vbNullString) & _
                    IIf(lngUnlesbar > 0, vbCrLf & lngUnlesbar & " Einträge konnten nicht gelesen werden.", vbNullString) & _
                    IIf(lngOhneSerie > 0, vbCrLf & lngOhneSerie & " Serien haben ein Muster, das Munus nicht kennt; sie werden als " & _
                        "Einzeltermin eingelesen (mit Hinweis in der Beschreibung).", vbNullString) & _
                    vbCrLf & vbCrLf & "Jetzt einlesen?", vbYesNo + vbQuestion, strTitel)
       Case vbNo
            GoTo sprAusstieg
       End Select


'*** 2. Durchlauf: Termine anlegen, Personen verknüpfen, Ausnahmen der Serien vermerken ***
DoCmd.Hourglass True
For Each varTermin In colTermine
    Set dicTermin = varTermin

    lngKal_ID = Kal_Outlook_anlegen(dicTermin, CStr(dicTermin("UID")), dicTyp)
    If lngKal_ID = 0 Then
       DoCmd.Hourglass False
       Call Erfolgsmeldung(2, "Fehler beim Anlegen des Termins '" & dicTermin("Titel") & "' vom " & Format(dicTermin("Beginn_Datum"), "dd.mm.yyyy") & _
                           ". " & lngTermine & " Termine wurden bis dahin eingelesen.", 2, True, False)
       GoTo sprAusstieg
       End If
    lngTermine = lngTermine + 1
    lngVerknüpfungen = lngVerknüpfungen + Kal_Personen_verknüpfen(lngKal_ID, Kal_Personen_mit(CStr(dicTermin("Personen")), lngPers_ID))

    If dicTermin("Serie") = 1 Then
       For Each varAusnahme In dicTermin("Ausnahmen")
           Set dicAusnahme = varAusnahme
           lngNeu = 0
           If dicAusnahme.Exists("Termin") = True Then
              'Geänderter Termin: als Einzeltermin anlegen
              Set dicGeändert = dicAusnahme("Termin")
              lngNeu = Kal_Outlook_anlegen(dicGeändert, IIf(Len(dicTermin("UID")) > 0, _
                                           Left$(dicTermin("UID") & "|" & Format(dicAusnahme("Datum"), "yyyymmdd"), 800), vbNullString), dicTyp)
              If lngNeu > 0 Then
                 lngTermine = lngTermine + 1
                 lngVerknüpfungen = lngVerknüpfungen + Kal_Personen_verknüpfen(lngNeu, Kal_Personen_mit(CStr(dicGeändert("Personen")), lngPers_ID))
                 End If
              End If
           If SPAktionsabfrage("Prod_Insert_KalAusnahme", 1, lngKal_ID, SQLDatum(dicAusnahme("Datum")), TempVars("Benutzer_ID").Value, _
                               IIf(lngNeu > 0, lngNeu, Null), 0) > 0 Then
              lngAusnahmen = lngAusnahmen + 1
              Else
              lngAbweichung = lngAbweichung + 1        'der Termin passt nicht zum Muster der Serie
              End If
           Next varAusnahme
       End If

    If lngTermine Mod 50 = 0 Then SysCmd acSysCmdSetStatus, "Termine einlesen: " & lngTermine
    Next varTermin
SysCmd acSysCmdClearStatus
DoCmd.Hourglass False


'Die Kalendereinträge im Hauptmenü und im Person Menü neu laden
Call Kalenderlisten_aktualisieren

Call Erfolgsmeldung(2, lngTermine & " Termine eingelesen" & IIf(lngAusnahmen > 0, ", " & lngAusnahmen & " Ausnahmen in Serien", vbNullString) & _
                    ", " & lngVerknüpfungen & " Personen verknüpft" & _
                    IIf(lngVorhanden > 0, ", " & lngVorhanden & " bereits vorhandene Termine übersprungen", vbNullString) & _
                    IIf(lngAbweichung > 0, ", " & lngAbweichung & " Ausnahmen passten nicht zum Muster ihrer Serie", vbNullString) & ".", 0, True, False)

Kalender_Outlookimport = True


sprAusstieg:
DoCmd.Hourglass False
SysCmd acSysCmdClearStatus
If bPST_eingebunden = True Then Call Kalender_PST_entfernen(oNS, strPST)
Set oItems = Nothing
Set oOrdner = Nothing
Set oStore = Nothing
Set colOrdner = Nothing
Set colTermine = Nothing
Set oNS = Nothing
Exit Function

sprUngültig:
Call Meldung("Die Eingabe '" & strText & "' ist ungültig. Es wurde nichts eingelesen.", vbExclamation, strTitel)
GoTo sprAusstieg

sprFehler:
DoCmd.Hourglass False
Kalender_Outlookimport = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Kalender_Outlookimport")
If bPST_eingebunden = True Then Call Kalender_PST_entfernen(oNS, strPST)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_PST_Store
' Datum          : 04.12.2026
' Beschreibung   : Sucht die in Outlook eingebundene Datendatei strPST (Nothing, falls sie nicht
'                  eingebunden ist)
'---------------------------------------------------------------------------------------
'
Public Function Kalender_PST_Store(oNS As Object, strPST As String) As Object

Dim oStore As Object
Dim strPfad As String

'Bewusst ohne Fehlermeldung: Postfächer auf dem Server haben keinen Dateipfad
On Error Resume Next

For Each oStore In oNS.Stores
    strPfad = vbNullString
    strPfad = oStore.FilePath
    If StrComp(strPfad, strPST, vbTextCompare) = 0 Then
       Set Kalender_PST_Store = oStore
       Exit Function
       End If
    Next oStore

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Kalender_PST_entfernen
' Datum          : 04.12.2026
' Beschreibung   : Nimmt die Datendatei strPST wieder aus Outlook heraus (die Datei bleibt)
'---------------------------------------------------------------------------------------
'
Public Sub Kalender_PST_entfernen(oNS As Object, strPST As String)

Dim oStore As Object

'Bewusst ohne Fehlermeldung: ist die Datei schon entfernt oder Outlook geschlossen, bleibt nichts zu tun
On Error Resume Next

If oNS Is Nothing Then Exit Sub
Set oStore = Kalender_PST_Store(oNS, strPST)
If Not oStore Is Nothing Then oNS.RemoveStore oStore.GetRootFolder

End Sub



'---------------------------------------------------------------------------------------
' Hilfsfunktionen für den Outlookimport
'---------------------------------------------------------------------------------------
'
'Alle Kalenderordner unterhalb eines Ordners sammeln
Private Sub Kal_Kalenderordner(oOrdner As Object, colOrdner As Collection)

Dim oUnterordner As Object
Dim lngArt As Long

'Bewusst ohne Fehlermeldung: nicht erreichbare Ordner (z. B. getrennte freigegebene Postfächer) werden übergangen
On Error Resume Next

lngArt = -1
lngArt = oOrdner.DefaultItemType
If lngArt = 1 Then colOrdner.Add oOrdner          '1 = olAppointmentItem

For Each oUnterordner In oOrdner.Folders
    Call Kal_Kalenderordner(oUnterordner, colOrdner)
    Next oUnterordner

End Sub


'Kalenderordner eines Postfachs bzw. einer Datendatei sammeln (Öffentliche Ordner nicht)
Private Sub Kal_Store_Kalender(oStore As Object, colOrdner As Collection)

Dim oStamm As Object
Dim lngArt As Long

'Bewusst ohne Fehlermeldung: nicht erreichbare Postfächer (z. B. ohne Verbindung) werden übergangen
On Error Resume Next

lngArt = 3
lngArt = oStore.ExchangeStoreType
If lngArt = 2 Then Exit Sub                                      '2 = olExchangePublicFolder
Set oStamm = oStore.GetRootFolder
If Not oStamm Is Nothing Then Call Kal_Kalenderordner(oStamm, colOrdner)

End Sub


'Kennung des Standardkalenders (leer, falls es keinen gibt)
Private Function Kal_Standardkalender(oNS As Object) As String

'Bewusst ohne Fehlermeldung: ohne Standardkalender wird der erste Kalender vorgeschlagen
On Error Resume Next
Kal_Standardkalender = oNS.GetDefaultFolder(9).EntryID            '9 = olFolderCalendar

End Function


'Eigene Adressen (Konten in Outlook): eigene Termine sollen nicht mit der eigenen Person verknüpft werden
Private Sub Kal_Eigene_Adressen(oNS As Object, dicEigen As Object)

Dim oKonto As Object
Dim strAdresse As String

'Bewusst ohne Fehlermeldung: Konten ohne SMTP-Adresse werden übergangen
On Error Resume Next

For Each oKonto In oNS.Accounts
    strAdresse = vbNullString
    strAdresse = LCase$(Trim$(oKonto.SmtpAddress))
    If Len(strAdresse) > 0 Then
       If dicEigen.Exists(strAdresse) = False Then dicEigen.Add strAdresse, 1
       End If
    Next oKonto

End Sub


'SMTP-Adresse eines Teilnehmers (klein geschrieben; leer, wenn Outlook sie nicht auflösen kann)
Private Function Kal_SMTP(oEmpfänger As Object) As String

Dim oEintrag As Object
Dim strArt As String
Dim strAdresse As String

'Bewusst ohne Fehlermeldung: Adressen, die Outlook nicht auflösen kann, bleiben leer
On Error Resume Next

Set oEintrag = oEmpfänger.AddressEntry
If Not oEintrag Is Nothing Then strArt = oEintrag.Type
If strArt = "EX" Then strAdresse = oEintrag.GetExchangeUser.PrimarySmtpAddress
If Len(strAdresse) = 0 Then strAdresse = oEmpfänger.Address
If InStr(strAdresse, "@") = 0 Then strAdresse = vbNullString

Kal_SMTP = LCase$(Trim$(strAdresse))

End Function


'Einen Outlook-Eintrag lesen: 0 = kein Termin, 1 = gelesen (dicTermin), 2 = nicht lesbar
Private Function Kal_Outlook_Termin(oItem As Object, dicMail As Object, dicEigen As Object, dicTermin As Object) As Integer

Dim oMuster As Object
Dim oAusnahme As Object
Dim colAusnahmen As Collection
Dim dicAusnahme As Object
Dim dicGeändert As Object
Dim lngDauer As Long

On Error GoTo sprUnlesbar

Set dicTermin = Nothing
If oItem.Class <> 26 Then Exit Function                    '26 = olAppointment

Set dicTermin = CreateObject("Scripting.Dictionary")
dicTermin("UID") = Left$(Nz(oItem.GlobalAppointmentID, vbNullString), 800)
Call Kal_Outlook_Felder(oItem, dicTermin, dicMail, dicEigen)

dicTermin("Serie") = 0
dicTermin("Serie_unbekannt") = False
dicTermin("Muster") = Null
dicTermin("Intervall") = Null
dicTermin("Tage") = Null
dicTermin("Tag") = Null
dicTermin("Monat") = Null
dicTermin("Instanz") = Null
dicTermin("Serienende") = Null
Set colAusnahmen = New Collection
Set dicTermin("Ausnahmen") = colAusnahmen

If oItem.IsRecurring = True Then
   Set oMuster = oItem.GetRecurrencePattern
   If Kal_Outlook_Serie(oMuster, dicTermin) = True Then
      'Die Serie beginnt mit dem ersten Termin; jeder Termin dauert so viele Tage wie dieser
      lngDauer = DateDiff("d", dicTermin("Beginn_Datum"), dicTermin("Ende_Datum"))
      dicTermin("Beginn_Datum") = DateValue(oMuster.PatternStartDate)
      dicTermin("Ende_Datum") = DateAdd("d", lngDauer, dicTermin("Beginn_Datum"))
      dicTermin("Serie") = 1
      If oMuster.NoEndDate = False Then dicTermin("Serienende") = DateValue(oMuster.PatternEndDate)

      'Ausnahmen: ausgefallene und geänderte Termine
      For Each oAusnahme In oMuster.Exceptions
          Set dicAusnahme = CreateObject("Scripting.Dictionary")
          dicAusnahme("Datum") = DateValue(oAusnahme.OriginalDate)
          If oAusnahme.Deleted = False Then
             Set dicGeändert = CreateObject("Scripting.Dictionary")
             Call Kal_Outlook_Felder(oAusnahme.AppointmentItem, dicGeändert, dicMail, dicEigen)
             Set dicAusnahme("Termin") = dicGeändert
             End If
          colAusnahmen.Add dicAusnahme
          Next oAusnahme
      Else
      'Muster, das Munus nicht abbilden kann: als Einzeltermin mit Hinweis
      dicTermin("Serie_unbekannt") = True
      dicTermin("Beschreibung") = "[Serie in Outlook: " & Kal_Outlook_Mustertext(oMuster) & "]" & _
                                  IIf(Len(dicTermin("Beschreibung")) > 0, vbCrLf & vbCrLf & dicTermin("Beschreibung"), vbNullString)
      End If
   End If

Kal_Outlook_Termin = 1
Exit Function

sprUnlesbar:
'Beschädigte oder nicht lesbare Einträge werden gezählt und übersprungen (keine Fehlermeldung)
If Fehler_Entwickler() = True Then Stop: Resume
Kal_Outlook_Termin = 2

End Function


'Die Felder eines Termins bzw. eines geänderten Termins einer Serie lesen
Private Sub Kal_Outlook_Felder(oItem As Object, dic As Object, dicMail As Object, dicEigen As Object)

Dim oEmpfänger As Object
Dim dStart As Date
Dim dEnde As Date
Dim strTitel As String
Dim strBeschreibung As String
Dim strAdresse As String
Dim strPersonen As String
Dim varKategorie As Variant

dStart = oItem.Start
dEnde = oItem.End
If dEnde < dStart Then dEnde = dStart

dic("Beginn_Datum") = DateValue(dStart)
If oItem.AllDayEvent = True Then
   'Ganztägige Termine enden in Outlook um 0:00 Uhr des Folgetags
   dic("Ganzer_Tag") = 1
   dic("Beginn_Zeit") = Null
   dic("Ende_Zeit") = Null
   If DateValue(dEnde) > DateValue(dStart) And TimeValue(dEnde) = 0 Then
      dic("Ende_Datum") = DateAdd("d", -1, DateValue(dEnde))
      Else
      dic("Ende_Datum") = DateValue(dEnde)
      End If
   Else
   dic("Ganzer_Tag") = 0
   dic("Beginn_Zeit") = TimeValue(dStart)
   dic("Ende_Datum") = DateValue(dEnde)
   dic("Ende_Zeit") = TimeValue(dEnde)
   End If

'Titel (bis 100 Zeichen; längere Titel vollständig in die Beschreibung) und Beschreibung
strTitel = Trim$(Replace(Replace(Nz(oItem.Subject, vbNullString), vbCr, " "), vbLf, " "))
strBeschreibung = Trim$(Nz(oItem.Body, vbNullString))
If Len(strBeschreibung) > 20000 Then strBeschreibung = Left$(strBeschreibung, 20000) & " ..."
If Len(strTitel) = 0 Then strTitel = "(ohne Titel)"
If Len(strTitel) > 100 Then
   strBeschreibung = strTitel & IIf(Len(strBeschreibung) > 0, vbCrLf & vbCrLf & strBeschreibung, vbNullString)
   strTitel = Left$(strTitel, 97) & "..."
   End If
dic("Titel") = strTitel
dic("Beschreibung") = strBeschreibung
dic("Ort") = Left$(Trim$(Nz(oItem.Location, vbNullString)), 255)

'Erste Kategorie (Outlook trennt sie je nach Ländereinstellung mit Komma oder Semikolon)
dic("Kategorie") = vbNullString
For Each varKategorie In Split(Replace(Nz(oItem.Categories, vbNullString), ";", ","), ",")
    If Len(Trim$(varKategorie)) > 0 Then
       dic("Kategorie") = Trim$(varKategorie)
       Exit For
       End If
    Next varKategorie

'Teilnehmer, deren Adresse genau einer Person gehört (ohne die eigenen Adressen)
For Each oEmpfänger In oItem.Recipients
    strAdresse = Kal_SMTP(oEmpfänger)
    If Len(strAdresse) > 0 Then
       If dicEigen.Exists(strAdresse) = False And dicMail.Exists(strAdresse) = True Then
          If InStr(";" & strPersonen & ";", ";" & dicMail(strAdresse) & ";") = 0 Then strPersonen = strPersonen & ";" & dicMail(strAdresse)
          End If
       End If
    Next oEmpfänger
dic("Personen") = Mid$(strPersonen, 2)

End Sub


'Serienmuster aus Outlook (RecurrencePattern) übernehmen; Falsch, wenn Munus es nicht abbilden kann
Private Function Kal_Outlook_Serie(oMuster As Object, dic As Object) As Boolean

Dim lngIntervall As Long
Dim lngTage As Long

lngIntervall = oMuster.Interval
If lngIntervall < 1 Then lngIntervall = 1
lngTage = oMuster.DayOfWeekMask

Select Case oMuster.RecurrenceType

       Case 0      'olRecursDaily: alle n Tage oder an bestimmten Wochentagen (z. B. jeden Werktag)
            If lngTage <> 0 And lngTage <> 127 Then
               dic("Muster") = 20
               dic("Intervall") = 1
               dic("Tage") = lngTage
               Else
               dic("Muster") = 10
               dic("Intervall") = lngIntervall
               End If

       Case 1      'olRecursWeekly
            If lngTage = 0 Then lngTage = 2 ^ (Weekday(dic("Beginn_Datum"), vbSunday) - 1)
            dic("Muster") = 20
            dic("Intervall") = lngIntervall
            dic("Tage") = lngTage

       Case 2      'olRecursMonthly: am n-ten Tag
            dic("Muster") = 30
            dic("Intervall") = lngIntervall
            dic("Tag") = oMuster.DayOfMonth

       Case 3      'olRecursMonthNth: am n-ten bzw. letzten Wochentag (nur ein Wochentag)
            If Kal_ein_Wochentag(lngTage) = False Then Exit Function
            dic("Muster") = 31
            dic("Intervall") = lngIntervall
            dic("Tage") = lngTage
            dic("Instanz") = oMuster.Instance

       Case 5, 6   'olRecursYearly, olRecursYearNth (Outlook zählt das Intervall teils in Monaten)
            If lngIntervall >= 12 And lngIntervall Mod 12 = 0 Then lngIntervall = lngIntervall \ 12
            dic("Intervall") = lngIntervall
            dic("Monat") = oMuster.MonthOfYear
            If oMuster.RecurrenceType = 5 Then
               dic("Muster") = 40
               dic("Tag") = oMuster.DayOfMonth
               Else
               If Kal_ein_Wochentag(lngTage) = False Then Exit Function
               dic("Muster") = 41
               dic("Tage") = lngTage
               dic("Instanz") = oMuster.Instance
               End If

       Case Else
            Exit Function

       End Select

Kal_Outlook_Serie = True

End Function


'Genau ein Wochentag gesetzt?
Private Function Kal_ein_Wochentag(lngTage As Long) As Boolean

Select Case lngTage
       Case 1, 2, 4, 8, 16, 32, 64: Kal_ein_Wochentag = True
       End Select

End Function


'Kurzer Text zu einem Serienmuster, das Munus nicht abbilden kann
Private Function Kal_Outlook_Mustertext(oMuster As Object) As String

Kal_Outlook_Mustertext = "Muster " & oMuster.RecurrenceType & ", Intervall " & oMuster.Interval & ", Wochentage " & _
                         oMuster.DayOfWeekMask & ", Instanz " & oMuster.Instance & ", ab " & Format(oMuster.PatternStartDate, "dd.mm.yyyy") & _
                         IIf(oMuster.NoEndDate = True, vbNullString, ", bis " & Format(oMuster.PatternEndDate, "dd.mm.yyyy"))

End Function


'Einen gelesenen Termin im Kalender anlegen; Rückgabe Kal_ID (0 bei einem Fehler)
Private Function Kal_Outlook_anlegen(dic As Object, ByVal strUID As String, dicTyp As Object) As Long

Dim varTyp As Variant
Dim varSerie As Variant

varTyp = Null
If Len(dic("Kategorie")) > 0 Then
   If dicTyp.Exists(LCase$(dic("Kategorie"))) = True Then varTyp = dicTyp(LCase$(dic("Kategorie")))
   End If

varSerie = 0
If dic.Exists("Serie") = True Then varSerie = dic("Serie")

If varSerie = 1 Then
   Kal_Outlook_anlegen = SPAktionsabfrage("Prod_Insert_Kalender", 1, strUID, CStr(dic("Titel")), SQLDatum(dic("Beginn_Datum")), _
                                          SQLZeit(dic("Beginn_Zeit")), SQLDatum(dic("Ende_Datum")), SQLZeit(dic("Ende_Zeit")), _
                                          dic("Ganzer_Tag"), 1, dic("Muster"), dic("Intervall"), dic("Tage"), Null, _
                                          SQLDatum(dic("Serienende")), CNullString(dic("Beschreibung")), 1, TempVars("Benutzer_ID").Value, 1, _
                                          varTyp, 0, CNullString(dic("Ort")), dic("Tag"), dic("Monat"), dic("Instanz"))
   Else
   Kal_Outlook_anlegen = SPAktionsabfrage("Prod_Insert_Kalender", 1, strUID, CStr(dic("Titel")), SQLDatum(dic("Beginn_Datum")), _
                                          SQLZeit(dic("Beginn_Zeit")), SQLDatum(dic("Ende_Datum")), SQLZeit(dic("Ende_Zeit")), _
                                          dic("Ganzer_Tag"), 0, Null, Null, Null, Null, Null, CNullString(dic("Beschreibung")), 1, _
                                          TempVars("Benutzer_ID").Value, 1, varTyp, 0, CNullString(dic("Ort")))
   End If

End Function


'Liste der Pers_IDs (mit Semikolon getrennt) um eine weitere Person ergänzen (0: keine)
Private Function Kal_Personen_mit(ByVal strPersonen As String, lngPers_ID As Long) As String

Kal_Personen_mit = strPersonen
If lngPers_ID = 0 Then Exit Function
If InStr(";" & strPersonen & ";", ";" & lngPers_ID & ";") > 0 Then Exit Function
Kal_Personen_mit = IIf(Len(strPersonen) > 0, strPersonen & ";", vbNullString) & lngPers_ID

End Function


'Personen (Pers_IDs mit Semikolon getrennt) mit einem Termin verknüpfen; Rückgabe: Anzahl
Private Function Kal_Personen_verknüpfen(lngKal_ID As Long, ByVal strPersonen As String) As Long

Dim varPers As Variant

For Each varPers In Split(strPersonen, ";")
    If Len(varPers) > 0 Then
       If SPAktionsabfrage("Prod_Insert_KalVerknüpfung", 1, lngKal_ID, CLng(varPers), TempVars("Benutzer_ID").Value, 1) > 0 Then
          Kal_Personen_verknüpfen = Kal_Personen_verknüpfen + 1
          End If
       End If
    Next varPers

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Kalenderlisten_aktualisieren
' Datum          : 03.12.2026
' Beschreibung   : Lädt die Listen der Kalendereinträge im Hauptmenü und im Person Menü
'                  (Reiter Termine) neu, soweit die Menüs geöffnet sind
'---------------------------------------------------------------------------------------
'
Public Sub Kalenderlisten_aktualisieren()
On Error GoTo sprFehler

If isloaded("Hauptmenü") = True Then Forms("Hauptmenü").Unterformular_Kalendereinträge.Form.Requery
If isloaded("Person Menü") = True Then Forms("Person Menü").Person_Unterformular_Termine.Form.Requery

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Kalender_Modul", "Kalenderlisten_aktualisieren")

End Sub



'---------------------------------------------------------------------------------------
' Hilfsfunktionen für den Excelimport
'---------------------------------------------------------------------------------------
'
'Typen aus Katalog 45 laden: Klartext in Kleinbuchstaben -> Katalogwert
Private Sub Kalender_Typen_laden(dicTyp As Object)

Dim rst As DAO.Recordset

dicTyp.RemoveAll
Set rst = SPRecordset("Prod_Aufruf_Katalogwerte", 1, 1, 45)
Do Until rst.EOF
   If dicTyp.Exists(LCase$(Trim$(rst.Fields("Kat_Klartext").Value))) = False Then
      dicTyp.Add LCase$(Trim$(rst.Fields("Kat_Klartext").Value)), rst.Fields("Kat_Wert").Value
      End If
   rst.MoveNext
   Loop
rst.Close
Set rst = Nothing

End Sub


'Wert einer Spalte (0 = A); fehlt die Spalte, ergibt sich Null
Private Function Kal_Excel_Feld(rst As ADODB.Recordset, intSpalte As Integer) As Variant

If intSpalte < rst.Fields.count Then
   Kal_Excel_Feld = rst.Fields(intSpalte).Value
   Else
   Kal_Excel_Feld = Null
   End If

End Function


'Datum aus einer Excelzelle lesen: Datum, Text "TT.MM.JJJJ" oder Excel-Seriennummer
Private Function Kal_Excel_Datum(varWert As Variant, dDatum As Date) As Boolean

If IsNull(varWert) Then Exit Function

If VarType(varWert) = vbDate Then
   dDatum = varWert
   Kal_Excel_Datum = True
   ElseIf IsDate(varWert) = True Then
   dDatum = CDate(varWert)
   Kal_Excel_Datum = True
   ElseIf IsNumeric(varWert) = True Then
   'Excel-Seriennummer (Jahreszahlen allein sind kein Datum)
   If CDbl(varWert) >= 3000 And CDbl(varWert) < 2958466 Then
      dDatum = CDate(Int(CDbl(varWert)))
      Kal_Excel_Datum = True
      End If
   End If

End Function


'Fehlerliste für die Meldung kürzen
Private Function Kalender_Fehlerliste(strFehler As String, intMax As Integer) As String

Dim varZeilen As Variant
Dim i As Integer

varZeilen = Split(Mid$(strFehler, 3), vbCrLf)
For i = 0 To UBound(varZeilen)
    If i >= intMax Then
       Kalender_Fehlerliste = Kalender_Fehlerliste & vbCrLf & "... und " & UBound(varZeilen) - intMax + 1 & " weitere"
       Exit Function
       End If
    Kalender_Fehlerliste = Kalender_Fehlerliste & vbCrLf & varZeilen(i)
    Next i

End Function
