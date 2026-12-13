Option Compare Database
Option Explicit


Public strBerichtAusgabename As String



'---------------------------------------------------------------------------------------
' Prozedur       : Berichterstellung
' Autor          : Stefan Bauer
' Datum          : 09.11.2014
' Änderung       : 15.05.2019
' Beschreibung   : Standardprozedur // Erstellt einen Bericht anhand der übergebenen Parameter
'---------------------------------------------------------------------------------------
'
Public Function Berichterstellung(intBericht As Integer, intAusgabeart As Integer, _
                                  intErfolgsmeldung As Integer, _
                                  intID As Long, _
                                  strDateiname As String, _
                                  strÜberschrift As String, _
                                  strOpenArgs As String, _
                                  ParamArray varParameter() As Variant) As Boolean



Dim strDatumDateiname As String
Dim strFZ_Ort As String
Dim strFZ_Titel As String
Dim strGmd_Name As String
Dim strGmd_Ort As String
Dim strVER_Name As String
Dim strBerichtsname As String
Dim strDatenquelle As String
Dim strAusgabepfad As String
Dim strParameter As String
Dim bInhaltsprüfung As Boolean
Dim bSpezialdruck As Boolean


Dim rst As DAO.Recordset

On Error GoTo sprFehler


'Den Mauszeiger auf Sanduhr schalten
DoCmd.Hourglass True



'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)



'Fehler bei der ID abfangen
If intID = 0 Then GoTo sprFehler

'Variablen zurücksetzen
strBerichtAusgabename = vbNullString
bInhaltsprüfung = True

'Das Standardformat für den Beginn der Dateinamen festlegen
strDatumDateiname = Format(Date, "yyyy-mm-dd") & "_" & Format(Time, "hh.mm") & "_Uhr "
strDateiname = Sonderzeichen_entfernen(strDateiname)


'Menüs die geöffnet sind, müssen noch zwischengespeichert werden
Call Berichterstellung_Datenspeicherung_offene_Menüs(intBericht)



'Jetzt die Eckdaten für den Berichtskopf holen
Select Case intBericht
       
       'Es handelt sich um eine Liste einer einzelnen Freizeit
       Case 1 To 89
            Set rst = SPRecordset("Prod_Aufruf_Freizeit_Eckdaten", 1, intID)
            strFZ_Ort = rst.Fields("FZ_Ort").Value
            strFZ_Titel = rst.Fields("FZ_Titel").Value
            Set rst = Nothing
   
            'Dann noch die Berichtsdaten für den Berichtskopf von Freizeitlisten bereitstellen
            If SPRecordsource("Prod_Bericht_Freizeit_Übersicht", "_BK", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & "FZ Nr. " & intID & " - " & strDateiname & " " & _
                             Sonderzeichen_entfernen(strFZ_Titel & " " & strFZ_Ort)
                             
            'Den Ausgabepfad übernehmen, da er ggf. für andere Anmeldearten per E-Mail benötigt wird
            strBerichtAusgabename = strAusgabepfad
            
            'Die Standarddatenquelle bestimmen
            strDatenquelle = "ptProd_Bericht_Freizeitteilnehmer"
   
   
       'Aktueller Anmeldestand der zukünftigen Freizeiten
       Case 90 To 96
      
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & " " & strDateiname
          
   
       'Es handelt sich um eine Gemeindeliste
       Case 100 To 119
            Set rst = SPRecordset("Prod_Aufruf_Gemeinde_Eckdaten", 1, intID, 1)
            strGmd_Name = rst.Fields("Gmd_Name").Value
            strGmd_Ort = rst.Fields("Gmd_Ort").Value
            Set rst = Nothing
       
            'Dann noch die Berichtsdaten für den Berichtskopf von Gemeindelisten bereitstellen
            If SPRecordsource("Prod_Bericht_Gemeinde_Übersicht", "_BK", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(strGmd_Name & " " & strGmd_Ort)
       
       
       'Es handelt sich um eine globale Gemeindeliste
       Case 120 To 129
       
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um ein Übersichtsblatt eines Gemeindemitarbeiters
       Case 130
            
            'Falls nicht nur gedruckt oder in Vorschau aufgerufen wird - Link online stellen
            If intAusgabeart > 1 Then
               
               'Ohne Onlinestellung funktioniert der Link im Übersichtsblatt nicht - dann kein Übersichtsblatt
               If Funktion_Gemeindeverknüpfung_online(intID, intErfolgsmeldung) = False Then
                  Call Erfolgsmeldung(intErfolgsmeldung, "Die Angaben zur Gemeindemitarbeit sind nicht online. Das Übersichtsblatt wird nicht erstellt, weil der darin enthaltene Link nicht funktionieren würde.", 1, True, False, vbExclamation, "Übersichtsblatt Gemeindemitarbeit nicht erstellt")
                  GoTo sprAusstieg
                  End If
               End If

            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " (" & intID & ")"
       
       
       'Es handelt sich um eine Liste eines Verbands (intID = Verband)
       Case 150 To 159
            Set rst = SPRecordset("Prod_Bericht_VER_Übersicht", 1, intID, strÜberschrift)
            strVER_Name = rst.Fields("VER_Name").Value
            Set rst = Nothing
            
            'Dann noch die Berichtsdaten für den Berichtskopf bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & strVER_Name
            
            
       'Es handelt sich um eine übergeordnete Liste des eigenen Verbands oder eine Personenliste (331)
       Case 160 To 174, 331
            Set rst = SPRecordset("Prod_Bericht_VER_Übersicht", 1, TempVars("VER_ID").Value, strÜberschrift)
            strVER_Name = rst.Fields("VER_Name").Value
            Set rst = Nothing
            
            'Dann noch die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & strVER_Name


       'Es handelt sich um eine Liste einer Organisation
       Case 180 To 181
            
            'Dann noch die Berichtsdaten für den Berichtskopf von Organisationslisten bereitstellen
            If SPRecordsource("Prod_Bericht_Organisation_Übersicht", vbNullString, intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname

      
       'Es handelt sich um eine Freizeitanmeldung
       Case 200 To 201, 220 To 223, 226 To 249
            
            'Dann noch die Berichtsdaten für den Berichtskopf für Anmeldungen bereitstellen
            If SPRecordsource("Prod_Bericht_Anmeldung_Übersicht", "", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " (Nr. " & intID & ")"

       'Es handelt sich um einen reinen Formbrief
       Case 202
       
       
       'Es handelt sich um eine Anmeldebestätigung - QR-Code wird erstellt
       Case 203
            
            'Ggf. den QR-Code für die Überweisung hinzufügen
            strOpenArgs = QR_Anmeldung_Überweisung(intID)
            
            
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intID)
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value) & " (Nr. " & intID & ")"
            
            Set rst = Nothing
            
            
       'Es handelt sich um eine verbindliche / schriftliche Anmeldung
       Case 204
            
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intID)
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value) & " (Nr. " & intID & ")"
            
            'Den Ausgabepfad übernehmen, da er ggf. für andere Anmeldearten per E-Mail benötigt wird
            strBerichtAusgabename = strAusgabepfad
            
            'Den Bericht schon hier bestimmen, weil die Art der Freizeit verfügbar ist - zuletzt geändert am: 29.09.2019
            strBerichtsname = "Bericht Anmeldung " & rst.Fields("FZ_Art_Klartext").Value
            
            Set rst = Nothing
            
            
       'Es handelt sich um eine Anforderung oder Mahnung der Elternbestätigung, Wartelistenbestätigung oder Stornierung
       Case 205 To 216, 218 To 219, 223, 226, 228
            
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intID)
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value) & " (Nr. " & intID & ")"
            
            Set rst = Nothing
            
            
            
       'Es handelt sich um eine Bestätigung für den Zahlungseingang
       Case 217
            
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intID)
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value) & " (Nr. " & intID & ")"
            
            'Den Ausgabepfad übernehmen, da er ggf. für andere Anmeldearten per E-Mail benötigt wird
            strBerichtAusgabename = strAusgabepfad
            
            Set rst = Nothing
                      
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FB", intID, 201, strÜberschrift, , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            
            
       'Es handelt sich um ein Freizeitticket
       Case 224
            
            Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intID)
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname & " " & _
                             Sonderzeichen_entfernen(rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value) & " (Nr. " & intID & ")"
            
            'Den Ausgabepfad übernehmen, da er ggf. für andere Anmeldearten per E-Mail benötigt wird
            strBerichtAusgabename = strAusgabepfad
            
            Set rst = Nothing
                      
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FT", intID, 201, strÜberschrift, , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            
            
       'Es handelt sich um ein Freizeitticket aus einer Wordvorlage
       Case 225
            strAusgabepfad = Externes_Freizeitticket(intAusgabeart, intErfolgsmeldung, intID)
            'Ohne Wordvorlage (Meldung kam schon) oder bei einem Fehler nicht weitermachen,
            'sonst ginge z. B. eine E-Mail ohne Anhang hinaus
            If strAusgabepfad = vbNullString Then
               DoCmd.Hourglass False
               Exit Function
               End If
            If intAusgabeart = 2 Or intAusgabeart = 4 Then intAusgabeart = 99
           
            
       'Es handelt sich um eine übergreifende Freizeitliste
       Case 250 To 274
            
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname

       
       'Es handelt sich um ein Übersichtsblatt, einen Adressaufkleber, eine Führungszeugnisanforderung oder ein Briefkuvert einer Person
       Case 300, 303 To 305
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um eine Event-, Freizeit- oder Schulungsliste einer Person
       Case 301
       
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_Person_Übersicht", "", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um ein Infoschreiben bzgl. der Datenschutz-Aussonderung oder um eine Datenschutz-Auskunft
       Case 307, 308
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
            
            'Die erforderlichen Texte holen und an den Formbrief übergeben
            Set rst = SPRecordset("Prod_Bericht_Datenschutz", 1, intID, intBericht, TempVars("Benutzer_ID").Value)
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FB", intID, 202, rst.Fields("Betreff").Value, rst.Fields("Ausgabetext").Value, TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Formbrief Verband"
            Set rst = Nothing
      
       
       'Es handelt sich um ein Namensschild für eine Person
       Case 309
      
       
       'Es handelt sich um ein Ausgabe aus dem Bereich Buchhaltung
       Case 400, 404, 406 To 409, 412 To 416, 418 To 419, 427
            
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift, _
                              "Zeitraum von " & Right(varParameter(0), 2) & "." & Mid(varParameter(0), 5, 2) & "." & Left(varParameter(0), 4) & _
                              " bis " & Right(varParameter(1), 2) & "." & Mid(varParameter(1), 5, 2) & "." & Left(varParameter(1), 4)) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um eine Spendenquittung einer Person
       Case 402
            
            'Die Berichtsdaten für die Einzelaufstellung bereitstellen
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_SL", intID, 424, "", "", _
               varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um einen Aufkleber mit der BU_ID
       Case 403
                        
                        
       'Es handelt sich um die Liste der Buchungskonten
       Case 411
            
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift, _
                              "(angezeigt werden nur aktive Buchungskonten)") = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname


       'Es handelt sich um eine Spendenquittung einer Organisation
       Case 421
            
            'Die Berichtsdaten für die Einzelaufstellung bereitstellen
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_SL", intID, 425, "", "", _
               varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       'Es handelt sich um eine Spendenquittung einer Gemeinde
       Case 423
            
            'Die Berichtsdaten für die Einzelaufstellung bereitstellen
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_SL", intID, 426, "", "", _
               varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname


       'Es handelt sich um die Liste der Logeinträge einer oder mehrerer Buchungen
       Case 498, 499
            
            'Die Berichtsdaten für den Berichtskopf von Verbands-Listen bereitstellen
            If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift, _
                              varParameter(0)) = "" Then GoTo sprFehler
            
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
           
           
       'Es handelt sich um ein Schulungszertifikat für die Grundlagenschulung Kinderschutz
       Case 500 To 505
           

       'Es handelt sich um eine Stundenliste / Datenbankrechnung
       Case 900, 903
       
            'Die Berichtsdaten für den Berichtskopf von Rechnungen bereitstellen
            If SPRecordsource("Prod_Bericht_Rechnung_Übersicht", "", intID, strÜberschrift) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
       
       
       Case Else
            GoTo sprFehler
            
       End Select
       


