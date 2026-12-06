Option Compare Database
Option Explicit




'------------------------------------------------------------------------------------------
' Prozedur        : Onlinebanking_Umsätze_abrufen
' Autor           : Stefan
' Datum           : 17.07.2019
' Letzte Änderung : 24.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Onlinebanking_Umsätze_abrufen()

On Error GoTo sprFehler

Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim qdf1 As DAO.QueryDef
Dim rst As DAO.Recordset
Dim rst1 As DAO.Recordset
Dim rst2 As DAO.Recordset

Dim intNeueUmsätze As Integer
Dim intUms_ID As Long
Dim intKto_ID As Long
Dim intUms_ID_extern As Long
Dim intUms_Kto_ID_Partner As Long

Dim strKontonummer_Partner As String
Dim strBLZ_Partner As String
Dim strIBAN_Partner As String
Dim strBIC_Partner As String
Dim strTabelle As String
Dim strVerwendungszweck As String
Dim strSucheKontonummer_Partner As Variant
Dim strSucheBLZ_Partner As Variant




Set db = CurrentDb
Set qdf = db.CreateQueryDef("")


DoCmd.Hourglass True


'Zuerst die höchste Ums_ID_extern bestimmen
intUms_ID_extern = CIntNull(SPMax("Ums_ID_extern", "Umsätze", "Ums_ID>0"))

'Fehler abfangen, falls keine ID ermittelt werden konnte
If intUms_ID_extern = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Abruf der Kontoumsätze - die höchste laufende Nummer konnte nicht ermittelt werden!", 2, True)
   Exit Sub
   End If


With qdf
     .Connect = Funktion_Connection_String("MySQL", "", "")
     .SQL = "SELECT * FROM umsatz WHERE (flags<>2 OR flags IS NULL) AND id>" & intUms_ID_extern & " ORDER BY id"
     Set rst = .OpenRecordset
     End With


'Prüfen, ob überhaupt ein Datensatz gefunden wurde
If rst.EOF Then GoTo sprAusstieg


'Die externen Kontodaten holen
strTabelle = "konto_mysql"

On Error Resume Next
db.QueryDefs.Delete strTabelle
On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)

Set qdf1 = db.CreateQueryDef(strTabelle)



With qdf1
     .Connect = Funktion_Connection_String("MySQL", "", "")
     .SQL = "SELECT * FROM konto"
     .OpenRecordset
     End With




With rst
     .MoveFirst
     
     Do Until .EOF
                
        'Zuerst einmal prüfen, ob der Umsatz mit der betreffenden Fremd-ID bereits vorhanden ist
        If SPCount("UMS_ID", "Umsätze", "Ums_ID_extern=" & .Fields("id").Value, "dbo") > 0 Then GoTo sprWeiter
                
        'Variablen zurücksetzen
        strVerwendungszweck = vbNullString
        
        'Verwendungszweck bereinigt übernehmen
        strVerwendungszweck = Replace(CNullString(.Fields("zweck").Value) + CNullString(.Fields("zweck2").Value) + CNullString(.Fields("zweck3").Value), vbCrLf, "")
        strVerwendungszweck = Replace(strVerwendungszweck, Chr(10), "")
        strVerwendungszweck = Replace(strVerwendungszweck, Chr(13), "")
        
        
        strVerwendungszweck = Verwendungszweck_bereinigen(strVerwendungszweck)
        
        'Wenn eine IBAN vorhanden ist, dann diese direkt übernehmen
        If Len(.Fields("empfaenger_konto").Value) = 22 Then
           strIBAN_Partner = .Fields("empfaenger_konto").Value
           strKontonummer_Partner = vbNullString
           Else
           strIBAN_Partner = vbNullString
           strKontonummer_Partner = CNullString(.Fields("empfaenger_konto").Value)
           End If

        If IsNumeric(.Fields("empfaenger_blz").Value) = True Then
           strBLZ_Partner = .Fields("empfaenger_blz").Value
           strBIC_Partner = vbNullString
           Else
           strBLZ_Partner = vbNullString
           strBIC_Partner = CNullString(.Fields("empfaenger_blz").Value)
           End If
        
        'Jetzt die Suche nach der IBAN des Partners durchführen
        If strIBAN_Partner <> vbNullString Then
        
           If Left(strIBAN_Partner, 2) = "DE" Then
              strSucheBLZ_Partner = Trim(Mid(strIBAN_Partner, 5, 8))
              strSucheKontonummer_Partner = Trim(CDbl(Mid(strIBAN_Partner, 13, 10)))
              Else
              strSucheKontonummer_Partner = Null
              strSucheBLZ_Partner = Null
              End If
             
           
            'Code zuletzt geändert am: 19.07.2019
           Set rst2 = SPRecordset("Prod_Suche_Konto", 1, Null, Null, strSucheKontonummer_Partner, strSucheBLZ_Partner, strIBAN_Partner, strBIC_Partner, Null, _
                                                        Null, Null, Null, Null, TempVars("Benutzer_ID").Value, 0, -1, 1, "automatisch b. Onlinebanking")
        
        
           'Die Angaben zum Konto übernehmen
           If Leer(strKontonummer_Partner) = True And Leer(strSucheKontonummer_Partner) = False Then strKontonummer_Partner = strSucheKontonummer_Partner
           If Leer(strBLZ_Partner) = True And Leer(strSucheBLZ_Partner) = False Then strBLZ_Partner = strSucheBLZ_Partner
        
           If rst2.Fields("Kto_ID").Value > 0 Then intUms_Kto_ID_Partner = rst2.Fields("Kto_ID").Value
           If rst2.Fields("Kto_ID_neu").Value > 0 Then intUms_Kto_ID_Partner = rst2.Fields("Kto_ID_neu").Value
           
           rst2.Close
           Set rst2 = Nothing
           End If

        
        
                
        'Die Daten zum aktuellen Konto holen
        Set rst1 = CurrentDb.OpenRecordset("SELECT * FROM " & strTabelle & " WHERE id=" & .Fields("konto_id").Value, dbOpenDynaset)
        intKto_ID = SPLookup("Kto_ID", "Konten", "Kto_IBAN='" & rst1.Fields("iban").Value & "'", "dbo")
        
        
        
        'Code zuletzt geändert am: 31.01.2020
        intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, .Fields("id").Value, intKto_ID, rst1.Fields("kontonummer").Value, rst1.Fields("kontonummer").Value, _
                                     rst1.Fields("blz").Value, .Fields("betrag").Value, "EUR", SQLDatum(.Fields("valuta").Value), _
                                     .Fields("empfaenger_name").Value, intUms_Kto_ID_Partner, strKontonummer_Partner, strBLZ_Partner, _
                                     strIBAN_Partner, strBIC_Partner, strVerwendungszweck, _
                                     CNullString(.Fields("zweck").Value + .Fields("zweck2").Value + .Fields("zweck3").Value), _
                                     0, SQLDatum(.Fields("valuta").Value), .Fields("saldo").Value, _
                                     SQLDatum(.Fields("valuta").Value), .Fields("saldo").Value, SQLDatum(.Fields("valuta").Value), _
                                     0, TempVars("Benutzer_ID").Value)

        
        rst1.Close
        Set rst1 = Nothing
        
        
        'Alle Variablen zurücksetzen
        strVerwendungszweck = vbNullString
        strIBAN_Partner = vbNullString
        strKontonummer_Partner = vbNullString
        strBLZ_Partner = vbNullString
        strBIC_Partner = vbNullString
        strSucheBLZ_Partner = vbNullString
        strSucheKontonummer_Partner = vbNullString
        intUms_Kto_ID_Partner = 0
        
        
        'Zähler hochsetzen
        If intUms_ID > 0 Then intNeueUmsätze = intNeueUmsätze + 1
        
        
sprWeiter:
        
        .MoveNext
        Loop
     
     .Close
     
     End With




On Error Resume Next
db.QueryDefs.Delete strTabelle
On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)


sprAusstieg:


'Mauszeiger umschalten
DoCmd.Hourglass False


'Anzeigen, wie viele Kontoumsätze ausgelesen wurden & ggf. Finanzmenü aktualisieren
If intNeueUmsätze > 0 Then
   Call Erfolgsmeldung(2, "Es wurden " & intNeueUmsätze & " neuen Umsätze aus der Onlinebanking-Datenbank eingelesen.", 0, True, False)
   Call Finanzmenü_aktualisieren
   Else
   Call Erfolgsmeldung(2, "Es wurden keine neuen Umsätze aus der Onlinebanking-Datenbank eingelesen.", 0, True, False)
   End If