'Jetzt die restlichen Daten anhand der Berichtsart nachladen
Select Case intBericht

       'Teilnehmerliste (Standard ohne E-Mailadresse)
       Case Is = 1
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste"
       
       'Teilnehmerliste mit E-Mailadresse
       Case Is = 2
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 0, 300) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Email"
       
       'Teilnehmerliste im Jugendring-Format
       Case Is = 3
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Jugendring"
       
       'Teilnehmerliste mit Kreiszugehörigkeit
       Case Is = 4
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Wohnortkreis"
       
       'Teilnehmerliste mit Anmeldedatum
       Case Is = 5
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Anmeldedatum"
       
       'Warteliste der Freizeit
       Case Is = 6
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Warteliste"
       
       'Liste der gewählten Freizeitoptionen
       Case Is = 7
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, varParameter(0), varParameter(1), , , , varParameter(2), varParameter(3), TempVars("Benutzer_ID").Value)
            strBerichtsname = "Bericht Teilnehmerliste Zusatzoptionen"
            If strDatenquelle = vbNullString Then GoTo sprFehler
       
       'Teilnehmerliste Gruppenleiter
       Case Is = 8
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Gruppenleiter"
       
       'Teilnehmerliste Gruppenanmeldung
       Case Is = 9, 10
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "_GED", intID, 16, varParameter(0), 0, , , , 100, 200, TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, varParameter(0), 1) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Gruppenanmeldung"

       'Teilnehmerliste allen Angaben
       Case Is = 11
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 0, 300)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste alle Angaben"

       'Teilnehmerliste Barcode
       Case Is = 12
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Barcodes"

       'Teilnehmerliste oder Mitarbeiterliste mit Bezahldaten
       Case Is = 13, 60
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, 0, 0, Null, Null, Null, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste bezahlte Beträge"
            
       
       'Teilnehmerliste mit Bezahldaten
       Case Is = 14
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Anmeldung vor Ort"
              
       
       'Teilnehmerliste mit reduziertem Datenumfang
       Case Is = 17
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 0, 300) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste reduziert"
       
       
       'Infopaket für Freizeitleiter
       Case Is = 50

       'Mitarbeiterliste (Standard ohne E-Mailadresse)
       Case Is = 51
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste"

       'Mitarbeiterliste mit E-Mailadressen
       Case Is = 52
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Email"

       'Mitarbeiterliste im Jugendring-Format
       Case Is = 53
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Jugendring"

       '-- derzeit nicht belegt --
       Case Is = 54


       'Mitarbeiterliste mit erweiterten Informationen
       Case Is = 55
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Email FÜZ"
 
       'Schulungsliste der Mitarbeiter einer Freizeit
       Case Is = 56
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "_SL", intID, intBericht, 0, 0, 0, 0, varParameter(0)) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiter Schulungsliste"

       'Liste der gewählten Freizeitoptionen
       Case Is = 58
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Zusatzoptionen"
            strDatenquelle = "ptProd_Bericht_Freizeitmitarbeiter"
       
       'Liste der gewählten Qualifikationen der Mitarbeiter
       Case Is = 59
            If SPRecordsource("Prod_Bericht_Freizeitmitarbeiter", "", intID, intBericht, varParameter(0)) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Qualifikation"
            strDatenquelle = "ptProd_Bericht_Freizeitmitarbeiter"
       
       'Mitarbeiterliste mit allen Angaben
       Case Is = 61
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 299, 400)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste alle Angaben"
              
       'Finanzübersicht der Freizeit oder Liste der Buchungen EÜR
       Case Is = 71, 72
            If SPRecordsource("Prod_Aufruf_Freizeit_Finanzen_Eckdaten", "_FÜ", intID) = "" Then GoTo sprFehler
            If SPRecordsource("Prod_Bericht_Freizeitlisten", "_FÜ", intID, intBericht, "") = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Freizeitlisten_FÜ"
            strBerichtsname = "Bericht Finanzübersicht"
            bInhaltsprüfung = False
            
       'Liste der Buchungen EÜR / Einnahmen / Ausgaben
       Case Is = 73
            If SPRecordsource("Prod_Bericht_Freizeitlisten", "_FÜEA", intID, intBericht, "", varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Freizeitlisten_FÜEA"
            strBerichtsname = "Bericht Finanzübersicht EÜR"
            bInhaltsprüfung = False
                                   
       'Teilnehmerlistenanforderung der Freizeit
       Case 74
            If SPRecordsource("Prod_Bericht_Freizeitlisten", "_TLA", intID, intBericht) = "" Then GoTo sprFehler
            If varParameter(0) = 1 Then strBerichtsname = "Bericht Teilnehmerlistenanforderung"
            If varParameter(0) = 2 Then strBerichtsname = "Bericht Teilnehmerlistenanforderung komplett"
        
       'Eingesehene Führungszeugnisse der Freizeit
       Case Is = 75
            If SPRecordsource("Prod_Bericht_Führungszeugnis", "", intID) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Mitarbeiterliste Führungszeugnis"
       
       'Freizeitstatistik
       Case Is = 77
            If SPRecordsource("Prod_Aufruf_Freizeit_Statistik", "", intID) = "" Then GoTo sprFehler
            If SPRecordsource("Prod_Aufruf_Freizeit_Altersstatistik", "", intID) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitstatistik"
       
       'Namensschilder
       Case Is = 78
            If SPRecordsource("Prod_Bericht_Etiketten", "_NS", intBericht, intID) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Etiketten"
            strBerichtsname = "Bericht Namensschild"
       
       'Liste der Auswahlmöglichkeiten einer Freizeitoption
       Case Is = 79
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitoptionen", "", varParameter(0), intBericht)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitoption Res"
              
       'Gesamtliste mit E-Mailadresse
       Case Is = 80
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 0, 400)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste Email"
              
       
       'Gesamtliste mit allen Angaben
       Case Is = 81
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", intID, intBericht, , , , , , 0, 400)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Teilnehmerliste alle Angaben"
                            
                            
       'Freizeitstatistik nach Verband (TN und Begleitpersonen // Mitarbeiter)
       Case Is = 82, 83
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitlisten", "", intID, intBericht, , , , Null)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitstatistik Verband"
                            
       
       'Übersicht Anmeldestand Freizeiten laufendes Jahr
       Case Is = 90
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitenliste", "_Anm", intBericht, 1, 1, 1, Format(Date, "YYYYMMDD"), "20990101")
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeiten Anmeldestand"
                     
       
       'Übersicht Anmeldestand bestimmtes Jahr
       Case Is = 91
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitenliste", "_FZL", intBericht, varParameter(0), varParameter(1), varParameter(2), SQLDatum("01.01." & varParameter(3)), SQLDatum("31.12." + varParameter(3)))
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitenliste"
                            
              
       'Freizeitmitarbeiter nach Jahr
       Case Is = 92
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitmitarbeiterliste", "", varParameter(0), varParameter(1), varParameter(2), varParameter(3), varParameter(4), varParameter(5), varParameter(6), varParameter(7), varParameter(8))
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeiten Mitarbeiterliste"
              
              
       'Teilnehmer- bzw. Mitarbeiterliste mit E-Mailadresse
       Case Is = 94
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "_global", intID, intBericht, 0, 0, varParameter(0), varParameter(1), varParameter(2), varParameter(3)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Freizeitteilnehmer_global"
            strBerichtsname = "Bericht Teilnehmerliste Global"
       
       'Ausgabe für das gedruckte Jahresprogramm
       Case Is = 95
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitenliste", "_FZL", intBericht, varParameter(0), varParameter(1), varParameter(2), SQLDatum("01.01." & varParameter(3)), SQLDatum("31.12." + varParameter(3)))
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitenliste"
       
       'Ausgabe mit Details für das gedruckte Jahresprogramm
       Case Is = 96
            strDatenquelle = SPRecordsource("Prod_Bericht_Freizeitenliste", "_JP", intBericht, varParameter(0), varParameter(1), varParameter(2), SQLDatum("01.01." & varParameter(3)), SQLDatum("31.12." + varParameter(3)))
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Jahresprogramm"
       
       'Liste der Gemeindemitarbeiter - zuletzt geändert am: 10.10.2020
       Case Is = 100
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_MA", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Gemeindelisten_MA"
            strBerichtsname = "Bericht Gemeinde Mitarbeiterliste"
       
       'Liste der Gemeindemitglieder - zuletzt geändert am: 10.10.2020
       Case Is = 101
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_MG", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Gemeindelisten_MG"
            strBerichtsname = "Bericht Gemeinde Mitgliederliste"
       
       'Es handelt sich um einen Adressaufkleber einer Gemeinde - zuletzt geändert am: 27.02.2020
       Case 102, 181
            If SPRecordsource("Prod_Bericht_Adresse_Listen", "_AE", intID, intBericht, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Adresse_Listen_AE"
            strBerichtsname = "Bericht Adressaufkleber erweitert"
       
       'Liste der Gemeindemitarbeiter (kurz - BaWü) 'Code zuletzt geändert am: 10.10.2020 (durch: Stefan)
       Case Is = 103
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_MA_kurz", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Gemeindelisten_MA_kurz"
            strBerichtsname = "Bericht Gemeinde Mitarbeiterliste kurz"
       
       'Liste der Gemeindemitarbeiter nach Personen sortiert - zuletzt geändert am: 11.02.2021
       Case Is = 104
            strDatenquelle = SPRecordsource("Prod_Bericht_Gemeindelisten", "_MAP", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht, Null, Null, Null)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Gemeinde Mitarbeiterliste Personen"
            
              
       'Globale Gemeindemitarbeiterliste
       Case Is = 120, 122
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_global", varParameter) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Gemeindelisten_global"
            strBerichtsname = "Bericht Gemeinden Mitarbeiterlisten"
       
       'Adressliste aller Gemeinden - zuletzt geändert am: 10.10.2020
       Case Is = 121
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_AL", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, 0, intBericht, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Gemeindelisten_AL"
            strBerichtsname = "Bericht Gemeinden Adressliste"
              
       'Übersicht eines Gemeindemitarbeiters - zuletzt geändert am: 10.10.2020
       Case Is = 130
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_PGMA", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, 131, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = SPRecordsource("Prod_Bericht_Gemeindelisten", "_ÜB", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht, Null, Null, Null)
            strBerichtsname = "Bericht Gemeindemitarbeiter Übersicht"
            If strDatenquelle = vbNullString Then GoTo sprFehler
       
       
       'Adresslisten eines Verbands (Vorstand, Hauptamtliche, Ehrenamtliche, nach Funktion oder Arbeitsbereich)
       Case 150 To 159
            If SPRecordsource("Prod_Bericht_VER_Listen", "", intID, intBericht, varParameter(0)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_VER_Listen"
            strBerichtsname = "Bericht Verband Adresslisten"
       
       
       'Personenliste von Organisationen
       Case 180
            If SPRecordsource("Prod_Bericht_Organisation_Listen", "_PL", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Organisation Personenliste"
            strDatenquelle = "ptProd_Bericht_Organisation_Listen_PL"
       
       'Adressetikett der Organisation
       Case 181
              
       'Logfile Freizeitanmeldung
       Case 200
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_Log", intID, intBericht, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Log Freizeitanmeldung"
       
       'Übersicht der Freizeitanmeldung
       Case 201
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "", intID, intBericht, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitanmeldung Übersicht"
       
       'Formbrief (ggf. für eine Freizeitanmeldung) - kann ggf. neu belegt werden, da kein Aufruf mehr erfolgt
       Case 202
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FB", intID, intBericht, varParameter(0), varParameter(1), TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Formbrief Verband"
       
       'Schriftliche / Verbindliche Anmeldung
       Case 204
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_VA", intID, intBericht, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            'Berichtsname ist schon weiter oben bestimmt worden und unterscheidet sich nach der Art der Freizeit
       
       'Anmeldebestätigung, Anforderung oder Mahnung der Elternbestätigung, Stornokosten und Zahlungsaufforderung für die Stornokosten
       Case 203, 205 To 216, 218 To 220, 223, 226, 228
            strDatenquelle = SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FB", intID, intBericht, , , TempVars("Benutzer_ID").Value)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Formbrief Verband"
       
       'Zahlungseingang bestätigen
       Case 217
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_KA", intID, 222, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_BL", intID, 227, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitanmeldung Zahlungen"
       
       'Freizeitticket
       Case 224
            If SPRecordsource("Prod_Bericht_Anmeldung_Listen", "_FZO", intID, 224, , , TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Freizeitticket"
       
       'Freizeitticket aus Wordvorlage
       Case 225
       
       'Liste zukünftiger Freizeiten mit Teilnehmern und Bezahldaten
       Case Is = 250
            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "", 0, intBericht) = "" Then GoTo sprFehler
            If SPRecordsource("Prod_Aufruf_Freizeit_Finanzen_Eckdaten", "_FÜ", 0) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Übersicht bezahlte Beträge"
       
       'Es handelt sich um einen Bericht einer Person
       Case 300
            If SPRecordsource("Prod_Bericht_Gemeindelisten", "_PGMA", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intID, 132, Null, Null, Null) = "" Then GoTo sprFehler
            strDatenquelle = SPRecordsource("Prod_Bericht_Person_Listen", "", intID, intBericht)
            strBerichtsname = "Bericht Person Übersicht"
            If strDatenquelle = vbNullString Then GoTo sprFehler
              
       'Es handelt sich um eine Event-, Freizeit- oder Schulungsliste einer Person
       Case 301
            If SPRecordsource("Prod_Bericht_Person_Listen", "", intID, intBericht, varParameter(0)) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Person Freizeitliste"
            strDatenquelle = "ptProd_Bericht_Person_Listen"
       
       'Es handelt sich um einen Adressaufkleber einer Person
       Case 303
            If SPRecordsource("Prod_Bericht_Person_Listen", "_Adr", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Adressaufkleber"
       
       'Es handelt sich um ein Führungszeugnis einer Person
       Case 304
            If SPRecordsource("Prod_Bericht_Person_Listen", "_FÜZ", intID, intBericht, Null, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Führungszeugnis"
       
       'Es handelt sich um einen Adressaufkleber einer Person
       Case 305
            If SPRecordsource("Prod_Bericht_Person_Listen", "_BrK", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Briefkuvert"
       
       'Namensschild einer einzelnen Person
       Case Is = 309
            strDatenquelle = SPRecordsource("Prod_Bericht_Etiketten", "_NS", intBericht, intID)
            If strDatenquelle = vbNullString Then GoTo sprFehler
            strBerichtsname = "Bericht Namensschild"
              
       'Es handelt sich um eine Personenliste der zuletzt importierten Personen aus dem Excelimport
       Case 331
            If SPRecordsource("Prod_Bericht_Person_Listen", "_IM", intID, intBericht) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Personenliste"
       
       'Es handelt sich um einen EÜR aus der Buchhaltung
       Case 400, 407 To 408, 416
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_EÜR", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_EÜR"
            strBerichtsname = "Bericht EÜR"
       
       
       'Es handelt sich um eine Spendenquittung
       Case 402, 421, 423
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_SQ", intID, intBericht, "", "", varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_SQ"
            strBerichtsname = "Bericht Spendenquittung"
       
       'Es handelt sich um einen Aufkleber mit der Buchungs-ID
       Case 403
            If SPRecordsource("Prod_Aufruf_Buchung", "_ID", intID, 3) = "" Then GoTo sprFehler
            strBerichtsname = "Bericht Belegaufkleber"
       
       'Es handelt sich um eine Buchungsliste eines einzelnen Buchungskontos
       Case 404
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BKL", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BKL"
            strBerichtsname = "Bericht Buchungskonto Buchungen"
              
              
       'Es handelt sich um eine Umsatzliste eines bestimmten Finanzkontos
       Case 406
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_FKL", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_FKL"
            strBerichtsname = "Bericht Finanzkonto Buchungen"
              
              
       'Es handelt sich um die Jahresübersicht der Finanzkonten
       Case 409
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_FKÜ", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_FKÜ"
            strBerichtsname = "Bericht Finanzkonten Übersicht"
              
              
       'Es handelt sich um die Auflistung der Buchungskonten
       Case 411
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BKA", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BKA"
            strBerichtsname = "Bericht Buchungskonten Liste"

       
       'Es handelt sich um eine Umsatzliste eines bestimmten Schlagwortes
       Case 412
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BUS", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BUS"
            strBerichtsname = "Bericht Buchungsschlagwort Buchungen"


       'Es handelt sich um die Jahresübersicht der Buchungsschlagworte
       Case 413
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BUSÜ", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BUSÜ"
            strBerichtsname = "Bericht Buchungsschlagworte Übersicht"

       
       'Es handelt sich um eine Umsatzliste eines bestimmten Finanzkontos
       Case 414
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_FKLD", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1), varParameter(2)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_FKLD"
            strBerichtsname = "Bericht Finanzkonto Buchungen detailliert"


       'Es handelt sich um die Gegenüberstellung der Buchungskonten mit dem Kostenrahmen
       Case 415
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_KR", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_KR"
            strBerichtsname = "Bericht Kostenrahmen"


       'Es handelt sich um die Liste aus dem Logfile zu gelöschten Buchungen eines Zeitraums
       Case 418
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_GB", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_GB"
            strBerichtsname = "Bericht Logeinträge gelöschte Buchungen"

       'Es handelt sich um eine Buchungsliste EÜR mit Umsatzangaben eines einzelnen Buchungskontos
       Case 419
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BKLEÜR", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BKLEÜR"
            strBerichtsname = "Bericht Buchungskonto Buchungen EÜR"

       'Es handelt sich um eine Buchungsliste EÜR mit Umsatzangaben einer Buchungskategorie
       Case 427
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_BUKLEÜR", intID, intBericht, "", "", _
                              TempVars("Benutzer_ID").Value, varParameter(0), varParameter(1)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_BUKLEÜR"
            strBerichtsname = "Bericht Buchungskategorie Buchungen EÜR"

       'Es handelt sich um das Logfile einer oder mehrerer Buchungen
       Case 498, 499
            If SPRecordsource("Prod_Bericht_Buchhaltung_Listen", "_Log", intID, intBericht, "", "", TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Buchhaltung_Listen_Log"
            strBerichtsname = "Bericht Log Buchungen"
              
              
       'Es handelt sich um ein Schulungszertifikat (500: Grundlagenschulung Kinderschutz // 501: andere Schulungen)
       Case 500 To 505
            
            If SPRecordsource("Prod_Bericht_Qualifikation_Listen", "", intID, intBericht, intAusgabeart, varParameter(0), TempVars("Benutzer_ID").Value) = "" Then GoTo sprFehler
   
            'Den Standardausgabepfad bestimmen
            strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & strDatumDateiname & strDateiname
            strDatenquelle = "ptProd_Bericht_Qualifikation_Listen"
            strBerichtsname = "Bericht Schulungszertifikat"
            
            If varParameter(0) = 1 Then bSpezialdruck = True
             
              
       'Es handelt sich um eine Rechnungsübersicht für die Datenbankabrechnung
       Case 900
            If SPRecordsource("Prod_Bericht_Rechnung_Listen", "_SL", intID, intBericht, varParameter(0)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Rechnung_Listen_SL"
            strBerichtsname = "Bericht Rechnung Stundenliste"
       
       'Es handelt sich um eine Rechnung für die Datenbankabrechnung
       Case 903
            If SPRecordsource("Prod_Bericht_Rechnung_Listen", "_Re", intID, intBericht, varParameter(0)) = "" Then GoTo sprFehler
            strDatenquelle = "ptProd_Bericht_Rechnung_Listen_Re"
            strBerichtsname = "Bericht Rechnung"
       
       
       End Select


'Jetzt überprüfen, ob überhaupt Daten gefunden wurden - falls nicht, dann aussteigen
Select Case intBericht

       Case 1 To 7, 9 To 49, 60 To 61
            If DCount("PersFZ_ID", "ptProd_Bericht_Freizeitteilnehmer") = 0 Then GoTo sprKeinTreffer

       Case 8
            If DCount("FZ_ID", "ptProd_Bericht_Freizeitteilnehmer") = 0 Then GoTo sprKeinTreffer
      
       Case 50

       Case 51 To 55, 58 To 59
            If DCount("PersFZ_ID", "ptProd_Bericht_Freizeitmitarbeiter") = 0 Then GoTo sprKeinTreffer

       Case 56
            If DCount("Pers_ID", "ptProd_Bericht_Freizeitmitarbeiter_SL") = 0 Then GoTo sprKeinTreffer

'       Case 71
'            If DCount("BU_ID", "ptProd_Bericht_Freizeitlisten_FÜ") = 0 Then GoTo sprKeinTreffer

       Case Is = 73

       Case Is = 74
            If DCount("FZ_ID", "ptProd_Bericht_Freizeitlisten_TLA") = 0 Then GoTo sprKeinTreffer

       Case Is = 75
            If DCount("Pers_ID", "ptProd_Bericht_Führungszeugnis") = 0 Then GoTo sprKeinTreffer

       Case Is = 77
            If DCount("FZ_ID", "ptProd_Aufruf_Freizeit_Statistik") = 0 Then GoTo sprKeinTreffer

       Case Is = 78
            If DCount("Pers_ID", "ptProd_Bericht_Etiketten_NS") = 0 Then GoTo sprKeinTreffer

       Case Is = 79
            If DCount("FZO_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer

       Case 80 To 81
            If DCount("PersFZ_ID", "ptProd_Bericht_Freizeitteilnehmer") = 0 Then GoTo sprKeinTreffer
              
       Case 82 To 83
            If DCount("FZ_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer
              
       Case 90 To 91, 95 To 96
            If DCount("FZ_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer
       
       Case 92
            If DCount("Pers_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer
       
       Case 94
            If DCount("Pers_ID", "ptProd_Bericht_Freizeitteilnehmer_global") = 0 Then GoTo sprKeinTreffer

       Case 100
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_MA") = 0 Then GoTo sprKeinTreffer

       Case 101
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_MG") = 0 Then GoTo sprKeinTreffer

       Case 102
            If DCount("Gmd_ID", "ptProd_Bericht_Adresse_Listen_AE") = 0 Then GoTo sprKeinTreffer

       Case 103
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_MA_kurz") = 0 Then GoTo sprKeinTreffer

       Case 104
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_MAP") = 0 Then GoTo sprKeinTreffer

       Case 120, 122
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_global") = 0 Then GoTo sprKeinTreffer

       Case 121
            If DCount("Gmd_ID", "ptProd_Bericht_Gemeindelisten_AL") = 0 Then GoTo sprKeinTreffer

       Case 130
            If DCount("Pers_ID", "ptProd_Bericht_Gemeindelisten_ÜB") = 0 Then GoTo sprKeinTreffer

       Case 150 To 159
            If DCount("Pers_ID", "ptProd_Bericht_VER_Listen") = 0 Then GoTo sprKeinTreffer

       Case 180 To 181
            If DCount("Org_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer

       Case 200
            If DCount("PersFZ_ID", "ptProd_Bericht_Anmeldung_Listen_Log") = 0 Then GoTo sprKeinTreffer

       Case 201
            If DCount("PersFZ_ID", "ptProd_Bericht_Anmeldung_Listen") = 0 Then GoTo sprKeinTreffer

       Case 202, 203, 205 To 219, 223, 226, 228
            If DCount("PersFZ_ID", "ptProd_Bericht_Anmeldung_Listen_FB") = 0 Then GoTo sprKeinTreffer
            
       Case 224
            If DCount("PersFZ_ID", "ptProd_Bericht_Anmeldung_Listen_FT") = 0 Then GoTo sprKeinTreffer

       Case 225
       
       Case 204
            If DCount("PersFZ_ID", "ptProd_Bericht_Anmeldung_Listen_VA") = 0 Then GoTo sprKeinTreffer

       Case 250
            If DCount("PersFZ_ID", "ptProd_Bericht_Freizeitteilnehmer") = 0 Then GoTo sprKeinTreffer

       Case 300 To 301
            If DCount("Pers_ID", "ptProd_Bericht_Person_Listen") = 0 Then GoTo sprKeinTreffer

       Case 303
            If DCount("Pers_ID", "ptProd_Bericht_Person_Listen_Adr") = 0 Then GoTo sprKeinTreffer

       Case 304
            If DCount("Pers_ID", "ptProd_Bericht_Person_Listen_FÜZ") = 0 Then GoTo sprKeinTreffer

       Case 305
            If DCount("Pers_ID", "ptProd_Bericht_Person_Listen_BrK") = 0 Then GoTo sprKeinTreffer

       Case 307, 308
            If DCount("Pers_ID", "ptProd_Bericht_Anmeldung_Listen_FB") = 0 Then GoTo sprKeinTreffer

       Case 309
            If DCount("Pers_ID", strDatenquelle) = 0 Then GoTo sprKeinTreffer

       Case 331
            If DCount("Pers_ID", "ptProd_Bericht_Person_Listen_IM") = 0 Then GoTo sprKeinTreffer

       Case 400, 407, 408, 416
            If DCount("BK_ID", "ptProd_Bericht_Buchhaltung_Listen_EÜR") = 0 Then GoTo sprKeinTreffer

       Case 402, 420, 422
            If DCount("BU_ID", "ptProd_Bericht_Buchhaltung_Listen_SL") = 0 Then GoTo sprKeinTreffer

       Case 403
            If DCount("BU_ID", "ptProd_Aufruf_Buchung_ID") = 0 Then GoTo sprKeinTreffer

       Case 404
            If DCount("BK_ID", "ptProd_Bericht_Buchhaltung_Listen_BKL") = 0 Then GoTo sprKeinTreffer

       Case 406
            If DCount("Ums_ID", "ptProd_Bericht_Buchhaltung_Listen_FKL") = 0 Then GoTo sprKeinTreffer

       Case 409
            If DCount("Kto_Nr", "ptProd_Bericht_Buchhaltung_Listen_FKÜ") = 0 Then GoTo sprKeinTreffer

       Case 411
            If DCount("BK_Nummer", "ptProd_Bericht_Buchhaltung_Listen_BKA") = 0 Then GoTo sprKeinTreffer

       Case 412
            If DCount("BU_ID", "ptProd_Bericht_Buchhaltung_Listen_BUS") = 0 Then GoTo sprKeinTreffer

       Case 413
            If DCount("BUS_ID", "ptProd_Bericht_Buchhaltung_Listen_BUSÜ") = 0 Then GoTo sprKeinTreffer

       Case 414
            If DCount("Ums_ID", "ptProd_Bericht_Buchhaltung_Listen_FKLD") = 0 Then GoTo sprKeinTreffer

       Case 415
            If DCount("BK_ID", "ptProd_Bericht_Buchhaltung_Listen_KR") = 0 Then GoTo sprKeinTreffer

       Case 418
            If DCount("LogBU_ID", "ptProd_Bericht_Buchhaltung_Listen_GB") = 0 Then GoTo sprKeinTreffer

       Case 419
            If DCount("BK_ID", "ptProd_Bericht_Buchhaltung_Listen_BKLEÜR") = 0 Then GoTo sprKeinTreffer

       Case 427
            If DCount("BUK_ID", "ptProd_Bericht_Buchhaltung_Listen_BUKLEÜR") = 0 Then GoTo sprKeinTreffer

       Case 498, 499
            If DCount("LogBU_ID", "ptProd_Bericht_Buchhaltung_Listen_Log") = 0 Then GoTo sprKeinTreffer

       Case 500 To 505
            If DCount("ID", "ptProd_Bericht_Qualifikation_Listen") = 0 Then GoTo sprKeinTreffer

       Case 900
            If DCount("Abr_ID", "ptProd_Bericht_Rechnung_Listen_SL") = 0 Then GoTo sprKeinTreffer
            
       Case 903
            If DCount("Re_ID", "ptProd_Bericht_Rechnung_Listen_Re") = 0 Then GoTo sprKeinTreffer
            

       End Select


'Jetzt anhand der übergebenen Ausgabeart Aktion durchführen
Select Case intAusgabeart
       
       'Vorschau öffnen
       Case Is = 0
            If Bericht_erzeugen_Popup(strBerichtsname, "", strOpenArgs) = False Then GoTo sprFehler

       'Ausdrucken
       Case Is = 1
            If Bericht_erzeugen_Drucken(intBericht, strBerichtsname, "", strOpenArgs, bSpezialdruck) = False Then GoTo sprFehler

       'PDF erstellen
       Case Is = 2
            If Bericht_erzeugen_PDF(strBerichtsname, "", strAusgabepfad, intErfolgsmeldung, strOpenArgs, bInhaltsprüfung) = False Then GoTo sprFehler
            
       'Excelliste erstellen
       Case Is = 3
            If Bericht_erzeugen_XLS(strBerichtsname, "", strAusgabepfad, intErfolgsmeldung, strOpenArgs) = False Then GoTo sprFehler
            
       'Worddokument erstellen
       Case Is = 4
            If Bericht_erzeugen_RTF(strBerichtsname, "", strAusgabepfad, intErfolgsmeldung, strOpenArgs) = False Then GoTo sprFehler
       
       'Als PDF verschicken oder E-Mail mit PDF-Anhang öffnen
       Case Is = 5, 9
            If Bericht_für_Mailversand_erzeugen(intBericht, intAusgabeart, intErfolgsmeldung, intID, strDateiname, strAusgabepfad, strBerichtsname, strOpenArgs, strÜberschrift, varParameter(0)) = False Then GoTo sprFehler
       
       'Als Excelliste, Worddokument oder reine E-Mail verschicken
       Case Is = 6, 7, 8
            If Bericht_für_Mailversand_erzeugen(intBericht, intAusgabeart, intErfolgsmeldung, intID, strDateiname, strAusgabepfad, strBerichtsname, strOpenArgs) = False Then GoTo sprFehler

       'Excelliste anhand als Rohdatenexport erstellen
       Case Is = 10
            If Excelexport(strDatenquelle, strAusgabepfad & ".xlsx", intErfolgsmeldung, True) = False Then GoTo sprFehler
            
       'Versendet eine E-Mail BCC an alle enthaltenen Empfänger
       Case Is = 11
            If BBC_Mail_aus_Bericht(intBericht, intAusgabeart, intErfolgsmeldung, strDatenquelle, strÜberschrift) = False Then GoTo sprFehler
            
       'Fügt Inhalte in die Zwischenablage ein
       Case Is = 12
            If Bericht_erzeugen_Zwischenablage(intBericht, intAusgabeart, intErfolgsmeldung, strDatenquelle) = False Then GoTo sprFehler
       
       'XML-Datei anhand als Rohdatenexport erstellen
       Case Is = 13
            If XML_Export(strDatenquelle, strAusgabepfad & ".xml", intErfolgsmeldung) = False Then GoTo sprFehler
              
       'Gar nichts mehr machen
       Case Is = 98, 99

       End Select




sprAusstieg:

Berichterstellung = True

'Den Mauszeiger wieder auf normal schalten
DoCmd.Hourglass False



On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprKeinTreffer:

'Den Mauszeiger wieder auf normal schalten
DoCmd.Hourglass False


'Wenn Erfolgsmeldung ausgeben
If intErfolgsmeldung = 0 Then
   Call Erfolgsmeldung(2, "Die ausgewählte Liste enthält keine Einträge!", , , , vbInformation, "Kein Treffer!")
   Else
   Call Erfolgsmeldung(intErfolgsmeldung, "Die ausgewählte Liste enthält keine Einträge!", 1, True, False)
   End If


Berichterstellung = True

Exit Function


sprFehler:

'Den Mauszeiger wieder auf normal schalten
DoCmd.Hourglass False


If Fehler_Entwickler() = True Then Stop: Resume


Berichterstellung = False

Set rst = Nothing

'Fehlermeldung erzeugen - dabei die Ausgabeart einfügen
Call Fehler("Berichte_Modul", "Berichterstellung", 0, Err.Description & vbCrLf & vbCrLf & _
            "intBericht = " & intBericht & vbCrLf & vbCrLf & _
            "intAusgabeart = " & intAusgabeart & vbCrLf & vbCrLf & _
            "intErfolgsmeldung = " & intErfolgsmeldung & vbCrLf & vbCrLf & _
            "intID = " & intID & vbCrLf & vbCrLf & _
            "strDateiname = " & strDateiname & vbCrLf & vbCrLf & _
            "Ausgabepfad = " & strAusgabepfad)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Berichterstellung_Datenspeicherung_offene_Menüs
' Autor          : Stefan
' Datum          : 03.05.2019
' Beschreibung   : Speichert die Daten in noch geöffneten Menüs, falls dies notwendig ist
'---------------------------------------------------------------------------------------
'
Private Function Berichterstellung_Datenspeicherung_offene_Menüs(intBericht) As Integer

On Error GoTo sprFehler


'Ggf. müssen noch Grundmenüs zwischengespeichert werden, wenn Daten verändert worden sind
Select Case intBericht
       
       'Es handelt sich um eine Teilnehmer- oder Mitarbeiterliste
       Case 1 To 99
            If isloaded("Freizeit Menü") = True Then
               If Forms("Freizeit Menü").Datenänderung.Value = True Then
                  If Freizeit_Änderungen_speichern(True) = False Then Exit Function
                  End If
               End If
       
       'Es handelt sich um eine Anmeldebestätigung oder Stornierung
       Case 201, 203 To 226
            If isloaded("Anmeldung Menü") = True Then
               If Forms("Anmeldung Menü").Datenänderung.Value = True Then
                  If Anmeldung_Änderungen_speichern(True) = False Then Exit Function
                  End If
               
               'Falls Buchhaltungsdaten zur Anmeldung geändert wurden, dann diese speichern
               If Forms("Anmeldung Menü").Unterformular_Buchhaltung.SourceObject = "PersFZ Buchung" Then
                  If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Datenänderung.Value = True Then
                     Call Erfolgsmeldung(2, "Im Reiter Buchhaltung wurden Änderungen noch nicht gespeichert. Bitte erst die offene Buchung abschließen!", 2, True, False)
                     Exit Function
                     End If
                  End If
               
               
                  
               End If
       
       'Es handelt sich um eine Ausgabe zur Buchhaltung
       Case 400 To 404, 407 To 427
            If isloaded("Finanzmenü") = True Then
               If Forms("Finanzmenü").Reiter_Buchungen.visible = True Then
                  If Forms("Finanzmenü").Unterformular_Buchungen.Form.Dirty = True Then
                     Forms("Finanzmenü").Unterformular_Buchungen.Form.Requery
                     End If
                  End If
               End If
       
       End Select



Berichterstellung_Datenspeicherung_offene_Menüs = 1


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "Berichterstellung_Datenspeicherung_offene_Menüs", 0, Err.Description)


End Function








'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_erzeugen_Vorschau
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt einen Bericht in der Vorschau
'---------------------------------------------------------------------------------------
'
Function Bericht_erzeugen_Vorschau(strAusgewählterBericht As String, strFilterTemp As String, _
                                   Optional strOpenArgs As String) As Boolean

'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler

'Ausgewählten Bericht in Vorschau anzeigen
DoCmd.OpenReport strAusgewählterBericht, acViewPreview, , strFilterTemp, acWindowNormal, strOpenArgs

Bericht_erzeugen_Vorschau = True

Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Berichte_Modul", "Bericht_erzeugen_Vorschau")
Bericht_erzeugen_Vorschau = False

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_erzeugen_Popup
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt einen Bericht in der Vorschau-Ansicht (Popup-Fenster)
'---------------------------------------------------------------------------------------
'
Function Bericht_erzeugen_Popup(strAusgewählterBericht As String, strFilterTemp As String, _
                                Optional strOpenArgs As String) As Boolean


'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler


'Ausgewählten Bericht in Vorschau anzeigen
DoCmd.OpenReport strAusgewählterBericht, acViewReport, , strFilterTemp, acWindowNormal, strOpenArgs


Bericht_erzeugen_Popup = True

Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Berichte_Modul", "Bericht_erzeugen_Popup")
Bericht_erzeugen_Popup = False

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Bericht_erzeugen_Drucken
' Autor           : Stefan
' Datum           : 06.01.2015
' Letzte Änderung : 06.02.2020
' Beschreibung    : Druckt einen Bericht aus
'------------------------------------------------------------------------------------------
'
Public Function Bericht_erzeugen_Drucken(intBericht As Integer, strAusgewählterBericht As String, strFilterTemp As String, _
                                         Optional strOpenArgs As String, Optional bSpezialdruck As Boolean = True) As Boolean

Dim strAlter_Drucker As String


'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler


Select Case intBericht

       'Ausgewählten Bericht auf dem Etikettendrucker ausdrucken
       Case Is = 102, 303, 403
            
            'Erst prüfen, ob der Drucker vorhanden ist
            If Drucker_vorhanden("Etikettendrucker") = True Then
               strAlter_Drucker = Application.Printer.DeviceName
               Application.Printer = Application.Printers("Etikettendrucker")
               DoCmd.OpenReport strAusgewählterBericht, acViewNormal, , strFilterTemp, acWindowNormal, strOpenArgs
               Application.Printer = Application.Printers(strAlter_Drucker)
               Else
               Call Erfolgsmeldung(2, "Der Etikettendrucker ist nicht vorhanden oder hat nicht die Bezeichnung 'Etikettendrucker'", 2, True, False)
               End If
       
       'Ausgewählten Bericht auf dem Standarddrucker ausdrucken
       Case Else
            
            If bSpezialdruck = False Then
               DoCmd.OpenReport strAusgewählterBericht, acViewNormal, , strFilterTemp, acWindowNormal, strOpenArgs
               Else
               DoCmd.OpenReport strAusgewählterBericht, acViewReport, , strFilterTemp, acHidden, strOpenArgs
               DoCmd.OpenReport strAusgewählterBericht, acViewNormal, , strFilterTemp, acWindowNormal, strOpenArgs
               DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
               End If
                   
       End Select





Bericht_erzeugen_Drucken = True

Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Berichte_Modul", "Bericht_erzeugen_Drucken")
Bericht_erzeugen_Drucken = False

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_erzeugen_PDF
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt ein PDF aus einem Bericht
'---------------------------------------------------------------------------------------
'
Public Function Bericht_erzeugen_PDF(strAusgewählterBericht As String, strFilterTemp As String, _
                                     strAusgabepfad As String, intErfolgsmeldung As Integer, _
                                     Optional strOpenArgs As String, Optional bInhaltsprüfung As Boolean = True) As Boolean


'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler


'Vorheriges Ergebnis löschen
If Dir$(strAusgabepfad & ".pdf") <> "" Then
   Kill strAusgabepfad & ".pdf"
   End If
   

'Entsprechend vorhandenen Filter öffnen oder ohne Filter öffnen
If strFilterTemp <> "" Then
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , strFilterTemp, acHidden, strOpenArgs
   Else
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , , acHidden, strOpenArgs
   End If
   
   
'Die Daten des Berichts erneuern
Reports(strAusgewählterBericht).Requery
   
   
'Falls kein Treffer erzielt wurde, jetzt aussteigen
If Reports(strAusgewählterBericht).HasData = False And bInhaltsprüfung = True Then
   Call Erfolgsmeldung(2, "Der Bericht enthält keine Daten / Treffer!", 0, True, False)
   GoTo sprAusstieg
   End If
  
   
'Jetzt die PDF erstellen
DoCmd.OutputTo acOutputReport, strAusgewählterBericht, acFormatPDF, strAusgabepfad & ".pdf", False, , , acExportQualityPrint

   
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Bericht erfolgreich unter '" & strAusgabepfad & ".pdf' gespeichert!", , , , vbInformation, "Bericht gespeichert", strAusgabepfad & ".pdf")



sprAusstieg:

DoCmd.Close acReport, strAusgewählterBericht, acSaveNo

Bericht_erzeugen_PDF = True



On Error GoTo 0
Exit Function

sprFehler:

Bericht_erzeugen_PDF = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "Bericht_erzeugen_PDF", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_erzeugen_XLS
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt eine XLS-Datei aus einem Bericht
'---------------------------------------------------------------------------------------
'
Public Function Bericht_erzeugen_XLS(strAusgewählterBericht As String, strFilterTemp As String, _
                                      strAusgabepfad As String, intErfolgsmeldung As Integer, Optional strOpenArgs As String) As Boolean

'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler


'Vorheriges Ergebnis löschen
If Dir$(strAusgabepfad & ".xls") <> "" Then
   Kill strAusgabepfad & ".xls"
   End If
   
   
'Entsprechend vorhandenen Filter öffnen oder ohne Filter öffnen
If strFilterTemp <> "" Then
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , strFilterTemp, acHidden, strOpenArgs
   Else
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , , acHidden, strOpenArgs
   End If
   

'Die Daten des Berichts erneuern
Reports(strAusgewählterBericht).Requery
  

'Falls kein Treffer erzielt wurde, jetzt aussteigen
If Reports(strAusgewählterBericht).HasData = False Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Der Bericht enthält keine Daten / Treffer!", 1, True, False, vbInformation, "Keine Treffer in Bericht")
   GoTo sprAusstieg
   End If
  
  
'Jetzt die Exceldatei erstellen
DoCmd.OutputTo acOutputReport, strAusgewählterBericht, acFormatXLS, strAusgabepfad & ".xls", False, , , acExportQualityPrint
'DoCmd.OutputTo acOutputQuery, Reports(strAusgewählterBericht).RecordSource, acFormatXLS, strAusgabepfad & ".xls", False

   
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Bericht erfolgreich unter '" & _
                    strAusgabepfad & ".xls' gespeichert!", , , , vbInformation, "Bericht gespeichert", strAusgabepfad & ".xls")



sprAusstieg:

DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
Bericht_erzeugen_XLS = True

Exit Function



sprFehler:
Bericht_erzeugen_XLS = False
Call Fehler("Berichte_Modul", "Bericht_erzeugen_XLS", 0, "Ausgewählter Bericht: " & strAusgewählterBericht)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_erzeugen_RTF
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt ein RTF-Dokument aus einem Bericht
'---------------------------------------------------------------------------------------
'
Public Function Bericht_erzeugen_RTF(strAusgewählterBericht As String, strFilterTemp As String, _
                                     strAusgabepfad As String, intErfolgsmeldung As Integer, Optional strOpenArgs As String) As Boolean


'Ggf bereits geöffneten Bericht schließen
On Error Resume Next
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
On Error GoTo sprFehler

  
'Vorheriges Ergebnis löschen
If Dir$(strAusgabepfad & ".rtf") <> "" Then
   Kill strAusgabepfad & ".rtf"
   End If
   
'Entsprechend vorhandenen Filter öffnen oder ohne Filter öffnen
If strFilterTemp <> "" Then
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , strFilterTemp, acHidden, strOpenArgs
   Else
   DoCmd.OpenReport strAusgewählterBericht, acViewReport, , , acHidden, strOpenArgs
   End If
   
'Die Daten des Berichts erneuern
Reports(strAusgewählterBericht).Requery
  
'Falls kein Treffer erzielt wurde, jetzt aussteigen
If Reports(strAusgewählterBericht).HasData = False Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Der Bericht enthält keine Daten / Treffer!", 1, True, False, vbInformation, "Keine Treffer in Bericht")
   GoTo sprAusstieg
   End If
  
  
'Jetzt die Worddatei erstellen
DoCmd.OutputTo acOutputReport, strAusgewählterBericht, acFormatRTF, strAusgabepfad & ".rtf", False
   
   
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Bericht erfolgreich unter '" & _
                    strAusgabepfad & ".rtf' gespeichert!", , , , , "Bericht gespeichert", strAusgabepfad & ".rtf")



sprAusstieg:
DoCmd.Close acReport, strAusgewählterBericht, acSaveNo
Bericht_erzeugen_RTF = True

Exit Function



sprFehler:
Bericht_erzeugen_RTF = False
Call Fehler("Berichte_Modul", "Bericht_erzeugen_RTF", 0, "Ausgewählter Bericht: " & strAusgewählterBericht)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Bericht_für_Mailversand_erzeugen
' Autor          : Stefan
' Datum          : 06.01.2015
' Beschreibung   : Erstellt einen Bericht und verschickt ihn anschließend per E-Mail
'---------------------------------------------------------------------------------------
'

Public Function Bericht_für_Mailversand_erzeugen(intBericht As Integer, intAusgabeart As Integer, _
                                                 intErfolgsmeldung As Integer, intID As Long, _
                                                 strDateiname As String, strAusgabepfad As String, _
                                                 strBerichtsname As String, strOpenArgs As String, _
                                                 ParamArray varParameter() As Variant) As Boolean
On Error GoTo sprFehler



Dim strDateiendung As String


'E-Mailanhang leeren
Erase strEmailanhang



'Vorprüfungen durchführen - vorhandene E-Mailempfänger etc.
Select Case intBericht

       'Bei Freizeitlisten prüfen, ob ein Freizeitleiter vorhanden ist
       Case 1 To 9, 11 To 89
            
            If SPAktionsabfrage("Prod_Aufruf_Freizeitleiter", 1, intID, 2) <> 3 Then
               Call Erfolgsmeldung(2, "Die Freizeit hat keinen Freizeitleiter oder dieser hat keine gültige E-Mailadresse", 2, True, False)
               Bericht_für_Mailversand_erzeugen = True
               Exit Function
               End If
              
       'Bei Versand an einen Gruppenleiter prüfen, ob die Gruppe überhaupt einen Leiter hat
       Case 10

            If SPRecordsource("Prod_Bericht_Freizeitteilnehmer", "_GL", intID, 8, CIntOderNull(varParameter(1))) = vbNullString Then Exit Function
             
            If DCount("PersEmail_ID", "ptProd_Bericht_Freizeitteilnehmer_GL", "PersEmail_ID IS NOT NULL") = 0 Then
               Call Erfolgsmeldung(2, "Die Gruppe hat keinen Gruppenleiter oder dieser hat keine gültige E-Mailadresse", 2, True, False)
               Bericht_für_Mailversand_erzeugen = True
               Exit Function
               End If
             
       End Select



'Entsprechend der Ausgabeart Bericht erstellen
Select Case intAusgabeart

       'Standardausgabe als PDF
       Case Is = 5, 9
            strDateiendung = "pdf"
            
            If strBerichtsname <> vbNullString Then
               If Bericht_erzeugen_PDF(strBerichtsname, "", strAusgabepfad, 0, strOpenArgs) = False Then GoTo sprFehler
               End If
  
       'Standardausgabe als XLS
       Case Is = 6
            strDateiendung = "xls"
            If Bericht_erzeugen_XLS(strBerichtsname, "", strAusgabepfad, 0, strOpenArgs) = False Then GoTo sprFehler
  
       'Standardausgabe als RTF
       Case Is = 7
            strDateiendung = "rtf"
            If Bericht_erzeugen_RTF(strBerichtsname, "", strAusgabepfad, 0, strOpenArgs) = False Then GoTo sprFehler
            
      'Versendet eine reine E-Mail
      Case Is = 8

      End Select
               
               
   

'Zusätzliche Emailanhänge bestimmen
Select Case intBericht
       
       'Infopaket für Freizeitleiter
       Case 50
            If Berichterstellung(2, 2, -2, intID, "Teilnehmerliste Email", "Teilnehmerliste mit Emailadressen", "Pers_Nachname, Pers_Vorname", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(1) = strBerichtAusgabename & ".pdf"
            
            If Berichterstellung(55, 2, -2, intID, "Mitarbeiterliste erweitert", "Mitarbeiterliste mit erweiterten Informationen", "Pers_Nachname, Pers_Vorname", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(2) = strBerichtAusgabename & ".pdf"
            
            If Berichterstellung(71, 2, -2, intID, "Finanzübersicht", "Finanzübersicht", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(3) = strBerichtAusgabename & ".pdf"
            
            If Berichterstellung(77, 2, -2, intID, "Freizeitstatistik", "Freizeitstatistik", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(4) = strBerichtAusgabename & ".pdf"
            
            If Berichterstellung(74, 2, -2, intID, "Teilnehmerlistenanforderung", "Teilnehmerlistenanforderung", "", 1) = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(5) = strBerichtAusgabename & ".pdf"


       'Anmeldebestätigung sowie Anmeldebestätigung für Mitarbeiter
       Case 203, 218, 228
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            Call Kostenübersicht_für_Anmeldebestätigungen(intID, 2)
            If Vertragsunterlagen_anfügen(3) = 0 Then GoTo sprAusstieg
            Call Freizeitanhänge_einfügen(intID, 3, 4)
       
       
       'Schriftliche Anmeldung
       Case 204
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Vertragsunterlagen_anfügen(2) = 0 Then GoTo sprAusstieg
       
       
       'Elternbestätigung anfordern
       Case 205, 206
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Berichterstellung(204, 2, -2, intID, "Verbindliche Anmeldung", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(2) = strBerichtAusgabename & ".pdf"
            If Vertragsunterlagen_anfügen(3) = 0 Then GoTo sprAusstieg
            
            
       'Anmeldebestätigung Event + Elternbestätigung
       Case 208
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Berichterstellung(204, 2, -2, intID, "Verbindliche Anmeldung", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(2) = strBerichtAusgabename & ".pdf"
            If Vertragsunterlagen_anfügen(3) = 0 Then GoTo sprAusstieg
            Call Freizeitanhänge_einfügen(intID, 3, 4)
            
       
       'Anmeldebestätigung Event + Barzahlung
       Case 209
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Vertragsunterlagen_anfügen(2) = 0 Then GoTo sprAusstieg
            Call Freizeitanhänge_einfügen(intID, 3, 3)
       
       
       'Anmeldebestätigung Event + Überweisung, Gruppenanmeldungen
       Case 210, 226
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Berichterstellung(204, 2, -2, intID, "Verbindliche Anmeldung", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(2) = strBerichtAusgabename & ".pdf"
            If Vertragsunterlagen_anfügen(3) = 0 Then GoTo sprAusstieg
            Call Freizeitanhänge_einfügen(intID, 3, 4)
            
            
       'Anmeldebestätigung Event (Überweisung)
       Case 211
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Vertragsunterlagen_anfügen(2) = 0 Then GoTo sprAusstieg
            Call Freizeitanhänge_einfügen(intID, 3, 3)
            
                       
       'Anmeldebestätigung Gruppenanmeldungen
       Case 219, 220
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
            If Berichterstellung(204, 2, -2, intID, "Verbindliche Anmeldung", "", "") = False Then GoTo sprFehler
            If strBerichtAusgabename <> vbNullString Then strEmailanhang(2) = strBerichtAusgabename & ".pdf"
            Call Freizeitanhänge_einfügen(intID, 3, 3)
            
            
       'Bestätigung der empfangenen TN-Bestätigung
       Case 221
            Erase strEmailanhang
     

       Case Else
            strEmailanhang(1) = strAusgabepfad & "." & strDateiendung
        
       End Select



'Via Email verschicken
Select Case intBericht
       
       'Standardteilnehmerlisten, Mitarbeiterlisten, eingesehene Führungszeugnisse,
       'Teilnehmerlistenanforderung, Gruppenlisten an Freizeitleiter
       Case 1 To 9, 11 To 75, 77 To 79, 82
            Call Listen_an_FZ_Leiter_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID)
       
       'Teilnehmerliste an einen einzelnen Gruppenleiter
       Case 10
            Call Funktion_Teilnehmerliste_Gruppe_via_Email(intBericht, intErfolgsmeldung, CInt(varParameter(1)), strAusgabepfad & "." & strDateiendung)
              
       'Aktualisierung von Gemeindemitarbeitern
       Case Is = 130
            Call Gemeindemitarbeiter_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, strAusgabepfad & "." & strDateiendung)
       
       'Anmeldebestätigungen oder Stornierungsbestätigungen an Freizeitteilnehmer
       Case 203 To 220, 224 To 226, 228
            Call Anmeldung_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, strAusgabepfad & "." & strDateiendung, strDateiname)
       
       'Bestätigungslink anmahnen
       Case 221
            Call Anmeldung_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, "", "Anmeldebestätigung")
       
       'Listen einzelner Personen
       Case 300 To 304
            Call Personenliste_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, strAusgabepfad & "." & strDateiendung, CStr(varParameter(0)))
       
       'Spendenquittung einer Person
       Case 402
            Call Personenliste_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, strAusgabepfad & "." & strDateiendung, strDateiname)
       
       'Schulungszertifikate (500: Grundlagenschulung Kinderschutz // 501: Restliche Schulungen)
       Case 500 To 505
            Call Anmeldung_via_Email(intBericht, intAusgabeart, intErfolgsmeldung, intID, strAusgabepfad & "." & strDateiendung, strDateiname)
       
       End Select
            
           
           
'Alle E-Mailanhänge löschen
Erase strEmailanhang()
strBerichtAusgabename = vbNullString



sprAusstieg:


'Funktion wurde erfolgreich durchlaufen
Bericht_für_Mailversand_erzeugen = True

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Berichte_Modul", "Bericht_für_Mailversand_erzeugen")
   End If
Bericht_für_Mailversand_erzeugen = False


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : BBC_Mail_aus_Bericht
' Autor           : Stefan
' Datum           : 28.09.2019
' Letzte Änderung : 28.09.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function BBC_Mail_aus_Bericht(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, strDatenquelle As String, strBetreffzeile As String) As Boolean

On Error GoTo sprFehler

Dim strEmpfängerBCC As String
Dim rst As DAO.Recordset


DoCmd.Hourglass True


Set rst = CurrentDb.OpenRecordset(strDatenquelle, dbOpenDynaset)

'Recordset durchlaufen
With rst
   
   If .EOF Then
      Call Erfolgsmeldung(intErfolgsmeldung, "Es ist keine E-Mailadresse vorhanden!", 1, True, False)
      GoTo sprAusstieg
      End If
   
   .MoveFirst
   
   Do Until .EOF
      If Len(.Fields("Email_Adresse").Value) > 5 Then strEmpfängerBCC = strEmpfängerBCC & .Fields("Email_Adresse").Value & "; "
      .MoveNext
      Loop
      
   .Close
   End With


'Abfangen, falls keine E-Mailadresse enthalten war
If Leer(strEmpfängerBCC) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es ist keine E-Mailadresse vorhanden!", 1, True, False)
   GoTo sprAusstieg
   End If


'Jetzt die Mail erstellen - falls E-Mailadressen zu lang, dann in Zwischenablage kopieren
If Len(strEmpfängerBCC) > 2000 Then
   
   'Jetzt den Text in die Zwischenablage kopieren
   Call Zwischenablage_setzen(strEmpfängerBCC)
      
   'Code zuletzt überprüft am: 04.03.2020
   If Funktion_Mailversand(vbNullString, vbNullString, vbNullString, strBetreffzeile, vbNullString, True, False, False, vbNullString) = False Then GoTo sprFehler
   
   Call Erfolgsmeldung(2, "Die E-Mailadressen sind zu lang für das automatische Einfügen. Sie wurden aber in die Zwischenablage kopiert. Bitte wechseln Sie zur geöffneten E-Mail und fügen die Adressen mit Strg+V in das AN- oder BCC-Feld ein.", 1, True, False)
   
   Call SetForegroundWindow(Application.hWndAccessApp)
      
   Else
   
   'Code zuletzt überprüft am: 04.03.2020
   If Funktion_Mailversand(vbNullString, vbNullString, strEmpfängerBCC, strBetreffzeile, vbNullString, True, False, False, vbNullString) = False Then GoTo sprFehler
   End If



sprAusstieg:

DoCmd.Hourglass False

Set rst = Nothing

BBC_Mail_aus_Bericht = True


On Error GoTo 0
Exit Function

sprFehler:

BBC_Mail_aus_Bericht = False
DoCmd.Hourglass False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "BBC_Mail_aus_Bericht", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Bericht_erzeugen_Zwischenablage
' Autor           : Stefan
' Datum           : 28.02.2020
' Letzte Änderung : 28.02.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Bericht_erzeugen_Zwischenablage(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, strDatenquelle As String) As Boolean

On Error GoTo sprFehler

Dim strTemptext1 As String
Dim strTemptext2 As String
Dim strErfolgsmeldung As String
Dim rst As DAO.Recordset



Set rst = CurrentDb.OpenRecordset(strDatenquelle, dbOpenDynaset)

'Recordset durchlaufen
With rst
   
   If .EOF Then
      Call Erfolgsmeldung(intErfolgsmeldung, "Es ist kein Datensatz zur Übernahme vorhanden!", 1, True, False)
      GoTo sprAusstieg
      End If
         
         
'Vorprüfungen durchführen - vorhandene E-Mailempfänger etc.
Select Case intBericht

       Case 181
            
            If Leer(.Fields("Adr_Zusatz").Value) = False Then strTemptext1 = .Fields("Adr_Zusatz").Value & vbCrLf
            
            strTemptext2 = .Fields("Empfänger").Value & vbCrLf & strTemptext1 & .Fields("Adr_Straße").Value & " " & .Fields("Adr_Nr_von").Value & .Fields("Adr_Buchstabe").Value & vbCrLf & _
                          .Fields("Adr_PLZ").Value & " " & .Fields("Adr_Ort").Value
                          
            strErfolgsmeldung = "Die Adresse wurde in die Zwischenablage übernommen und kann mit Strg+V eingefügt werden"
       
       
       End Select
         
                  
   'Jetzt den Text in die Zwischenablage kopieren
   Call Zwischenablage_setzen(strTemptext2)
         
   Call Erfolgsmeldung(2, strErfolgsmeldung, 0, True)
         
   .Close
   End With


sprAusstieg:

Bericht_erzeugen_Zwischenablage = True

Set rst = Nothing


On Error GoTo 0
Exit Function

sprFehler:

Bericht_erzeugen_Zwischenablage = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "Bericht_erzeugen_Zwischenablage", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Formbrief_erstellen
' Autor          : Stefan
' Datum          : 13.01.2015
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Funktion_Formbrief_erstellen(intPers_ID As Integer, bWinwordSchließen As Boolean)

Dim WordObj As Object
Dim WordDoc As Object
Dim rst As DAO.Recordset

Const wdDoNotSaveChanges As Long = 0
Const wdGoToBookmark As Long = -1


On Error GoTo sprFehler



'Prüfen, ob die Word Vorlage vorhanden ist
If Dir$(Application.CurrentProject.Path & "\" & "Verband offizielles Schreiben.dotx") = "" Then
   Meldung "Folgende Word-Dokumentvorlage wird benötigt, wurde unter dem Pfad aber nicht gefunden:" & vbCrLf & vbCrLf & _
          Application.CurrentProject.Path & "\" & "Verband offizielles Schreiben.dotx"
   Exit Sub
   End If


'Jetzt Winword öffnen
Set WordObj = CreateObject("Word.Application.15")
WordObj.visible = True
WordObj.Documents.Add Template:=Application.CurrentProject.Path & "\" & "Verband offizielles Schreiben.dotx", _
                      NewTemplate:=False

Set WordDoc = WordObj.ActiveDocument


Set rst = SPRecordset("Prod_Aufruf_Person_Übersicht", 1, intPers_ID)


'Adresse und Brieftext eintragen
With rst
     
     'Namen eintragen
     WordDoc.FormFields("Name").result = CStr(.Fields("Pers_Vorname").Value) & " " & CStr(.Fields("Pers_Nachname").Value)
     
     'Straße und Hausnummer eintragen
     WordDoc.FormFields("Straße").result = CStr(.Fields("Adr_Straße").Value) & " " & CStr(.Fields("Adr_Nr_von").Value) & CStr(.Fields("Adr_Buchstabe").Value)
          
     'PLZ, Ort eintragen
     WordDoc.FormFields("Ort").result = CStr(.Fields("Adr_PLZ").Value) & " " & CStr(.Fields("Adr_Ort").Value)
     
     'Land eintragen
     If .Fields("Adr_Land").Value <> "Deutschland" And .Fields("Adr_Land").Value <> "" Then
        WordDoc.FormFields("Land").result = CStr(.Fields("Adr_Land").Value)
        End If
     
     'Betreff eintragen
     WordDoc.FormFields("Betreff").result = CStr(strBetreffzeileInhalt)
        
     'Anrede eintragen
     WordDoc.FormFields("Anrede").result = CStr(strAnredeInhalt)
     
     'Brieftext eintragen
     If strBrieftextInhalt(0) <> "" Then
        WordObj.Selection.GoTo What:=wdGoToBookmark, Name:="Freitext"
        'Selection.MoveRight Unit:=wdCharacter, Count:=1, Extend:=wdExtend
        WordObj.Selection.TypeText text:=strBrieftextInhalt(0)
        End If
     
     'Verabschiedung eintragen
     WordDoc.FormFields("MfG").result = "Viele Grüße"
     
     'Unterzeichner eintragen
     WordDoc.FormFields("Unterzeichner").result = Benutzername
     
     'Funktion eintragen
     WordDoc.FormFields("Funktion").result = TempVars("Benutzer_Funktion").Value
     
     'Emailadresse eintragen
     WordDoc.FormFields("Email1_VER").result = TempVars("Benutzer_Emailadresse").Value
          
     'Ort eintragen
     WordDoc.FormFields("Ort_Brief_VER").result = TempVars("Benutzer_Ort").Value
          
     'Telefonnummer eintragen
     If TempVars("Benutzer_Rufnummer").Value <> "" Then
        WordDoc.FormFields("Telefon_VER").result = "T " & "(" & TempVars("Benutzer_Vorwahl").Value & ") " & TempVars("Benutzer_Rufnummer").Value
        End If
          
     'Telefonnummer Durchwahl eintragen
     WordDoc.FormFields("Durchwahl_VER").result = CStr(TempVars("Benutzer_Durchwahl").Value)
          
     'Faxnummer eintragen
     If TempVars("Benutzer_Rufnummer_Fax").Value <> "" Then
        WordDoc.FormFields("Telefax_VER").result = "F " & "(" & TempVars("Benutzer_Vorwahl_Fax").Value & ") " & TempVars("Benutzer_Rufnummer_Fax").Value
        End If
          
     'Faxnummer Durchwahl eintragen
     WordDoc.FormFields("Durchwahl2_VER").result = CStr(TempVars("Benutzer_Durchwahl_Fax").Value)

     .Close

     End With


Set rst = Nothing


'Schließen, falls gewünscht
If bWinwordSchließen = True Then
   WordObj.ActiveDocument.Close wdDoNotSaveChanges
   WordObj.Quit
   End If
   
      

Set WordObj = Nothing
Set WordDoc = Nothing




On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Berichte_Modul", "Funktion_Formbrief_erstellen", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur        : Freizeitanhänge_einfügen
' Autor           : Stefan
' Datum           : 07.08.2015
' Letzte Änderung : 03.07.2019
' Beschreibung    : Befüllt die Freizeitanhänge für den E-Mailversand (Dokumente der Freizeit)
'---------------------------------------------------------------------------------------
'
Sub Freizeitanhänge_einfügen(intID As Long, intAufrufart As Integer, intAbAnhangNr As Integer)

Dim rst As DAO.Recordset
Dim i As Integer

On Error GoTo sprFehler


'Recordset mit Anhängen öffnen - hierbei wird auch die Zielgruppe des jeweiligen Dokuments berücksichtigt
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Dokumente", 1, intID, intAufrufart)


With rst
     
     'Falls es keine Anhänge für die Freizeit gibt, dann aussteigen
     If .EOF Then
        Set rst = Nothing
        Exit Sub
        End If
     
     'Jetzt alle Anhänge durchlaufen
     Do Until .EOF
        
        'Prüfen, ob der Anhang schon vorhanden ist, falls nicht, dann herunterladen
        If Dir$(Application.CurrentProject.Path & "\Dokumente\" & .Fields("DS_ID").Value & "_" & .Fields("DS_Dateiname").Value & _
                "." & .Fields("DS_Dateiendung").Value) = vbNullString Then
           If Dokument_Download(.Fields("DS_ID").Value, .Fields("DS_Dateiname").Value, .Fields("DS_Dateiendung").Value) = False Then
              GoTo sprWeiter
              End If
           End If
        
        'Aussteigen, falls die Variable für Anhänge zu voll ist
        If intAbAnhangNr + i > UBound(strEmailanhang) Then
           Call Erfolgsmeldung(1, "Zu viele Anhänge für die Freizeit vorhanden!", 2, True, False, vbExclamation, "Zu viele Anhänge vorhanden")
           Exit Sub
           End If
        
        'Der Anhang ist vorhanden oder wurde heruntergeladen, dann übernehmen
        strEmailanhang(intAbAnhangNr + i) = Application.CurrentProject.Path & "\Dokumente\" & .Fields("DS_ID").Value & "_" & .Fields("DS_Dateiname").Value & _
                                            "." & .Fields("DS_Dateiendung").Value
        
        
        
sprWeiter:
        
        i = i + 1
        .MoveNext
        Loop
     End With




Set rst = Nothing



On Error GoTo 0
Exit Sub



sprFehler:

Set rst = Nothing

Call Fehler("Berichte_Modul", "Freizeitanhänge_einfügen", 0, Err.Description)

End Sub




Sub Kostenübersicht_für_Anmeldebestätigungen(intID As Long, intAnhang_Nr As Integer)
On Error GoTo sprFehler


'Fehler abfangen
If intID = 0 Then Exit Sub

'Prüfen, ob überhaupt noch ein Betrag offen ist - sonst aussteigen - zuletzt geändert am: 31.03.2018
If SPAktionsabfrage_dbl("Prod_Dlookup_Offene_Restzahlung", 1, intID, 1, Null) = 0 Then Exit Sub

'Jetzt die eigentliche Bestätigung erzeugen
If Berichterstellung(217, 2, 0, intID, "Kostenübersicht", "Kostenübersicht der Freizeitanmeldung Nr. " & intID, "", "") = False Then Exit Sub


'Den Dateinamen übernehmen
strEmailanhang(intAnhang_Nr) = strBerichtAusgabename & ".pdf"

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Berichte_Modul", "Kostenübersicht_für_Anmeldebestätigungen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Vertragsunterlagen_anfügen
' Autor          : Stefan
' Datum          : 01.07.2018
' Beschreibung   : Prüft, ob die Datei mit den Vertragsunterlagen vorhanden ist und fügt diese als Anlage an
'---------------------------------------------------------------------------------------
'
Public Function Vertragsunterlagen_anfügen(intAnhang_Nr As Integer) As Integer
On Error GoTo sprFehler



'Prüfen, ob die notwendige Anlage vorhanden ist
If Datei_Existiert(Application.CurrentProject.Path & "\Vertragsunterlagen.pdf") = True Then
   strEmailanhang(intAnhang_Nr) = Application.CurrentProject.Path & "\Vertragsunterlagen.pdf"
   Vertragsunterlagen_anfügen = 1
   Exit Function
   End If

'Die Anlage ist nicht vorhanden - zur Sicherheit noch einmal nachfragen
Select Case Meldung("Die benötigte Vertragsunterlagen sind nicht im Datenbankpfad gespeichert. Die Datei" & vbCrLf & vbCrLf & _
                   Application.CurrentProject.Path & "\Vertragsunterlagen.pdf" & vbCrLf & vbCrLf & _
                   "fehlt." & vbCrLf & vbCrLf & "Soll die Aktion abgebrochen werden?", vbQuestion + vbYesNo, _
                   "Vertragsunterlagen fehlen!")
                   
       Case vbYes
            Vertragsunterlagen_anfügen = 0
            
       Case vbNo
            Vertragsunterlagen_anfügen = 2
            
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Berichte_Modul", "Vertragsunterlagen_anfügen")

End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Berichtsortierung
' Autor           : Stefan
' Datum           : 23.03.2019
' Letzte Änderung :
' Beschreibung    : Sortiert einen Bericht anhand des übergebenen Datenfeldes
'---------------------------------------------------------------------------------------
'
Public Sub Berichtsortierung(strBericht As String, strDatenfeld As String, Optional strSortierung As String, Optional strSortierung_alternativ As String)

Dim strSortierung1 As String
Dim strSortierung2 As String


On Error GoTo sprFehler



'Die Standardsortierung festlegen - entweder anhand des übergebenen Wertes, oder anhand des Datenfeldes
If IsMissing(strSortierung) = False Then
   If Leer(strSortierung) = False Then
      strSortierung1 = strSortierung
      
      'Falls nur eine Standardsortierung, nicht aber die alternative Sortierung eingestellt wurde, dann selbst die alternative Sortierung bestimmen
      If IsMissing(strSortierung_alternativ) = True Then
         strSortierung2 = Funktion_Alternativsortierung(strSortierung)
         End If
      
      Else
      strSortierung1 = strDatenfeld
      End If
   
   Else
   strSortierung1 = strDatenfeld
   End If


'Die alternative Standardsortierung festlegen - entweder anhand des übergebenen Wertes, oder anhand des Datenfeldes
If IsMissing(strSortierung_alternativ) = False Then
   If Leer(strSortierung_alternativ) = False Then
      strSortierung2 = strSortierung_alternativ
      Else
      strSortierung2 = strDatenfeld & " DESC"
      End If
   Else
   strSortierung2 = strDatenfeld & " DESC"
   End If



sprWeiter:


'Jetzt die Sortierung für den Bericht festlegen
If Reports(strBericht).OrderBy = strSortierung1 Then
   Reports(strBericht).OrderBy = strSortierung2
   Else
   Reports(strBericht).OrderBy = strSortierung1
   End If


'Falls der Bericht noch gar nicht sortiert ist, dann jetzt sortieren
If Reports(strBericht).OrderByOn = False Then Reports(strBericht).OrderByOn = True




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "Berichtsortierung", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Alternativsortierung
' Autor          : Stefan
' Datum          : 23.03.2019
' Beschreibung   : Erzeugt aus einer Standardsortierung für einen Bericht eine alternative Sortierung
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Alternativsortierung(strSortierung As String) As String

On Error GoTo sprFehler

Dim strAusgabestring As String
Dim strSplit() As String
Dim i As Integer


'Zur Sicherheit überprüfen, ob ein Leerwert übergeben wurde
If Leer(strSortierung) = True Then Exit Function


'Den übergebenen Wert anhand der Kommas aufsplitten
strSplit = Split(strSortierung, ",")


'Jetzt den ersten Wert mit einem DESC versehen
strAusgabestring = Trim(strSplit(0)) & " DESC"

'Ausstieg, falls nur eine einzige Spalte übergeben wurde
If UBound(strSplit) = 0 Then GoTo sprEnde


'Jetzt die einzelnen Spalten hinten anfügen
For i = 1 To UBound(strSplit)
    strAusgabestring = strAusgabestring & ", " & Trim(strSplit(i))
    Next i



sprEnde:
Funktion_Alternativsortierung = strAusgabestring



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Berichte_Modul", "Funktion_Alternativsortierung", 0, Err.Description)


End Function