Set rst = Nothing
Set qdf = Nothing
Set db = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
Set qdf = Nothing
Set db = Nothing
   
Call Fehler("Onlinebanking", "Onlinebanking_Umsätze_abrufen", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Überweisung_erstellen
' Autor           : Stefan
' Datum           : 18.07.2019
' Letzte Änderung : 18.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Überweisung_erstellen_Start(intKto_ID As Long) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset


'Zuerst einmal prüfen, ob das Konto-Menü mit dem richtigen Konto geöffnet ist - sonst öffnen
If isloaded("Konto Menü") = False Then
   Call Aufruf_Kontomenü(intKto_ID)
   DoEvents
   Else
   
   'Jetzt noch prüfen, ob das Konto-Menü auch mit dem richtigen Konto geöffnet ist
   If Forms("Konto Menü").Kto_ID.Value <> intKto_ID Then
      Call Aufruf_Kontomenü(intKto_ID)
      DoEvents
      End If
   End If


'Die Datengrundlage für die Auflistung der abgehenden Konten mit Onlinebanking erstellen
If SPRecordsource("Prod_Suche_Konto", "_OLB", Null, Null, Null, Null, Null, Null, Null, Null, Null, -1, Null, TempVars("Benutzer_ID").Value, 0, 0, 0) = "" Then GoTo sprFehler

'Das passende Formular einstellen
Forms("Konto Menü").Konto_Unterformular_Überweisung.SourceObject = "Onlinebanking Überweisung neu"

'Dann den Reiter mit der Überweisung einblenden
Forms("Konto Menü").Konto_Seite_Überweisung.visible = True
Forms("Konto Menü").Konto_Seite_Überweisung.SetFocus

'Das heutige Datum als Überweisungsdatum eintragen
Forms("Konto Menü").Konto_Unterformular_Überweisung.Form.Ausführungsdatum = Format(Date, "dd.mm.yyyy")
Forms("Konto Menü").Konto_Unterformular_Überweisung.Form.Empfänger_IBAN = Forms("Konto Menü").Kto_IBAN.Value
Forms("Konto Menü").Konto_Unterformular_Überweisung.Form.Empfänger_BIC = Forms("Konto Menü").Kto_BIC.Value


'Jetzt den Geldempfänger eintragen
If Leer(Forms("Konto Menü").Kto_Inhaber.Value) = False Then
   Forms("Konto Menü").Konto_Unterformular_Überweisung.Form.Empfänger_Name.Value = Forms("Konto Menü").Kto_Inhaber.Value
   Else
   
   Set rst = SPRecordset("Prod_Aufruf_Konto_Nutzer", 1, intKto_ID)

   With rst
        If .EOF Then GoTo sprAusstieg
        Forms("Konto Menü").Konto_Unterformular_Überweisung.Form.Empfänger_Name.Value = .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value
        .Close
        End With
   
   Set rst = Nothing
   
   End If



sprAusstieg:

Set rst = Nothing

Überweisung_erstellen_Start = True

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Onlinebanking", "Überweisung_erstellen_Start", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Überweisung_erstellen_Ausführung
' Autor           : Stefan
' Datum           : 19.07.2019
' Letzte Änderung : 19.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Überweisung_erstellen_Ausführung(intKto_ID_Absender As Long, strKto_Nr_Absender As String, strKto_BLZ_Absender As String, _
                                                 strKto_IBAN_Empfänger As String, strKto_Empfänger_Name As String, strKto_Empfänger_BIC As String, _
                                                 intBetrag As Currency, strVerwendungszweck As String, dAusführungsdatum As Date) As Integer

On Error GoTo sprFehler


Dim intKto_ID_Absender_Extern

Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim rst As DAO.Recordset


Set db = CurrentDb
Set qdf = db.CreateQueryDef("")

With qdf
     .Connect = Funktion_Connection_String("MySQL", "", "")
     .SQL = "SELECT id FROM konto WHERE kontonummer='" & strKto_Nr_Absender & "' AND blz='" & strKto_BLZ_Absender & "'"
     Set rst = .OpenRecordset
     End With


'Prüfen, ob überhaupt ein passendes Konto gefunden wurde
With rst
     If .EOF Then
        Überweisung_erstellen_Ausführung = -1
        GoTo sprAusstieg
        End If
        
     intKto_ID_Absender_Extern = .Fields("id").Value
     .Close
     qdf.Close
     Set rst = Nothing
     Set qdf = Nothing
     End With


'Jetzt den Überweisungsauftrag platzieren
Set qdf = db.CreateQueryDef("")

With qdf
     .Connect = Funktion_Connection_String("MySQL", "", "")
     .ReturnsRecords = False
     .SQL = "INSERT INTO aueberweisung (konto_id, empfaenger_konto, empfaenger_name, empfaenger_bic, betrag, zweck, termin, ausgefuehrt) " & _
            "VALUES (" & intKto_ID_Absender_Extern & ", '" & strKto_IBAN_Empfänger & "', '" & strKto_Empfänger_Name & "', '" & _
            strKto_Empfänger_BIC & "', " & intBetrag & ", '" & strVerwendungszweck & "', '" & Format(dAusführungsdatum, "yyyy-mm-dd") & "', 0)"
     .Execute
     .ReturnsRecords = True
     .SQL = "SELECT LAST_INSERT_ID()"
     Set rst = .OpenRecordset
     
     If rst.EOF = True Then
        Überweisung_erstellen_Ausführung = -1
        GoTo sprAusstieg
        End If
     
     If rst.Fields(0).Value = 0 Then
        Überweisung_erstellen_Ausführung = -1
        GoTo sprAusstieg
        End If
     
     Überweisung_erstellen_Ausführung = 1
     rst.Close
     .Close
     
     End With





sprAusstieg:

Select Case Überweisung_erstellen_Ausführung
        
       Case Is = -1
            Call Erfolgsmeldung(2, "Fehler bei der Erstellung des Überweisungsauftrags", 2, True, False)
       
       
       Case Is = 1
            Call Erfolgsmeldung(2, "Der Überweisungsauftrag wurde erfolgreich im Onlinebanking hinterlegt. Bitte wechseln Sie in die Onlinebanking-Anwendung Jameica / Hibiscus und senden Sie den Auftrag dort ab.", 1, True, False)
       
       End Select



Set rst = Nothing
Set qdf = Nothing
Set db = Nothing

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Onlinebanking", "Überweisung_erstellen_Ausführung", 0, Err.Description)


End Function





'------------------------------------------------------------------------------------------
' Prozedur        : Verwendungszweck_bereinigen
' Autor           : Stefan
' Datum           : 17.07.2019
' Letzte Änderung : 17.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Verwendungszweck_bereinigen(strVerwendungszweck As String)

Dim strSplitVWZ() As String
Dim strVWZtemp As String


On Error GoTo sprFehler

If strVerwendungszweck = vbNullString Then Exit Function


'Auftrennen, falls der Code für den Verwendungszweck vorkommt
strSplitVWZ = Split(strVerwendungszweck, "SVWZ+")

'Prüfen, ob der Code für den Verwendungszweck vorkommmt - sonst aussteigen
If UBound(strSplitVWZ) > 0 Then
   strVWZtemp = strSplitVWZ(1)
   Else
   strVWZtemp = strSplitVWZ(0)
   End If


Erase strSplitVWZ


'Auftrennen, falls der Code für einen abweichenden Absender vorkommt
strSplitVWZ = Split(strVWZtemp, "ABWA+")
strVWZtemp = strSplitVWZ(0)
Erase strSplitVWZ

strSplitVWZ = Split(strVWZtemp, "IBAN:")
strVWZtemp = strSplitVWZ(0)
Erase strSplitVWZ

strSplitVWZ = Split(strVWZtemp, "BIC:")
If UBound(strSplitVWZ) > 0 Then strVWZtemp = strSplitVWZ(0)
Erase strSplitVWZ

strSplitVWZ = Split(strVWZtemp, "EREF:")
If UBound(strSplitVWZ) > 0 Then strVWZtemp = strSplitVWZ(0)
Erase strSplitVWZ

strSplitVWZ = Split(strVWZtemp, "TAN1:")
If UBound(strSplitVWZ) > 0 Then strVWZtemp = strSplitVWZ(0)
Erase strSplitVWZ


strVWZtemp = Trim(strVWZtemp)
strVWZtemp = Replace(strVWZtemp, "'", "")



'Den bereinigten Verwendungszweck übergeben
Verwendungszweck_bereinigen = strVWZtemp



On Error GoTo 0
Exit Function



sprFehler:

Verwendungszweck_bereinigen = strVerwendungszweck

Call Fehler("Onlinebanking", "Verwendungszweck_bereinigen", 0, Err.Description)

End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Saldenmitteilung_erzeugen
' Autor           : Stefan
' Datum           : 08.02.2017
' Letzte Änderung : 14.02.2020
' Beschreibung    : Erzeugt für jedes Konto ohne Umsatz im besagten Jahr eine Saldenmitteilung
'------------------------------------------------------------------------------------------
'
Public Function Saldenmitteilung_erzeugen(intJahr As Integer) As Boolean

Dim intAnzahl As Integer
Dim intUms_ID As Long
Dim intUms_Kontostand_laufend As Double

Dim rst As DAO.Recordset


On Error GoTo sprFehler





'Hinweisfenster vor dem Start der Funktion
Select Case Meldung("Die Funktion prüft für jedes aktive Konto, ob im laufenden Jahr schon ein Umsatz vorhanden ist. " & _
                   "Falls nicht, wird der letzte Kontostand als Saldenmitteilung eingetragen." & vbCrLf & vbCrLf & _
                   "Achtung: bevor diese Funktion durchgeführt wird, sollten die aktuellen Umsätze bereits abgerufen worden sein!" & vbCrLf & vbCrLf & _
                   "Sollen die Saldenmitteilungen jetzt erzeugt werden?", vbYesNo + vbQuestion, "Saldenmitteilungen erzeugen")
                   
       Case vbNo
            Exit Function
            
       End Select


Set rst = SPRecordset("Prod_Aufruf_Konten", 1, TempVars("VER_ID").Value, 3, intJahr & "0101", intJahr & "1231")



With rst

     If .EOF Then
        Call Erfolgsmeldung(2, "Offensichtlich gibt es kein aktives Konto des Verbands bzw. kein Barkonto ohne Umsatz im Jahr " & intJahr & "!", 2, True, False)
        Exit Function
        End If
     
     .MoveFirst
     
     Do Until .EOF
        
        'Die ID des letzten Kontostandes ermitteln
        intUms_Kontostand_laufend = 0
        If SPCount("Ums_ID", "Umsätze", "Kto_ID=" & .Fields("Kto_ID").Value & " AND Ums_Buchungsdatum<'" & intJahr & "0101'") = 0 Then GoTo sprWeiter1
        intUms_ID = SPMax("Ums_ID", "Umsätze", "Kto_ID=" & .Fields("Kto_ID").Value & " AND Ums_Buchungsdatum<'" & intJahr & "0101'")

        'Den zugehörigen Kontostand ermitteln
        intUms_Kontostand_laufend = SPLookup("Ums_Kontostand_laufend", "Umsätze", "Ums_ID=" & intUms_ID)
        
sprWeiter1:
        
        'ID zur Sicherheit zurückstellen
        intUms_ID = 0
        
        'Jetzt den neuen Umsatz erzeugen  - zuletzt geändert am: 14.02.2020
        intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, 0, .Fields("Kto_ID").Value, Null, .Fields("Kto_Nr").Value, .Fields("Kto_BLZ").Value, _
                                     0, "EUR", intJahr & "0101", "Datenbank - Onlinebanking", 0, Null, Null, _
                                     Null, Null, "Saldenmitteilung für Konto", "Saldenmitteilung", _
                                     intUms_Kontostand_laufend, intJahr & "0101", intUms_Kontostand_laufend, _
                                     intJahr & "0101", intUms_Kontostand_laufend, intJahr & "0101", _
                                     1, TempVars("Benutzer_ID").Value)
        
        
        If intUms_ID = 0 Then
           Call Erfolgsmeldung(2, "Fehler beim generieren des Startsaldos für Konto ID " & .Fields("Kto_ID").Value, 2, True, False)
           Else
           intAnzahl = intAnzahl + 1
           End If
        
        
sprWeiter2:
        
        .MoveNext
        Loop
        
     .Close
     End With



'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurden insgesamt " & intAnzahl & " Startsalden für Konten erzeugt, die im Jahr " & intJahr & " noch keinen Kontoumsatz hatten", 0, True, False)

Saldenmitteilung_erzeugen = True


Set rst = Nothing



On Error GoTo 0
Exit Function



sprFehler:

Saldenmitteilung_erzeugen = False

Set rst = Nothing


If TempVars("Benutzer_Entwickler").Value = -1 And DLookup("FE_gesperrt", "Frontendeinstellungen") = False Then
   Debug.Print Err.Description
   Stop
   Resume
   End If
   
Call Fehler("Onlinebanking", "Saldenmitteilung_erzeugen", 0, Err.Description)

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Schulungsdatenbank_Umsätze_erstellen
' Autor           : Stefan
' Datum           : 05.03.2020
' Letzte Änderung : 05.03.2020
' Beschreibung    : Erzeugt zufällige Umsätze für die Schulungsdatenbank
'------------------------------------------------------------------------------------------
'
Public Sub Schulungsdatenbank_Umsätze_erstellen()

On Error GoTo sprFehler

Dim strBetreff As String
Dim strAbsender As String

Dim intUms_ID As Long
Dim intUms_ID_extern As Long
Dim intKto_ID As Long
Dim intKto_ID_min As Long
Dim intPersFZ_Anzahlung As Integer
Dim intPersFZ_Restzahlung As Integer
Dim intFZ_Anzahl As Integer
Dim intZufallszahl As Integer
Dim intZufallsbetrag As Double
Dim intZufallsbetrag_negativ As Double
Dim intZufallsbetrag_positiv As Double
Dim intPers_Anzahl As Integer
Dim i As Integer

Dim rst As DAO.Recordset


'Zur Sicherheit prüfen, ob es sich um die Schulungs- oder Testdatenbank handelt (Nutzungsart 90)
If TempVars("DE_DB_Nutzungsart").Value <> 90 Then
   Call Erfolgsmeldung(2, "Zufällige Umsätze können nur in der Schulungsdatenbank oder Entwicklungsumgebung generiert werden", 2, True)
   Exit Sub
   End If


'Zuerst prüfen, ob es überhaupt ein Konto gibt, das für das Onlinebanking eingerichtet ist
If SPCount("Kto_ID", "Konten", "Kto_Onlinebanking=1 AND Kto_aktuell=1") = 0 Then
   Call Erfolgsmeldung(2, "Es gibt kein Konto, dass für den Verband eingetragen und das Onlinebanking freigeschaltet ist!", 2, True, False)
   Exit Sub
   End If

'Jetzt die minimale und maximale ID herausfinden
intKto_ID = SPMax("Kto_ID", "Konten", "Kto_Onlinebanking=1 AND Kto_aktuell=1")
intKto_ID_min = SPMin("Kto_ID", "Konten", "Kto_Onlinebanking=1 AND Kto_aktuell=1")

'Die minimale externe ID herausfinden
intUms_ID_extern = CIntNull(SPMax("Ums_ID_extern", "Umsätze", "Kto_ID=" & intKto_ID)) + 1

'Die IDs vor dem Start zurücksetzen
intPersFZ_Anzahlung = 0
intPersFZ_Restzahlung = 0


'Mauszeiger umschalten
DoCmd.Hourglass True


'Datenquelle erstellen
If SPRecordsource("Prod_Suche_offene_Zahlung", "_SDB", 1, 1, 1, Null, 1, 16) = "" Then Exit Sub


'Eine Buchung für eine Anmeldung mit offener Anzahlung erstellen
If DCount("PersFZ_ID", "ptProd_Suche_offene_Zahlung_SDB", "Offene_Anzahlungen=-1") > 0 Then
   
   Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_offene_Zahlung_SDB] WHERE Offene_Anzahlungen=-1")
   
   With rst
        
        .MoveFirst
        
        Do Until SPCount("Ums_ID", "Umsätze", "Ums_Verwendungszweck='" & "Anmeldung " & .Fields("PersFZ_ID").Value & _
                         " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Anzahlung" & "'") = 0
           .MoveNext
           If .EOF Then Exit Do
           Loop
        
        If Not .EOF Then
           intPersFZ_Anzahlung = .Fields("PersFZ_ID").Value
           
           intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, intUms_ID_extern, intKto_ID, "777", "123456", "50092100", _
                                        50, "EUR", Datum, _
                                        .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, 0, _
                                        "987654", "76090500", _
                                        "DE1176090500987654", "GEODEF123", _
                                        "Anmeldung " & .Fields("PersFZ_ID").Value & " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Anzahlung", _
                                        "Anmeldung " & .Fields("PersFZ_ID").Value & " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Anzahlung", _
                                        0, Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), 0, TempVars("Benutzer_ID").Value)
           
           intUms_ID_extern = intUms_ID_extern + 1
           
           End If
        
        End With
   
   
   Call Erfolgsmeldung(2, "Es wurde eine fällige Anzahlung für einen Freizeitteilnehmer in der Datenbank generiert", 1, True)
      
   Set rst = Nothing
   
   Else
   intPersFZ_Anzahlung = 0
   End If



'Eine Buchung für eine Anmeldung mit offener Restzahlung erstellen
If DCount("PersFZ_ID", "ptProd_Suche_offene_Zahlung_SDB", "Offene_Restzahlungen=-1 AND PersFZ_ID<>" & intPersFZ_Anzahlung) > 0 Then
   
   Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_offene_Zahlung_SDB] WHERE Offene_Restzahlungen=-1 AND PersFZ_ID<>" & intPersFZ_Anzahlung)
   
   With rst

        .MoveFirst
        
        Do Until SPCount("Ums_ID", "Umsätze", "Ums_Verwendungszweck='" & "Anmeldung " & .Fields("PersFZ_ID").Value & _
                         " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Restzahlung" & "'") = 0
           .MoveNext
           If .EOF Then Exit Do
           Loop


        If Not .EOF Then
           intPersFZ_Restzahlung = .Fields("PersFZ_ID").Value
           
           intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, intUms_ID_extern, intKto_ID, "777", "123456", "50092100", _
                                        .Fields("Offene_Restzahlung").Value, "EUR", Format(Date, "YYYYMMDD"), _
                                        .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, 0, _
                                        "987654", "76090500", "DE1176090500987654", "GEODEF123", _
                                        "Anmeldung " & .Fields("PersFZ_ID").Value & " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Restzahlung", _
                                        "Anmeldung " & .Fields("PersFZ_ID").Value & " Teilnehmer " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " Restzahlung", _
                                        0, Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), 50, _
                                        Format(Date, "YYYYMMDD"), 0, TempVars("Benutzer_ID").Value)
           
           intUms_ID_extern = intUms_ID_extern + 1
           
           End If
        
        End With
   
   
   Call Erfolgsmeldung(2, "Es wurde eine fällige Restzahlung für einen Freizeitteilnehmer in der Datenbank generiert", 1, True)
      
   Set rst = Nothing
   
   
   Else
   intPersFZ_Restzahlung = 0
   End If



'Eine Buchung für eine zukünftige Freizeit erstellen
If SPRecordsource("Prod_Bericht_Freizeitenliste", "", 90, 1, 1, 1, Datum, "20990101") = "" Then GoTo sprFehler
intFZ_Anzahl = DCount("FZ_ID", "ptProd_Bericht_Freizeitenliste")


If intFZ_Anzahl > 0 Then
   
   intZufallszahl = Int((intFZ_Anzahl * Rnd))
   intZufallsbetrag_negativ = ((Int((21 * Rnd) + 1)) * 10) * -1
   intZufallsbetrag_positiv = ((Int((21 * Rnd) + 1)) * 10) * -1
   
   Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Bericht_Freizeitenliste]")
   
   With rst
        .MoveFirst
             
        If intZufallszahl > 0 Then
           For i = 1 To intZufallszahl
               .MoveNext
               Next i
           End If
           
                   
        Select Case Int((8 * Rnd) + 1)
           
               Case Is = 1
                    strBetreff = "Einkauf für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Aldi Süd"
                    intZufallsbetrag = intZufallsbetrag_negativ
               
               Case Is = 2
                    strBetreff = "Fahrtkosten für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Hans Dampf"
                    intZufallsbetrag = intZufallsbetrag_negativ
               
               Case Is = 3
                    strBetreff = "Bastelmaterial für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Frieda Fleißig"
                    intZufallsbetrag = intZufallsbetrag_negativ
               
               Case Is = 4
                    strBetreff = "Mietkosten für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Gerda Gierig"
                    intZufallsbetrag = intZufallsbetrag_negativ
               
               Case Is = 5
                    strBetreff = "Gerätemiete für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Teo Tech-Nik"
                    intZufallsbetrag = intZufallsbetrag_negativ
               
               Case Is = 6
                    strBetreff = "T-Shirtverkauf für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Leo Lustig"
                    intZufallsbetrag = intZufallsbetrag_positiv
               
               Case Is = 7
                    strBetreff = "Einnahmen Kioskverkauf der Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Mia Mitarbeiter"
                    intZufallsbetrag = intZufallsbetrag_positiv
               
               Case Is = 8
                    strBetreff = "Spende für sozial benachteiligte Teilnehmer der Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Gerda Großzügig"
                    intZufallsbetrag = intZufallsbetrag_positiv
               
               Case Else
                    strBetreff = "Kosten für Freizeit " & .Fields("FZ_ID").Value & " " & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value
                    strAbsender = "Max Mustermann"
               
               End Select
           
           
           
           intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, intUms_ID_extern, intKto_ID, "777", "123456", "50092100", _
                                        intZufallsbetrag, "EUR", Format(Date, "YYYYMMDD"), _
                                        strAbsender, 0, "987654", "76090500", _
                                        "DE1176090500987654", "GEODEF123", _
                                        strBetreff, strBetreff, 0, Format(Date, "YYYYMMDD"), 50, _
                                        Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), 0, TempVars("Benutzer_ID").Value)
            
           intUms_ID_extern = intUms_ID_extern + 1
            
        End With
   
   Call Erfolgsmeldung(2, "Es wurden zufällige Einnahmen für eine zukünftige Freizeit generiert", 1, True)
   
   Set rst = Nothing
   
   End If




'Eine Spendeneingang einer Person erstellen
intPers_Anzahl = SPCount("Pers_ID", "Personen", "Pers_ID>0")
i = 1

Do Until i > 100
   
   intZufallszahl = Int((intPers_Anzahl * Rnd))
   If SPCount("Pers_ID", "Personen", "Pers_ID=" & intZufallszahl) > 0 Then Exit Do
   intZufallszahl = 0
   i = 1 + 1
   
   Loop


If intZufallszahl > 0 Then
   If SPRecordsource("Prod_Bericht_Person_Listen", "", intZufallszahl, 300) = "" Then GoTo sprFehler
   
   intZufallsbetrag = (Int((21 * Rnd) + 1)) * 10
   
   Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Bericht_Person_Listen]")
      
   With rst
   
        intUms_ID = SPAktionsabfrage("Prod_Insert_Umsatz", 1, intUms_ID_extern, intKto_ID, "777", "123456", "50092100", _
                                     intZufallsbetrag, "EUR", Format(Date, "YYYYMMDD"), _
                                     .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, 0, _
                                     "987654", "76090500", _
                                     "DE1176090500987654", "GEODEF123", _
                                     "Sonderspende von " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " aus " & .Fields("Adr_Ort").Value, _
                                     "Sonderspende von " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & " aus " & .Fields("Adr_Ort").Value, _
                                     0, Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), 50, Format(Date, "YYYYMMDD"), _
                                     0, TempVars("Benutzer_ID").Value)
   
        intUms_ID_extern = intUms_ID_extern + 1
        
        End With
   
   
   Call Erfolgsmeldung(2, "Es wurde eine zufällige Spendenquittung für eine Person in der Datebank generiert", 1, True)
      
   Set rst = Nothing
   
   End If



Call Finanzmenü_aktualisieren
              

DoCmd.Hourglass False






On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Onlinebanking", "Schulungsdatenbank_Umsätze_erstellen", 0, Err.Description)


End Sub