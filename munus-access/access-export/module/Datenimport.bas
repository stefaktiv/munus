Option Compare Database
Option Explicit








'---------------------------------------------------------------------------------------
' Prozedur        : Datenimport_Anmeldungen
' Autor           : Stefan
' Datum           : 27.03.2017
' Letzte Änderung : 07.06.2021
' Beschreibung    : Funktion, um die Anmeldungen aus der eigenen Onlinekomponente auszulesen
'---------------------------------------------------------------------------------------
'
' 1. XML über die Schnittestelle aus der MySQL-Datenbank holen
' 2. Prod_Insert_Anmeldung  => Drop Table ##Onlineanmeldungen
'                           => Prod_Insert_Anmeldung_temp_Tabelle => Vorbereitung XML => INSERT INTO ##Onlineanmeldungen
'                           => Prod_Insert_Anmeldung_temp_zu_permanent => INSERT INTO dbo.XML FROM ##Onlineanmeldungen (soweit die XML_ID nicht schon in dbo.XML vorhanden ist)
'                           => SELECT ID, XML_ID, XML_Importiert FROM dbo.XML (mit ID in ##Onlineanmeldungen)
'                           => Drop Table ##Onlineanmeldungen
' 4. Prod_Insert_Anmeldung_IDs_ergänzen => Prüft und ergänzt die IDs von Personen, Adressen etc.


Public Sub Datenimport_Anmeldungen()

On Error GoTo sprFehler



Dim xmlDoc As New MSXML2.DOMDocument60

Dim rst As DAO.Recordset

Dim strParameter As String

Dim intAnzahlEintragungen As Integer
Dim intAnzahlEintragungenZR As Integer


On Error GoTo sprFehler

'Variablen zurücksetzen
intAnzahlEintragungen = 0
intAnzahlEintragungenZR = 0


'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60

'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Sub
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Anmeldung_URL").Value = vbNullString Or _
   TempVars("DE_Anmeldung_importiert").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Daten von " & _
                       "einer eigenen Anmelde-Datenbank zu importieren!", 3, True, False)
   Exit Sub
   End If



'Parameter zusammenstellen
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")


sprWiederholungsabfrage:


Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_Anmeldung_URL").Value, 1, "")


'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.selectSingleNode("Anmeldungen").childNodes.Length = 0 Then
   Call Erfolgsmeldung(2, "Es sind keine neuen Anmeldungen vorhanden, die importiert werden können!", 1, True)
   GoTo sprErgebnisausgabe
   End If


'Die Anmeldungen im XML-Format mittels Stored Procedure übergeben
Set rst = SPRecordset("Prod_Insert_Anmeldung", 1, xmlDoc.XML, TempVars("Benutzer_ID").Value)


'Prüfen, ob das Eintragen funktioniert hat, sonst aussteigen
If rst.EOF Then
   Call Erfolgsmeldung(2, "Fehler beim Übertragen der Anmeldedaten in den Server!", 3, True, False)
   GoTo sprErgebnisausgabe
   End If

'Zum ersten Datensatz springen
rst.MoveFirst
intAnzahlEintragungenZR = 0

'Alle neu hinzugefügten Anmeldungen einzeln durchlaufen
Do Until rst.EOF
   
   'Bei jeden neu importierten Datensatz mittels Stored Procedure ggf. vorhandene IDs ergänzen
   If rst.Fields("XML_Importiert").Value = 0 Then
      If SPAktionsabfrage("Prod_Insert_Anmeldung_IDs_ergänzen", 1, rst.Fields("ID").Value) = 0 Then
         Debug.Print "Fehler beim Ergänzen der IDs der Anmeldung mit ID " & rst.Fields("ID").Value
         End If
      End If
   
   
   strParameter = vbNullString
   strParameter = strParameter & "ID=" & rst.Fields("XML_ID").Value & "&"
   strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
   
   'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
   If Onlineschnittstelle(TempVars("DE_Anmeldung_importiert").Value, 1, strParameter, "Anmeldung_importiert") < 0 Then
      Call Erfolgsmeldung(2, "Fehler! Die Freizeitanmeldung konnte online nicht als importiert markiert werden: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
      GoTo sprWeiter
      End If
         
       
    'Zähler hochstellen und weitermachen
    If rst.Fields("XML_Importiert").Value = 0 Then
       intAnzahlEintragungen = intAnzahlEintragungen + 1
       intAnzahlEintragungenZR = intAnzahlEintragungenZR + 1
       End If
    

sprWeiter:
    
    rst.MoveNext
    Loop
      



sprErgebnisausgabe:

'Prüfen, ob genau 15 Anmeldungen eingelesen wurden - falls ja - Import noch einmal starten
If intAnzahlEintragungenZR = 15 Then
   intAnzahlEintragungenZR = 0
   Set xmlDoc = Nothing
   GoTo sprWiederholungsabfrage
   End If



'Erfolgsmeldung ausgeben
If isloaded("Infofenster Datenimport") = True Then
   
   Forms("Infofenster Datenimport").Form.Anmeldungen_Ticker.ForeColor = vbRed
   
   Select Case intAnzahlEintragungen
   
          Case Is = 0
               Forms("Infofenster Datenimport").Form.Anmeldungen_Ticker.Caption = "Es sind keine neuen Freizeitanmeldungen bei " & TempVars("DE_VER_URL").Value & " vorhanden!"
               If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
       
          Case Is > 0
               Forms("Infofenster Datenimport").Form.Anmeldungen_Ticker.Caption = "Es wurde(n) " & intAnzahlEintragungen & " Freizeitanmeldung(en) erfolgreich aus von " & TempVars("DE_VER_URL").Value & " importiert!"
               If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
       
          End Select
   End If
   
   

Set xmlDoc = Nothing



    


On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Datenimport_Anmeldungen", 0, Err.Description)



End Sub







'---------------------------------------------------------------------------------------
' Prozedur        : XML_Datenimport_Gruppen
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 19.05.2021
' Beschreibung    : Funktion, um die Gruppen der Freizeitanmeldungen auszulesen
'---------------------------------------------------------------------------------------
'
Public Sub Datenimport_Gruppen()

On Error GoTo sprFehler


Dim xmlDoc As New MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim xmlUnterknoten As IXMLDOMNode
Dim strParameter As String

Dim intAnzahlEintragungen As Integer
Dim intRes_ID As Integer



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Sub
   End If

'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Freizeit_Gruppe_einlesen_URL").Value = vbNullString Or TempVars("DE_Freizeit_Gruppe_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um Gruppen zu importieren!", 2, True)
   Exit Sub
   End If


'Die zuvor gespeicherten Freizeitoptionen müssen gelöscht werden
strParameter = vbNullString
strParameter = strParameter & "Res_Kategorie=100" & "&"
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_Freizeit_Gruppe_einlesen_URL").Value, 1, strParameter)
      
'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.selectSingleNode("Ressourcen").childNodes.Length = 0 Then
   'Call Erfolgsmeldung(2, "Es sind keine neuen Gruppen vorhanden, die importiert werden können!", 1, True)
   GoTo sprKeineNeueGruppen
   End If

   
'Knoten "Ressourcen" auswählen
Set xmlKnoten = xmlDoc.childNodes(1)

'Alle vorhandenen Gruppen einzeln durchlaufen
For Each xmlUnterknoten In xmlKnoten.childNodes
   
    'Prüfen, ob die aktuelle Gruppe der eigenen Anmeldedatenbank schon vorhanden ist - falls ja, weiter
    If SPCount("Res_ID", "Ressourcen", "Res_ID=" & xmlUnterknoten.childNodes.Item(6).nodeTypedValue) = 0 Then

       'Jetzt einen neue Gruppe erzeugen
       'Letzte Änderung: 26.05.2020 FZO_ID NULL statt 0 wg. Fremdschlüssel
       intRes_ID = SPAktionsabfrage("Prod_Insert_Ressource", 1, Null, CInt(xmlUnterknoten.childNodes.Item(4).nodeTypedValue), CInt(xmlUnterknoten.childNodes.Item(5).nodeTypedValue), _
                                    Null, CInt(xmlUnterknoten.childNodes.Item(0).nodeTypedValue), 0, 1, xmlUnterknoten.childNodes.Item(10).nodeTypedValue, 0, _
                                    0, 0, 0, 0, 0, 100, xmlUnterknoten.childNodes.Item(14).nodeTypedValue, xmlUnterknoten.childNodes.Item(15).nodeTypedValue, _
                                    0, 0, 0, 1, TempVars("Benutzer_ID").Value, 1)

       If intRes_ID = 0 Then GoTo sprFehler
           
       'Zähler um einen hochsetzen
       intAnzahlEintragungen = intAnzahlEintragungen + 1
       
       
       strParameter = vbNullString
       strParameter = strParameter & "Res_ID=" & intRes_ID & "&"
       strParameter = strParameter & "Res_ID_intern=" & xmlUnterknoten.childNodes.Item(0).nodeTypedValue & "&"
       strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
       
       'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
       If Onlineschnittstelle(TempVars("DE_Freizeit_Gruppe_importiert_URL").Value, 1, strParameter, "Ressource_importiert") < 0 Then
          Call Erfolgsmeldung(2, "Fehler! " & "Die Gruppe mit der ID " & xmlUnterknoten.childNodes.Item(0).nodeTypedValue & " konnte nicht als importiert markiert werden!", 2, True, False)
          GoTo sprWeiter
          End If
     
       End If
       
   
   
sprWeiter:
   
    Next xmlUnterknoten

   
   

'Sprungmarke, falls keine neuere Anmeldung mehr gefunden wurde
sprKeineNeueGruppen:


Set xmlKnoten = Nothing
Set xmlUnterknoten = Nothing
Set xmlDoc = Nothing




On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Datenimport_Gruppen", 0, Err.Description & _
                                                     "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
                                                     "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
                                                     "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
                                                     "Zeilentext      : " & xmlDoc.parseError.srcText)



End Sub



'---------------------------------------------------------------------------------------
' Prozedur        : Datenimport_Rückmeldungen_Anmeldebestätigungen
' Autor           : Stefan
' Datum           : 05.05.2021
' Letzte Änderung : 05.05.2021
' Beschreibung    : Funktion, um alle bestätigten Emails einzulesen
'---------------------------------------------------------------------------------------
'
Public Function Datenimport_Rückmeldungen_Anmeldebestätigungen() As Boolean

On Error GoTo sprFehler


Dim xmlDoc As New MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim xmlUnterknoten As IXMLDOMNode

Dim strPersFZ_ID As String
Dim strPersFZip As String
Dim strPersFZdatum As String
Dim strParameter As String
Dim intAnzahlEintragungen As Integer




'Variablen zurücksetzen
intAnzahlEintragungen = 0

'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60


'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_PersFZ_Link_einlesen_URL").Value = vbNullString Or TempVars("DE_PersFZ_Link_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Daten hinterlegt, um die bestätigten Emails von der eigenen Onlinedatenbank zu importieren!", 2, True, False)
   Exit Function
   End If




strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_PersFZ_Link_einlesen_URL").Value, 1, strParameter)


  
'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.childNodes.Length = 0 Then
   Call Erfolgsmeldung(2, "Keine neuere Anmeldung vorhanden", 1, True)
   GoTo sprKeineNeueBestätigungen
   End If

'Knoten "Bestätigungen" auswählen
Set xmlKnoten = xmlDoc.childNodes(1)

'Tickermeldung aktualisieren
If xmlKnoten.childNodes.Length > 0 Then
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.Caption = xmlKnoten.childNodes.Length & " Rückmeldungen vorhanden - Importvorgang wird gestartet"
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      DoEvents
      End If
   End If


'Alle vorhandenen Bestätigungen einzeln durchlaufen
For Each xmlUnterknoten In xmlKnoten.childNodes
    
    'Die Werte übernehmen
    strPersFZ_ID = xmlUnterknoten.childNodes.Item(1).nodeTypedValue
    strPersFZip = xmlUnterknoten.childNodes.Item(4).nodeTypedValue
    strPersFZdatum = Format(xmlUnterknoten.childNodes.Item(3).nodeTypedValue, "YYYYMMDD")
    
    'Die Werte prüfen
    If IsNumeric(strPersFZ_ID) = False Then GoTo sprNächsterKnoten
    
    'Prüfen, ob die Anmelde-ID überhaupt noch vorhanden ist
    If SPLookup("PersFZ_ID", "PersFZ", "PersFZ_ID=" & strPersFZ_ID) = 0 Then GoTo sprAusbuchen
    
    'Prüfen, ob das Email bereits bestätigt war
    If SPLookup("PersFZ_Teilnahmebestätigung_Emailrückmeldung", "PersFZ", "PersFZ_ID=" & strPersFZ_ID) <> -1 Then
               
       'Die Rückmeldung in der Datenbank vermerken - zuletzt geändert am: 25.05.2021
       If SPAktionsabfrage("Prod_Update_PersFZ", 1, CLng(strPersFZ_ID), , , , , , , , , , , -1, , strPersFZdatum, strPersFZip, , , , , , _
                           , , , , , , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
       
       
       '(((Logfile-Eintrag Freizeitanmeldung))) - zuletzt geändert am: 25.05.2021
       If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, CLng(strPersFZ_ID), "Der Teilnehmer hat den Eingang einer E-Mail bestätigt", 0, _
                           "Rückmeldung automatisch beim Datenimport eingetragen", TempVars("Benutzer_ID").Value, 1) = False Then
          Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
          End If
       
       End If
               
               
               
sprAusbuchen:
               
               
    'Die Bestätigung online auf synchronisiert stellen
    strParameter = vbNullString
    strParameter = strParameter & "PersFZ_ID=" & strPersFZ_ID & "&"
    strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

   
   'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
   If Onlineschnittstelle(TempVars("DE_PersFZ_Link_importiert_URL").Value, 1, strParameter, "Rueckmeldung_importiert") < 0 Then
      Call Erfolgsmeldung(2, "Fehler! Die Rückmeldung zur Anmeldebestätigung konnte online nicht als importiert markiert werden: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
      GoTo sprFehler
      End If
    
    
sprNächsterKnoten:
    
    'Anzahl der bearbeiteten Einträge hochsetzen
    intAnzahlEintragungen = intAnzahlEintragungen + 1
    
    Next xmlUnterknoten
   
   





sprKeineNeueBestätigungen:


'Funktion erfolgreich durchgeführt
Datenimport_Rückmeldungen_Anmeldebestätigungen = True


'Erfolgsmeldung ausgeben
Select Case intAnzahlEintragungen

       Case Is = 0
            If isloaded("Infofenster Datenimport") = True Then
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.ForeColor = vbRed
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.Caption = "Es liegen keine neuen Informationen über die Bestätigung des Erhalts von " & _
                                                                                     "zugesandten Teilnehmerbestätigungen vor!"
               If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
               End If
            
       Case Is = 1
            If isloaded("Infofenster Datenimport") = True Then
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.ForeColor = vbRed
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.Caption = intAnzahlEintragungen & " zugesandte Teilnehmerbestätigung wurde " & _
                                                   "durch den Empfänger bestätigt und mit der Datenbank synchronisiert!"
               If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
               End If
            
       Case Is > 1
            If isloaded("Infofenster Datenimport") = True Then
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.ForeColor = vbRed
               Forms("Infofenster Datenimport").Form.TN_Rückmeldung_Ticker.Caption = intAnzahlEintragungen & " zugesandte Teilnehmerbestätigungen wurden " & _
                                                   "durch den Empfänger bestätigt und mit der Datenbank synchronisiert!"
               If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
               End If
                   
       End Select





Set xmlUnterknoten = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing
    


On Error GoTo 0
Exit Function


sprFehler:

Datenimport_Rückmeldungen_Anmeldebestätigungen = False

If Fehler_Entwickler() = True Then Stop: Resume


  

Call Fehler("Datenimport", "Datenimport_Rückmeldungen_Anmeldebestätigungen", 0, Err.Description & _
            "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
            "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
            "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
            "Zeilentext      : " & xmlDoc.parseError.srcText)


Set xmlUnterknoten = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing


End Function



'---------------------------------------------------------------------------------------
' Prozedur        : XML_Datenimport_TLA
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 19.05.2021
' Beschreibung    : Funktion, um die Teilnehmerlistenanforderungen einzulesen
'---------------------------------------------------------------------------------------
'
Public Function Datenimport_Teilnehmerlistenanforderung() As Boolean

On Error GoTo sprFehler


Dim xmlDoc As New MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim xmlUnterknoten As IXMLDOMNode
Dim strParameter As String





Dim strFZ_online_MA_ZC As String
Dim strTLA_Listenart As String
Dim strTLA_IP As String
Dim strTicker As String

Dim intTLA_ID As Integer
Dim intFZ_ID As Integer
Dim intPers_ID As Integer
Dim intEmail_ID As Integer
Dim intMaxTLA_ID As Integer
Dim intMaxTLA_ID2 As Integer

Dim dTLA_Datum As String
Dim dTLA_Zeit As String

Dim intAnzahlEintragungen As Integer



On Error GoTo sprFehler


'Variablen zurücksetzen
intAnzahlEintragungen = 0


'Aktuell maximale ID der lokalen Tabelle holen
intMaxTLA_ID = Nz(SPMax("TLA_ID", "TLA_XML", "TLA_ID>0"), 0)   'leere Tabelle: 0




'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If

'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_TLA_einlesen_URL").Value = vbNullString Or TempVars("DE_TLA_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Daten hinterlegt, um die angeforderden Teilnehmerlisten zu importieren!", 2, True)
   Exit Function
   End If


'Die zuvor gespeicherten Freizeitoptionen müssen gelöscht werden
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_TLA_einlesen_URL").Value, 1, strParameter)

'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.childNodes.Length = 0 Then
   Call Erfolgsmeldung(2, "Keine neuere Teilnehmerlistenanforderung vorhanden!", 1, True)
   GoTo sprKeineNeueBestätigungen
   End If
   
   
   
'Knoten "Bestätigungen" auswählen
Set xmlKnoten = xmlDoc.childNodes(1)

'Tickermeldung aktualisieren
If xmlKnoten.childNodes.Length > 0 Then
   Forms("Infofenster Datenimport").Form.TLA_Ticker.ForeColor = vbRed
   Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption = xmlKnoten.childNodes.Length & " Teilnehmerlistenanforderungen vorhanden - Importvorgang wird gestartet"
   If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
   End If



'Alle vorhandenen Bestätigungen einzeln durchlaufen
For Each xmlUnterknoten In xmlKnoten.childNodes
    
    'Die Werte übernehmen
    If IsNumeric(xmlUnterknoten.childNodes.Item(0).nodeTypedValue) Then intTLA_ID = xmlUnterknoten.childNodes.Item(0).nodeTypedValue
    If IsNumeric(xmlUnterknoten.childNodes.Item(1).nodeTypedValue) Then intFZ_ID = xmlUnterknoten.childNodes.Item(1).nodeTypedValue
    If IsNumeric(xmlUnterknoten.childNodes.Item(2).nodeTypedValue) Then intPers_ID = xmlUnterknoten.childNodes.Item(2).nodeTypedValue
    If IsNumeric(xmlUnterknoten.childNodes.Item(3).nodeTypedValue) Then intEmail_ID = xmlUnterknoten.childNodes.Item(3).nodeTypedValue
    
    strFZ_online_MA_ZC = xmlUnterknoten.childNodes.Item(4).nodeTypedValue
    strTLA_Listenart = xmlUnterknoten.childNodes.Item(5).nodeTypedValue
    
    If IsDate(xmlUnterknoten.childNodes.Item(6).nodeTypedValue) Then dTLA_Datum = xmlUnterknoten.childNodes.Item(6).nodeTypedValue
    If IsDate(xmlUnterknoten.childNodes.Item(7).nodeTypedValue) Then dTLA_Zeit = xmlUnterknoten.childNodes.Item(7).nodeTypedValue
    
    strTLA_IP = xmlUnterknoten.childNodes.Item(8).nodeTypedValue
    
    
    'Jetzt die ausgelesenen Daten in die lokale Tabelle speichern
    If SPAktionsabfrage("Prod_Insert_TLA_XML", 1, intTLA_ID, intFZ_ID, intPers_ID, intEmail_ID, strFZ_online_MA_ZC, _
                        strTLA_Listenart, Format(dTLA_Datum, "YYYYMMDD"), dTLA_Zeit, strTLA_IP, 1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
       Call Erfolgsmeldung(1, "Fehler beim Ausführen des Datenimports!", 3, True, False, vbExclamation, "Fehlermeldung")
       GoTo sprNächsterKnoten
       End If
    
    
       strParameter = vbNullString
       strParameter = strParameter & "TLA_ID=" & intTLA_ID & "&"
       strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
       
       'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
       If Onlineschnittstelle(TempVars("DE_TLA_importiert_URL").Value, 1, strParameter, "TLA_importiert") < 0 Then
          Call Erfolgsmeldung(2, "Fehler! Die Teilnehmerlistenanforderung mit ID " & intTLA_ID & " konnte nicht als importiert markiert werden!", 2, True, False)
          GoTo sprNächsterKnoten
          End If
    

    
    'Anzahl der bearbeiteten Einträge hochsetzen
    intAnzahlEintragungen = intAnzahlEintragungen + 1
    
    
sprNächsterKnoten:
    
    Next xmlUnterknoten
   
   




sprKeineNeueBestätigungen:


'Funktion erfolgreich durchgeführt
Datenimport_Teilnehmerlistenanforderung = True


'Erfolgsmeldung ausgeben
Select Case intAnzahlEintragungen

       Case Is = 0
            Forms("Infofenster Datenimport").Form.TLA_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption = "Es liegen keine neuen Informationen über Teilnehmerlistenanforderungen vor!"
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                        
       Case Is = 1
            Forms("Infofenster Datenimport").Form.TLA_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption = intAnzahlEintragungen & " zugesandte Teilnehmerlistenanforderunge wurde " & _
                                                                       "eingelesen und mit der Datenbank synchronisiert!"
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                        
       Case Is > 1
            Forms("Infofenster Datenimport").Form.TLA_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption = intAnzahlEintragungen & " zugesandte Teilnehmerlistenanforderungen wurden " & _
                                                                          "eingelesen und mit der Datenbank synchronisiert!"
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                               
       End Select




Set xmlKnoten = Nothing
Set xmlUnterknoten = Nothing
Set xmlDoc = Nothing



'Jetzt die neue Anzahl von Teilnehmerlistenanforderungen aus der lokalen Tabelle holen
intMaxTLA_ID2 = Nz(SPMax("TLA_ID", "TLA_XML", "TLA_ID>0"), 0)   'leere Tabelle: 0


'Prüfen, ob die Anzahl der TLAs größer ist - falls ja, dann die entsprechende Funktion starten
If intMaxTLA_ID2 > intMaxTLA_ID Then
   
   'Tickerfenster aktualisieren
   strTicker = Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption
   
   Forms("Infofenster Datenimport").Form.TLA_Ticker.Caption = strTicker & vbCrLf & "Eingelesene Anforderungen werden bearbeitet"
   If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
   DoEvents
         
   'Jetzt die Funktion zur Abarbeitung starten
   If Funktion_neue_TLAs_abarbeiten(intMaxTLA_ID, intMaxTLA_ID2) = False Then
      Call Erfolgsmeldung(2, "Fehler bei der Abarbeitung der neuen Teilnehmerlistenanforderungen!", 2, True, True)
      Else
      Call Erfolgsmeldung(2, "Die eingelesenen Anforderungen wurden erfolgreich bearbeitet", 1, True, True)
      End If
   End If





On Error GoTo 0
Exit Function


sprFehler:

Datenimport_Teilnehmerlistenanforderung = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Set xmlKnoten = Nothing
Set xmlUnterknoten = Nothing
Set xmlDoc = Nothing
   
Call Fehler("Datenimport", "Datenimport_Teilnehmerlistenanforderung", 0, Err.Description & _
                                                                         "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
                                                                         "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
                                                                         "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
                                                                         "Zeilentext      : " & xmlDoc.parseError.srcText)



End Function



'---------------------------------------------------------------------------------------
' Prozedur        : XML_Datenimport_NLS
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 16.05.2021
' Beschreibung    : Funktion, um die Newslettersperren einzulesen
'---------------------------------------------------------------------------------------
'
Public Function Datenimport_Newslettersperren() As Boolean

On Error GoTo sprFehler


Dim xmlDoc As New MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim xmlUnterknoten As IXMLDOMNode
Dim strParameter As String
Dim intNLS_ID As Integer
Dim intNLS_ID_Max As Integer
Dim strNLS_Email_Adresse As String
Dim strNLS_IP As String
Dim intEmail_ID As Integer
Dim intAnzahlEmailadressen As Integer
Dim dNLS_Datum As Date
Dim dNLS_Zeit As Date

Dim intAnzahlEintragungen As Integer



'Variablen zurücksetzen
intAnzahlEintragungen = 0


'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_NLS_einlesen_URL").Value = vbNullString Or TempVars("DE_NLS_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Daten von Newslettersperren zu importieren!", 2, True)
   Exit Function
   End If


'Parameter zusammenstellen
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_NLS_einlesen_URL").Value, 1, strParameter)
      
'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.selectSingleNode("NLS").childNodes.Length = 0 Then
   
   'Es gibt keine Newslettersperren - Info ausgeben und aussteigen
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Es sind keine neuen Newslettersperren vorhanden!" & vbCrLf & _
                                                               Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
     
   GoTo sprKeineNeueBestätigungen
   End If




'Knoten "NLS" auswählen
Set xmlKnoten = xmlDoc.childNodes(1)

'Tickermeldung aktualisieren
If xmlKnoten.childNodes.Length > 0 Then
   Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
   Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = xmlKnoten.childNodes.Length & " Newslettersperren vorhanden - Importvorgang wird gestartet"
   If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
   DoEvents
   End If
   
   
'Alle vorhandenen Bestätigungen einzeln durchlaufen
For Each xmlUnterknoten In xmlKnoten.childNodes
    
    'Die Werte übernehmen
    If IsNumeric(xmlUnterknoten.childNodes.Item(0).nodeTypedValue) Then intNLS_ID = xmlUnterknoten.childNodes.Item(0).nodeTypedValue
    strNLS_Email_Adresse = xmlUnterknoten.childNodes.Item(1).nodeTypedValue
    If IsDate(xmlUnterknoten.childNodes.Item(2).nodeTypedValue) Then dNLS_Datum = xmlUnterknoten.childNodes.Item(2).nodeTypedValue
    If IsDate(xmlUnterknoten.childNodes.Item(3).nodeTypedValue) Then dNLS_Zeit = xmlUnterknoten.childNodes.Item(3).nodeTypedValue
    strNLS_IP = xmlUnterknoten.childNodes.Item(4).nodeTypedValue
    
    
    'Jetzt die ausgelesenen Daten in die lokale Tabelle speichern
    intNLS_ID_Max = SPAktionsabfrage("Prod_Insert_NLS_XML", 1, intNLS_ID, strNLS_Email_Adresse, Format(dNLS_Datum, "YYYYMMDD"), Format(dNLS_Zeit, "HH:MM:ss"), strNLS_IP, _
                                     1, Datum, 0, TempVars("Benutzer_ID").Value)
    
    If intNLS_ID_Max = 0 Then
       Call Erfolgsmeldung(1, "Fehler beim Ausführen des Datenimports der Newslettersperren!", 3, True, False, vbExclamation, "Fehlermeldung")
       GoTo sprFehler
       End If
    
    
    'Die Anzahl der vorhandenen E-Mailadressen in der Datenbank suchen
    intAnzahlEmailadressen = SPCount("Email_ID", "Emailadressen", "Email_Adresse='" & strNLS_Email_Adresse & "'")
    
    
    Select Case intAnzahlEmailadressen
    
           'Die E-Mailadresse ist nicht in der Datenbank vorhanden - Bestätigungsemail anstoßen
           Case Is = 0
                              
                strParameter = vbNullString
                strParameter = strParameter & "NLS_ID=" & intNLS_ID & "&"
                strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
                              
                'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
                If Onlineschnittstelle(TempVars("DE_NLS_Fehler_URL").Value, 1, strParameter, "Sperrungen_Fehler") < 0 Then
                   Call Erfolgsmeldung(2, "Fehler! Eine Newslettersperre für eine unbekannte E-Mailadresse konnte nicht sauber abgearbeitet werden!", 2, True, False)
                   GoTo sprNächsterKnoten
                   End If
       
                'Tickermeldung ausgeben
                Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Die E-Mailadresse " & strNLS_Email_Adresse & _
                                                                         " sollte für Newsletter gesperrt werden, ist aber nicht vorhanden!" & _
                                                                         vbCrLf & Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
                If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
                DoEvents
       
           
           ' Die E-Mailadresse ist einmal vorhanden - dann sperren
           Case Is = 1
           
                intEmail_ID = SPLookup("Email_ID", "Emailadressen", "Email_Adresse='" & strNLS_Email_Adresse & "'")
                
                If SPAktionsabfrage("Prod_Update_Emailadresse", 1, intEmail_ID, , , , , , 1, , , , TempVars("Benutzer_ID").Value, 1, "automatisch durch NLS") = 0 Then
                
                   'Tickermeldung ausgeben
                   Call Erfolgsmeldung(2, "Fehler beim Eintragen der Newslettersperre für die E-Mailadresse " & strNLS_Email_Adresse & " in die Datenbank!", 2, True, True)
                   DoEvents
          
                   Else
          
                   'Tickermeldung ausgeben
                   Call Erfolgsmeldung(2, "Newslettersperre für die E-Mailadresse " & strNLS_Email_Adresse & " in die Datenbank eingetragen", 0, True, True)
                   
                   DoEvents
          
                   'Jetzt den Datensatz auf bearbeitet stellen
                   If SPAktionsabfrage("Prod_Update_NLS_XML", 1, intNLS_ID_Max, , , , , , , , , 1, TempVars("Benutzer_ID").Value) = 0 Then
                      Call Erfolgsmeldung(1, "Fehler bei der Aktualisierung der Newslettersperre", 1, True, False, vbExclamation, "Fehlermeldung")
                      End If
          
                   End If
           
           
           'Die E-Mailadresse ist mehrfach vorhanden - aussteigen
           Case Else
                
                Meldung "Für die E-Mailadresse " & strNLS_Email_Adresse & " soll eine Newslettersperre eingetragen werden. " & _
                       "Sie ist aber mehrfach vorhanden." & vbCrLf & vbCrLf & "Aus diesem Grund wird der Importvorgang der Newslettersperren abgebrochen." & _
                       vbCrLf & vbCrLf & "Bitte führen Sie erst alle doppelten E-Mailadressen vorhanden und starten Sie den Importvorgang dann erneut!", vbExclamation, _
                       "E-Mailadresse mehrfach vorhanden"
                
                GoTo sprKeineNeueBestätigungen
           
           End Select
           
      
      strParameter = vbNullString
      strParameter = strParameter & "NLS_ID=" & intNLS_ID & "&"
      strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

      
      'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
      If Onlineschnittstelle(TempVars("DE_NLS_importiert_URL").Value, 1, strParameter, "NLS_synchronisiert") < 0 Then
         Call Erfolgsmeldung(2, "Fehler! Die Newslettersperre konnte online nicht als importiert markiert werden: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
         GoTo sprWeiter
         End If
    
    
sprNächsterKnoten:
    
    'Anzahl der bearbeiteten Einträge hochsetzen
    intAnzahlEintragungen = intAnzahlEintragungen + 1
    
    
sprWeiter:
    
    Next xmlUnterknoten
   
   





sprKeineNeueBestätigungen:


'Funktion erfolgreich durchgeführt
Datenimport_Newslettersperren = True


'Erfolgsmeldung ausgeben
Select Case intAnzahlEintragungen

       Case Is = 0
            Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Es liegen keine neuen Informationen über Newslettersperren vor!" & vbCrLf & _
                                                                          Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                        
       Case Is = 1
            Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = intAnzahlEintragungen & " Newslettersperre wurde " & _
                                                                       "eingelesen und mit der Datenbank synchronisiert!" & vbCrLf & _
                                                                          Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                        
       Case Is > 1
            Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
            Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = intAnzahlEintragungen & " Newslettersperren wurden " & _
                                                                          "eingelesen und mit der Datenbank synchronisiert!" & vbCrLf & _
                                                                          Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
            If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            DoEvents
                               
       End Select



Set xmlUnterknoten = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing



On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Datenimport_Newslettersperren = False

  
Call Fehler("Datenimport", "Datenimport_Newslettersperren", 0, Err.Description & _
            "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
            "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
            "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
            "Zeilentext      : " & xmlDoc.parseError.srcText)



Set xmlUnterknoten = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing


End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Datenimport_Newsletterabos
' Autor           : Stefan Bauer
' Datum           : 29.06.2014
' Letzte Änderung : 16.05.2021
' Beschreibung    : Funktion um die Newsletterabos einzulesen
'---------------------------------------------------------------------------------------
'
Public Function Datenimport_Newsletterabos() As Boolean

Dim xmlDoc As New MSXML2.DOMDocument60
Dim strParameter As String

Dim rst As DAO.Recordset

Dim intAnzahlEintragungen As Integer


On Error GoTo sprFehler


'Variablen zurücksetzen
intAnzahlEintragungen = 0


'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Newsletterabos_einlesen_URL").Value = vbNullString Or TempVars("DE_Newsletterabos_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Daten von Newsletterabos zu importieren!", 2, True)
   Exit Function
   End If


'Parameter für den Datenabruf zusammenstellen
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_Newsletterabos_einlesen_URL").Value, 1, strParameter)
      
'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.selectSingleNode("Newsletterabos").childNodes.Length = 0 Then
   
   'Es gibt keine Newsletterabos - Info ausgeben und aussteigen
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Es sind keine neuen Newsletterabos vorhanden!" & vbCrLf & _
                                                            Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
     
   GoTo sprKeineNeueNewsletterabos
   End If
   
   
'Die Anmeldungen im XML-Format mittels Stored Procedure übergeben
If SPAktionsabfrage("Prod_Insert_NLA_XML", 1, xmlDoc.XML, TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
   
'Jetzt die neu eingefügten IDs zurückbekommen
Set rst = SPRecordset("Prod_Insert_NLA_XML_Select", 0)

'Prüfen, ob das Eintragen funktioniert hat, sonst aussteigen
If rst.EOF Then
   Call Erfolgsmeldung(2, "Fehler beim Übertragen der Daten zu den Newsletterabos in den Server!", 2, True)
   Exit Function
   End If

'Zum ersten Datensatz springen
rst.MoveFirst

'Alle neu hinzugefügten Newsletterabos einzeln durchlaufen
Do Until rst.EOF
   
   'Bei jeden neu importierten Datensatz mittels Stored Procedure ggf. vorhandene IDs von E-Mailadressen ergänzen
   If SPAktionsabfrage("Prod_Insert_NLA_XML_IDs", 0, rst.Fields("NLA_ID").Value, TempVars("Benutzer_ID").Value) > 0 Then
      'Debug.Print "Die IDs von bereits vorhandenen E-Mailadressen wurden ergänzt"
      End If
   
   'Das Newsletterabo online auf importiert stellen
   strParameter = vbNullString
   strParameter = strParameter & "NLA_ID=" & rst.Fields("NLA_ID_online").Value & "&"
   strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
       
   'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
   If Onlineschnittstelle(TempVars("DE_Newsletterabos_importiert_URL").Value, 1, strParameter, "Newsletterabo_importiert") < 0 Then
      Call Erfolgsmeldung(2, "Das Newsletterabo mit der Datenbank-ID " & rst.Fields("NLA_ID").Value & " konnte nicht als importiert markiert werden!", 2, True, False)
      GoTo sprWeiter
      End If
          
    'Zähler hochstellen und weitermachen
    intAnzahlEintragungen = intAnzahlEintragungen + 1
        
sprWeiter:
    
    rst.MoveNext
    Loop



'Jetzt die Abarbeitung auf dem SQL-Server beginnen
If SPAktionsabfrage("Prod_Insert_NLA_XML_Abarbeitung", 0, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value) > 0 Then
   Debug.Print "Abarbeitung der neuen Newsletterabos erfolgreich durchgeführt"
   End If

'Erfolgsmeldung ausgeben
If intAnzahlEintragungen > 0 Then
   
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Es wurde(n) " & intAnzahlEintragungen & " Newsletterabos erfolgreich importiert!" & vbCrLf & _
                                                               Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
                                                               
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
   
   Else
   
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.NLS_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.NLS_Ticker.Value = "Es sind keine neuen Newsletterabos vorhanden!" & vbCrLf & _
                                                               Forms("Infofenster Datenimport").Form.NLS_Ticker.Value
                                                               
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
   
   End If




'Sprungmarke, falls keine neuere Anmeldung mehr gefunden wurde
sprKeineNeueNewsletterabos:


Set xmlDoc = Nothing

Datenimport_Newsletterabos = True


On Error GoTo 0
Exit Function


sprFehler:

Datenimport_Newsletterabos = False

Call Fehler("Datenimport", "Datenimport_Newsletterabos", 0, Err.Description)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_URL_auslesen
' Autor          : Stefan
' Datum          : 09.06.2017
' Beschreibung   : Funktion, um den Quelltext einer Domain auszulesen
'---------------------------------------------------------------------------------------
'
Function Funktion_URL_auslesen(strPrüfdomain As String, bFormatieren As Boolean) As String

Dim HttpReq As New MSXML2.XMLHTTP60
Dim vartemp As Variant
Dim varTemp2 As Variant

'Bewusst ohne Fehlermeldung: nicht erreichbare Adresse ergibt leeren Text, der Aufrufer prüft
On Error Resume Next


'Aussteigen, wenn Domainname zu lang
If Len(strPrüfdomain) > 2000 Then Exit Function

'Variable zurücksetzen
vartemp = ""

HttpReq.Open "get", strPrüfdomain, False
HttpReq.send

'Quelltext übernehmen
vartemp = HttpReq.responseText

HttpReq.abort

Set HttpReq = Nothing

'Text formatieren, falls notwendig
If bFormatieren = True Then
   varTemp2 = Funktion_Quelltext_umformatieren(vartemp)
   End If

'Jetzt den bereinigten Wert übergeben
Funktion_URL_auslesen = vartemp


Exit Function



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Quelltext_umformatieren
' Autor          : Stefan
' Datum          : 09.06.2017
' Beschreibung   : Funktion, um den Quelltext einer Domain zu formatieren
'---------------------------------------------------------------------------------------
'
Function Funktion_Quelltext_umformatieren(strEingabestring As Variant)
On Error GoTo sprFehler


'Sonderzeichen ersetzen
strEingabestring = Replace(strEingabestring, "&#x00E4;", "ä")
strEingabestring = Replace(strEingabestring, "&#x00C4;", "Ä")
strEingabestring = Replace(strEingabestring, "&#x00F6;", "ö")
strEingabestring = Replace(strEingabestring, "&#x00D6;", "Ö")
strEingabestring = Replace(strEingabestring, "&#x00FC;", "ü")
strEingabestring = Replace(strEingabestring, "&#x00DC;", "Ü")
strEingabestring = Replace(strEingabestring, "&#x00E4;", "ä")
strEingabestring = Replace(strEingabestring, "&#x00df;", "ß")
strEingabestring = Replace(strEingabestring, "%2527", "´") 'Eigentlich ein ' - allerdings gibt das Probleme bei suchen
strEingabestring = Replace(strEingabestring, "%2B", " ")

Funktion_Quelltext_umformatieren = strEingabestring

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "Funktion_Quelltext_umformatieren")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Importmenü
' Autor          : Stefan
' Datum          : 17.11.2017
' Beschreibung   : Funktion, um die Daten aus der XML-Tabelle in das Importformular zu übernehmen
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Importmenü(intXMLid As Long) As Boolean

On Error GoTo sprFehler


Dim varPers_Religion As Variant



Dim rst As DAO.Recordset




'Die Datengrundlage für die Zusatzoptionen erzeugen
If SPRecordsource("Prod_Aufruf_XML_Res", "", intXMLid, 1) = "" Then GoTo sprFehler

'Das Importmenü öffnen
DoCmd.OpenForm "Import Menü", acNormal, , , acFormEdit, acWindowNormal

'Den Recordset holen
Set rst = SPRecordset("Prod_Aufruf_Importmenü", 1, intXMLid)



'Jetzt die Daten übertragen
With rst
           
     'Fehler abfangen
     If .EOF Then GoTo sprFehler
           
     'Wenn schon eine Freizeitanmeldung besteht, dann kann man sich den Rest sparen
     If .Fields("PersFZ_ID").Value > 0 Then
        
        'Kurze Vorprüfung, ob die alte Freizeitanmeldung ggf. zwischenzeitlich entfernt wurde
        If SPCount("PersFZ_ID", "PersFZ", "PersFZ_ID=" & .Fields("PersFZ_ID").Value & " AND " & _
                                          "Pers_ID=" & .Fields("Pers_ID").Value) = 0 Then GoTo sprBereitsGelöscht

        
        Select Case Meldung("Offensichtlich besteht schon eine Verknüpfung zwischen der Person und der Freizeit!" & vbCrLf & vbCrLf & _
                      "Wollen Sie direkt zu der Anmeldung springen?" & vbCrLf & vbCrLf & _
                      "(Ggf. neu eingegebene Daten werden dann nicht importiert)", vbInformation + vbYesNo, "Anmeldung bereits vorhanden!")
                  
               Case vbYes
               
                    'Jetzt das Anmeldemenü aufrufen
                    If Aufruf_Anmeldemenü(.Fields("PersFZ_ID").Value, 1) = False Then
                       Meldung "Fehler beim Aufruf der Freizeitanmeldung im Anmeldung-Menü!", vbExclamation, "Fehlermeldung!"
                       GoTo sprFehler
                       Else
                       intPersonAufrufart = 1 'Ändern der Person beim Aufruf aus dem Anmeldemenü ermöglichen
                       DoCmd.Close acForm, "Import Menü", acSaveNo
                       
                       'Prüfen, ob der XML-importierte Datensatz schon als importiert markiert ist
                       If SPLookup("XML_importiert", "XML", "ID=" & intXMLid) = False Then
                          
                          'Code zuletzt geändert am: 14.10.2020
                          If SPAktionsabfrage("Prod_Update_XML", 0, intXMLid, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value) = 0 Then
                             Call Erfolgsmeldung(2, "Fehler beim Datenimport! Der importierte Datensatz konnte nicht als ausgetragen werden!", 3, True, False, vbExclamation, "Fehlermeldung")
                             Else
                               
                             'Hauptmenü aktualisieren
                             Forms("Hauptmenü").Unterformular_Import.Form.Filter = Forms("Hauptmenü").Unterformular_Import.Form.Filter
                               
                             End If
                          End If
                          
                       GoTo sprAusstieg
                       End If
                      
               End Select
               
        End If
     
     
sprBereitsGelöscht:
     
     
     'Die Prüfung ob ein Führungszeugnis erforderlich ist kommt vor allem anderen
     If .Fields("FÜZ_erforderlich").Value = False Then
        
        If .Fields("XML_Status_Person").Value >= 300 Then
           Forms("Import Menü").PersFZ_Status_Person.ForeColor = vbGreen
           End If
        
        Else
        
        Forms("Import Menü").PersFZ_Status_Person.ForeColor = vbRed
        
        'Ein Führungszeugnis ist erforderlich - jetzt prüfen, ob der Benutzer eines anfordern darf
        If TempVars("Benutzer_Führungszeugnis_email").Value = False Then
           
           Select Case Meldung("Es handelt sich um eine Mitarbeiteranmeldung und der angemeldete Mitarbeiter benötigt offensichtlich " & _
                               "noch ein Führungszeugnis um für diese Freizeit als Mitarbeiter eingetragen zu werden!" & vbCrLf & vbCrLf & _
                               "Leider fehlt Ihnen die Berechtigung um bei dem Mitarbeiter ein Führungszeugnis anzufordern." & vbCrLf & vbCrLf & _
                               "Soll der Importvorgang abgebrochen werden?", vbQuestion + vbYesNo, "Mitarbeiter ohne aktuelles Führungszeugnis")
                               
                  Case vbYes
                       DoCmd.Close acForm, "Import Menü", acSaveNo
                       GoTo sprAusstieg
                  
                  End Select

           End If
        End If
     
     
     'Den Status der Person eintragen, wenn vorhanden - sonst Standardwert "Teilnehmer" setzen
     If .Fields("XML_Status_Person").Value > 0 Then
        Forms("Import Menü").PersFZ_Status_Person.Value = .Fields("XML_Status_Person").Value
        Else
        Forms("Import Menü").PersFZ_Status_Person.Value = 100
        End If
     
     'Den Wert des Dropdown-Feldes setzen
     Forms("Import Menü").PersFZ_Status_Person_Klartext.Value = Forms("Import Menü").PersFZ_Status_Person.Value
     
     
     'Bei bereits vorhandenen Personen prüfen, ob ein Hinderungsgrund aufgrund eines Führungszeugnisses vorliegt
     If .Fields("Pers_ID").Value > 0 Then
        
        'Ein relevanter Eintrag ist vorhanden
        If SPCount("FÜZ_ID", "Führungszeugnisse", "Pers_ID=" & .Fields("Pers_ID").Value & " AND " & _
                                                  "FÜZ_72a_Abs1_SGB_8<>0") > 0 Then
           
           'Prüfen, ob ein Leserecht für Führungszeugnisse besteht
           If TempVars("Benutzer_Führungszeugnis_sehen").Value = True Then
              Select Case Meldung("Achtung! Die Person hat im Führungszeugnis einen relevanten Eintrag gem. § 72 a Abs. 1 SGB 8!!!" & vbCrLf & vbCrLf & _
                                  "Es wird empfohlen die Anmeldung abzubrechen um das weitere Vorgehen prüfen zu können!" & vbCrLf & vbCrLf & _
                                  "Falls die Anmeldung fortgesetzt wird, wird dies bei den Einträgen zum Führungszeugnis der Person mitprotokolliert!" & vbCrLf & vbCrLf & _
                                  "Soll die Anmeldung abgebrochen werden?", vbYesNo + vbExclamation, "Relevanter Eintrag gem. § 72 a Abs. 1 SGB 8 vorhanden!")
                                  
                     'Vorgang abbrechen
                     Case vbYes
                          DoCmd.Close acForm, "Import Menü", acSaveNo
                          GoTo sprAusstieg
                           
                     'Protokolliert weitermachen
                     Case vbNo
                          
                          'Logeintrag erzeugen
                          If Funktion_Logeintrag_Führungszeugnis(.Fields("Pers_ID").Value, Null, .Fields("XML_FZ_ID").Value, 0, _
                                                                 "Freizeitanmeldung für FZ Nr. " & .Fields("XML_FZ_ID").Value & _
                                                                 " trotz Warnhinweis bzgl. Eintrag gem. § 72 a Abs. 1 SGB 8 erstellt.") = False Then
                             Meldung "Fehler beim Erstellen des Logeintrages!", vbExclamation, "Logeintrag konnte nicht erstellt werden"
                             End If
                           
                           
                     End Select
              
              
              'Es besteht kein Leserecht für Führungszeugnisse. Dann mit Verweis aussteigen
              Else
              
              Meldung "Die Freizeitanmeldung kann aufgrund eines Problems mit einem Führungszeugnis nicht abgeschlossen werden!" & vbCrLf & vbCrLf & _
                     "Sie haben jedoch nicht die ausreichende Berechtigung um die nötigen Informationen abzurufen!" & vbCrLf & vbCrLf & _
                     "Bitte wenden Sie sich an einen Mitarbeiter, mit voller Berechtigter (z.B. Beauftragter für Führungszeugnisse)", vbExclamation, _
                     "Abbruch des Anmeldevorgangs aufgrund eines Problems mit einem Führungszeugnis"
              
              DoCmd.Close acForm, "Import Menü", acSaveNo
              GoTo sprAusstieg
              
              End If
                                                  
           End If
        
        End If
     
     'Erst einmal alle Daten eintragen, die bereits richtig formatiert feststehen
     Forms("Import Menü").Pers_Vorname.Value = .Fields("XML_Vorname").Value
     Forms("Import Menü").Pers_Nachname.Value = .Fields("XML_Nachname").Value
     Forms("Import Menü").Pers_Geburtsdatum.Value = .Fields("XML_Geburtstag").Value
     Forms("Import Menü").Pers_Geschlecht.Value = .Fields("XML_Geschlecht").Value
     Forms("Import Menü").Pers_Geschlecht_Klartext.Value = Forms("Import Menü").Pers_Geschlecht.Value
     Forms("Import Menü").Adr_PLZ.Value = .Fields("XML_PLZ").Value
     Forms("Import Menü").Adr_Ort.Value = .Fields("XML_Ort").Value
     
     'Die Emailadresse vorher auf Richtigkeit überprüfen
     If Not IsNull(.Fields("XML_Emailadresse").Value) Then
        If Not IsNull(.Fields("XML_Gruppe_ID").Value) And .Fields("XML_Gruppe_ID").Value <> 0 Then
           Forms("Import Menü").Email_Adresse.Value = Emailadresse_prüfen(.Fields("XML_Emailadresse").Value, True, 6)
           Else
           Forms("Import Menü").Email_Adresse.Value = Emailadresse_prüfen(.Fields("XML_Emailadresse").Value, False, 6)
           End If
        End If
          
     Forms("Import Menü").XML_ID.Value = .Fields("XML_ID").Value
     Forms("Import Menü").Pers_Religion.Value = .Fields("XML_Konfession").Value
          
     'Wenn es sich um eine Freizeitanmeldung über die eigene Webseite handelt, dann alle weiteren Daten übernehmen
     
     Forms("Import Menü").Adr_Straße.Value = Replace(.Fields("XML_Straße").Value, "'", "`")
     Forms("Import Menü").Adr_Nr_von.Value = .Fields("XML_Nr_von").Value
     Forms("Import Menü").Adr_Nr_bis.Value = .Fields("XML_Nr_bis").Value
     Forms("Import Menü").Adr_Buchstabe.Value = .Fields("XML_Buchstabe").Value
     Forms("Import Menü").Adr_Zusatz.Value = .Fields("XML_Zusatz").Value
     Forms("Import Menü").Tel_Landesvorwahl.Value = .Fields("XML_Tel_Landesvorwahl").Value
     Forms("Import Menü").Tel_Vorwahl.Value = .Fields("XML_Tel_Vorwahl").Value
     Forms("Import Menü").Tel_Rufnummer.Value = .Fields("XML_Telefon").Value
     Forms("Import Menü").Handy_Landesvorwahl.Value = .Fields("XML_Handy_Landesvorwahl").Value
     Forms("Import Menü").Handy_Vorwahl.Value = .Fields("XML_Handy_Vorwahl").Value
     Forms("Import Menü").Handy_Rufnummer.Value = .Fields("XML_Handy").Value
     Forms("Import Menü").Fax_Landesvorwahl.Value = .Fields("XML_Fax_Landesvorwahl").Value
     Forms("Import Menü").Fax_Vorwahl.Value = .Fields("XML_Fax_Vorwahl").Value
     Forms("Import Menü").Fax_Rufnummer.Value = .Fields("XML_Fax").Value
     Forms("Import Menü").PersFZ_Anmeldedatum.Value = .Fields("XML_Anmeldedatum").Value
     Forms("Import Menü").PersFZ_Anmeldezeit.Value = Mid$(.Fields("XML_Anmeldezeit").Value, 1, 8)
     Forms("Import Menü").PersFZ_Aufmerksam.Value = DLookup("Kat_Klartext", "ptProd_Aufruf_Katalogwerte_44", "Kat_Wert=" & Nz(.Fields("XML_Aufmerksam").Value, 0))
     Forms("Import Menü").FZ_ID.Value = .Fields("XML_FZ_ID").Value
    
     If Not IsNull(.Fields("XML_Hinweis").Value) And .Fields("XML_Hinweis").Value <> "" Then
        Forms("Import Menü").PersFZ_Hinweistext.Value = .Fields("XML_Hinweis").Value
        Call Tickertext(Forms("Import Menü").PersFZ_Hinweistext, .Fields("XML_Hinweis").Value, 1, True, True)
        End If
    
     If Not IsNull(.Fields("XML_Gruppe").Value) And .Fields("XML_Gruppe").Value <> "" Then
        Forms("Import Menü").PersFZ_Gruppenanmeldung_durch.Value = .Fields("XML_Gruppe").Value
        'Forms("Import Menü").Ticker.caption = "Informationen zur Gruppe in Reiter 1a vorhanden" & vbCrLf & Forms("Import Menü").Ticker.caption
        End If
       
     'Je nachdem ob Zusatzoptionen vorhanden sind, den entsprechenden Reiter einblenden
     If .Fields("XML_Anzahl_FZO").Value > 0 Then
        Forms("Import Menü").Datenimport_Seite_DÜ3.visible = True
        Forms("Import Menü").Datenimport_Unterformular_Zusatzoptionen.Form.Filter = "XML_Res_ID>0"
        Forms("Import Menü").Datenimport_Unterformular_Zusatzoptionen.Form.FilterOn = True
        Else
        Forms("Import Menü").Datenimport_Seite_DÜ3.visible = False
        End If
               
     If Not IsNull(.Fields("XML_Gruppenleiter").Value) Then
        Forms("Import Menü").XML_Gruppenleiter.Value = .Fields("XML_Gruppenleiter").Value
        If Forms("Import Menü").XML_Gruppenleiter.Value = True Then
           Forms("Import Menü").XML_Gruppe_ID.Value = .Fields("XML_ID").Value
           End If
        End If
               
     If Not IsNull(.Fields("XML_Gruppe_ID").Value) And .Fields("XML_Gruppe_ID").Value <> 0 Then
        Forms("Import Menü").XML_Gruppe_ID.Value = .Fields("XML_Gruppe_ID").Value
        End If
                
     If Not IsNull(.Fields("XML_Gruppenleiter_Code").Value) Then
        Forms("Import Menü").XML_Gruppenleiter_Code.Value = .Fields("XML_Gruppenleiter_Code").Value
        End If
               
     If Not IsNull(.Fields("XML_Geschwisterrabatt").Value) Then
        Forms("Import Menü").XML_Geschwisterrabatt.Value = .Fields("XML_Geschwisterrabatt").Value
        End If
                        
     If Not IsNull(.Fields("XML_Optionsfeld_1_Beschr").Value) Then
        Forms("Import Menü").XML_Optionsfeld_1_Beschr.Value = .Fields("XML_Optionsfeld_1_Beschr").Value
        End If
                        
     If Not IsNull(.Fields("XML_Optionsfeld_1").Value) And .Fields("XML_Optionsfeld_1").Value <> "" Then
        Forms("Import Menü").XML_Optionsfeld_1.Value = .Fields("XML_Optionsfeld_1").Value
        Forms("Import Menü").XML_Optionsfeld_1_Beschr.Value = .Fields("XML_Optionsfeld_1_Beschr").Value
        Call Erfolgsmeldung(2, "Informationen zu Zusatzoption 1 in Reiter 1a vorhanden", 1, False, True)
        End If
       
     If Not IsNull(.Fields("XML_Optionsfeld_2_Beschr").Value) Then
        Forms("Import Menü").XML_Optionsfeld_2_Beschr.Value = .Fields("XML_Optionsfeld_2_Beschr").Value
        End If
        
     If Not IsNull(.Fields("XML_Optionsfeld_2").Value) And .Fields("XML_Optionsfeld_2").Value <> "" Then
        Forms("Import Menü").XML_Optionsfeld_2.Value = .Fields("XML_Optionsfeld_2").Value
        Forms("Import Menü").XML_Optionsfeld_2_Beschr.Value = .Fields("XML_Optionsfeld_2_Beschr").Value
        Call Erfolgsmeldung(2, "Informationen zu Zusatzoption 2 in Reiter 1a vorhanden", 1, False, True)
        End If
               
     If Not IsNull(.Fields("XML_Optionsfeld_3_Beschr").Value) Then
        Forms("Import Menü").XML_Optionsfeld_3_Beschr.Value = .Fields("XML_Optionsfeld_3_Beschr").Value
        End If
        
     If Not IsNull(.Fields("XML_Optionsfeld_3").Value) And .Fields("XML_Optionsfeld_3").Value <> "" Then
        Forms("Import Menü").XML_Optionsfeld_3.Value = .Fields("XML_Optionsfeld_3").Value
        Forms("Import Menü").XML_Optionsfeld_3_Beschr.Value = .Fields("XML_Optionsfeld_3_Beschr").Value
        Call Erfolgsmeldung(2, "Informationen zu Zusatzoption 3 in Reiter 1a vorhanden", 1, False, True)
        End If
                   
     GoTo sprEndeDatenübernahme
     

     'Fehlermeldung ausgeben, da es sich offensichtlich um eine fehlerhaft eingelesene Freizeitanmeldung handelt
     Call Erfolgsmeldung(2, "Fehler! Die Anmeldung scheint nicht aus dem Bestand von " & TempVars("DE_VER_URL") & " zu stammen!", 3, True, False)
     Exit Function
      

sprEndeDatenübernahme:

     .Close
     End With

Set rst = Nothing



                   
'*** Jetzt die einzelnen IDs übernehmen ***

'Dazu den Recordset holen
Set rst = SPRecordset("Prod_Aufruf_Importmenü_Farben", 1, intXMLid)


With rst
          
     'Fehler abfangen
     If .EOF Then GoTo sprFehler
          
     'ID und Farbe der Person eintragen
     Forms("Import Menü").Pers_ID.Value = .Fields("Pers_ID").Value
     Call Datenimport_Farbe_Person_einstellen(.Fields("Pers_Farbe").Value)
     
     'ID und Farbe der Adresse eintragen
     Forms("Import Menü").Adr_ID.Value = .Fields("Adr_ID").Value
     Forms("Import Menü").PersAdr_ID.Value = .Fields("PersAdr_ID").Value
     Call Datenimport_Farbe_Adresse_einstellen(.Fields("Adr_Farbe").Value, .Fields("PersAdr_Farbe").Value)
     
     'ID und Farbe der E-Mailadresse eintragen
     Forms("Import Menü").Email_ID.Value = .Fields("Email_ID").Value
     Forms("Import Menü").PersEmail_ID.Value = .Fields("PersEmail_ID").Value
     Call Datenimport_Farbe_Emailadresse_einstellen(.Fields("Email_Farbe").Value, .Fields("PersEmail_Farbe").Value)

     'ID und Farbe der Rufnummer eintragen
     Forms("Import Menü").Tel_ID.Value = .Fields("Tel_ID").Value
     Forms("Import Menü").PersTel_ID.Value = .Fields("PersTel_ID").Value
     Call Datenimport_Farbe_Rufnummer_einstellen(.Fields("Tel_Farbe").Value, .Fields("PersTel_Farbe").Value)
     
     'ID und Farbe der Handynummer eintragen
     Forms("Import Menü").Handy_ID.Value = .Fields("Handy_ID").Value
     Forms("Import Menü").PersHandy_ID.Value = .Fields("PersHandy_ID").Value
     Call Datenimport_Farbe_Handynummer_einstellen(.Fields("Handy_Farbe").Value, .Fields("PersHandy_Farbe").Value)
     
     'ID und Farbe der Faxnummer eintragen
     Forms("Import Menü").Fax_ID.Value = .Fields("Fax_ID").Value
     Forms("Import Menü").PersFax_ID.Value = .Fields("PersFax_ID").Value
     Call Datenimport_Farbe_Faxnummer_einstellen(.Fields("Fax_Farbe").Value, .Fields("PersFax_Farbe").Value)
     
     'Wenn die Person schon existiert, dann ggf. die Religionszugehörigkeit nachtragen
     If .Fields("Pers_ID").Value > 0 Then
        If Forms("Import Menü").Pers_Religion.Value > 1 Then
           
           varPers_Religion = SPLookup("Pers_Religion", "Personen", "Pers_ID=" & .Fields("Pers_ID").Value)
           
           If Leer(varPers_Religion) = True Or varPers_Religion <> Forms("Import Menü").Pers_Religion.Value Then
              
              'Religion updaten - zuletzt geändert am: 12.02.2019
              If SPAktionsabfrage("Prod_Update_Person", 1, .Fields("Pers_ID").Value, , , , , , , , , , , Forms("Import Menü").Pers_Religion.Value, _
                                  , , , , , TempVars("Benutzer_ID").Value, 1) > 0 Then
                 Call Erfolgsmeldung(2, "Die Religionszugehörigkeit der bereits bestehenden Person wurde aktualisiert!", 1, True, True)
                 End If
              End If
           
           End If
        End If
        
     
     'Den Klartextwert der Religion setzen
     Forms("Import Menü").Pers_Religion_Klartext.Value = Forms("Import Menü").Pers_Religion.Value
        
        
     .Close
     End With




'Zum Anfang des ausgewählten Feldes springen
Forms("Import Menü").Pers_Vorname.SelStart = 0


sprAusstieg:

Set rst = Nothing

'Die Daten wurden erfolgreich ins Datenimport-Menü übertragen
Aufruf_Importmenü = True


  


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Aufruf_Importmenü", 0, Err.Description)

Set rst = Nothing


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_neue_TLAs_abarbeiten
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 19.02.2020
' Beschreibung    : Funktion zur Abarbeitung der eingegangenen Teilnehmerlistenanforderungen
'------------------------------------------------------------------------------------------
'
Function Funktion_neue_TLAs_abarbeiten(intTLA_ID_min As Integer, intTLA_ID_max As Integer) As Boolean

On Error GoTo sprFehler

Dim rst As DAO.Recordset




'Datenbasis öffnen
Set rst = SPRecordset("Prod_Aufruf_TLA_unbearbeitet", 1, intTLA_ID_min, intTLA_ID_max)

'Falls kein Treffer vorhanden ist, dann Fehlermeldung ausgeben
If rst.EOF = True Then
   Call Erfolgsmeldung(2, "Fehler beim Import der Teilnehmerlistenanforderungen - keine Treffer gefunden!", 2, True, False)
   Funktion_neue_TLAs_abarbeiten = True
   Exit Function
   End If


'Den Datensatz in der XML-Tabelle öffnen
With rst
     
     'Zum ersten Datensatz gehen
     .MoveFirst
     
     
     'Große Durchlaufschleife öffnen
     Do Until .EOF
        
        'Tickerfenster aktualisieren
        Call Erfolgsmeldung(2, "Bearbeite Teilnehmerlistenanforderung für " & .Fields("FZ_Titel_Geschlecht").Value & " " & _
                                .Fields("FZ_Titel").Value & " vom " & .Fields("FZ_Beginn").Value & " bis " & _
                                .Fields("FZ_Ende").Value & " in " & .Fields("FZ_Ort").Value, 0, True, True)
        
        
        'Jetzt anhand der gewünschten Listenart die Listen ausgeben
        Select Case .Fields("TLA_Listenart").Value
               
               Case Is = "TS"
                    If Berichterstellung(1, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste", "Teilnehmerliste", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "TE"
                    If Berichterstellung(2, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Email", "Teilnehmerliste mit Emailadressen", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "TB"
                    If Berichterstellung(3, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Jugendring", "B. Teilnehmer", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "TK"
                    If Berichterstellung(4, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Wohnortkreis", "Teilnehmerliste mit Wohnortlandkreis", "Adr_Bundesland_Klartext, Adr_Bezirk_Klartext, Adr_Kreis_Klartext, Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "TA"
                    If Berichterstellung(5, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Anmeldedatum", "Teilnehmerliste mit Anmeldedatum", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "WL"
                    If Berichterstellung(6, 5, 2, .Fields("FZ_ID").Value, "Warteliste", "Warteliste", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
               
               Case Is = "FZO" 'Geändert am 07.09.2020
                    If Berichterstellung(7, 5, 2, .Fields("FZ_ID").Value, "Liste ausgewählter Zusatzoptionen", "Teilnehmerliste mit gewählten Zusatzoptionen", "Res_Titel, Pers_Nachname, Pers_Vorname", Null, Null, 100, 300) = False Then Exit Function
                      
               Case Is = "GL"
                    If Berichterstellung(8, 5, 2, .Fields("FZ_ID").Value, "Gruppenleiter", "Liste der Gruppenleiter", "", "") = False Then Exit Function
                    
               Case Is = "TG"
                    If Berichterstellung(9, 5, 2, .Fields("FZ_ID").Value, "TN-Liste Gruppenanmeldung", "Teilnehmerliste Gruppenanmeldung", "", 0) = False Then Exit Function
                      
               Case Is = "AA"
                    If Berichterstellung(11, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste alle Angaben", "Teilnehmerliste alle Angaben", "Pers_Nachname, Pers_Vorname", 100, 200) = False Then Exit Function
                      
               Case Is = "BC"
                    If Berichterstellung(12, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Barcode", "Teilnehmerliste Barcode", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "BZ"
                    If Berichterstellung(13, 5, 2, .Fields("FZ_ID").Value, "Teilnehmerliste Bezahldaten", "Teilnehmerliste mit Bezahldaten", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "MS"
                    If Berichterstellung(51, 5, 2, .Fields("FZ_ID").Value, "Mitarbeiterliste", "Mitarbeiterliste", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                     
               Case Is = "ME"
                    If Berichterstellung(52, 5, 2, .Fields("FZ_ID").Value, "Mitarbeiterliste Email", "Mitarbeiterliste mit E-Mailadressen", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function
                      
               Case Is = "MB"
                    If Berichterstellung(53, 5, 2, .Fields("FZ_ID").Value, "Mitarbeiterliste Jugendring", "A. Referenten, verantwortliche Mitarbeiter", "Pers_Nachname, Pers_Vorname", "") = False Then Exit Function

               Case Is = "MAA"
                    If Berichterstellung(61, 5, 2, .Fields("FZ_ID").Value, "Mitarbeiterliste alle Angaben", "Mitarbeiterliste alle Angaben", "Pers_Nachname, Pers_Vorname", 300, Null) = False Then Exit Function

               Case Is = "MFZ"
                    If Berichterstellung(58, 5, 2, .Fields("FZ_ID").Value, "Liste ausgewählter Zusatzoptionen", "Mitarbeiterliste mit gewählten Zusatzoptionen", "", 0, 0) = False Then Exit Function

               Case Is = "FU"
                    If Berichterstellung(71, 5, 2, .Fields("FZ_ID").Value, "Finanzübersicht", "Finanzübersicht", "", "") = False Then Exit Function
               
               Case Is = "STA"
                    If Berichterstellung(77, 5, 2, .Fields("FZ_ID").Value, "Freizeitstatistik", "Freizeitstatistik", "", "") = False Then Exit Function
               
               
               End Select
                      

        'Abwarten, bis alles erledigt wurde - dann erst geht es weiter
        DoEvents
         
        'Jetzt den Datensatz auf bearbeitet stellen
        If SPAktionsabfrage("Prod_Update_TLA_XML", 1, .Fields("TLA_ID").Value, , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value) = 0 Then
           Call Erfolgsmeldung(1, "Fehler bei der Aktualisierung der abgearbeiteten Teilnehmerlistenanforderungen!", 1, True, False, vbExclamation, "Fehlermeldung")
           End If
        
        .MoveNext
        Loop
     
     
     .Close
     End With




Funktion_neue_TLAs_abarbeiten = True


On Error GoTo 0
Exit Function




sprFehler:

Set rst = Nothing

Funktion_neue_TLAs_abarbeiten = False

Call Fehler("Datenimport", "Funktion_neue_TLAs_abarbeiten", 0, Err.Description)


End Function





Function Funktion_PersGmd_XML_Filter(varFeldID As Variant, varFeldIDinhalt As Variant, _
                                     varFeldbeschreibung As Variant, varFeldinhalt As Variant) As String

Dim strFilterTemp As String

On Error GoTo sprFehler


'Leere Werte ignorieren
If IsNull(varFeldinhalt) Or varFeldinhalt = "" Then Exit Function


'ID festlegen
strFilterTemp = varFeldID & "=" & varFeldIDinhalt & " AND "

'Jetzt den Datentyp bestimmen
Select Case TypeName(varFeldinhalt)

       Case Is = "Boolean"
            
            If varFeldinhalt = True Or varFeldinhalt = 1 Then
               strFilterTemp = strFilterTemp & "(" & varFeldbeschreibung & "=1 OR " & varFeldbeschreibung & "=-1)"
               Else
               strFilterTemp = strFilterTemp & varFeldbeschreibung & "=0"
               End If

       Case Is = "integer"
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "=" & varFeldinhalt
            
       Case Is = "long"
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "=" & varFeldinhalt
            
       Case Is = "double"
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "=" & varFeldinhalt
            
       Case Is = "string"
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "='" & varFeldinhalt & "'"
       
       Case Is = "date"
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "='" & Format(varFeldinhalt, "yyyymmdd") & "'"
       
       Case Else
            strFilterTemp = strFilterTemp & varFeldbeschreibung & "='" & varFeldinhalt & "'"
       
       
       End Select
       
       

Funktion_PersGmd_XML_Filter = strFilterTemp

Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "Funktion_PersGmd_XML_Filter")
Funktion_PersGmd_XML_Filter = ""


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_PersGmd_inaktuell
' Autor          : Stefan
' Datum          : 07.04.2015
' Beschreibung   : Importiert eine inaktuelle Mitarbeiterrückmeldung und setzt das Ergebnis um
'---------------------------------------------------------------------------------------
'
Function Funktion_PersGmd_inaktuell(intPersGmd_ID As Integer, intGM_ID As Integer, _
                                    strPersGmd_Link_bestätigt_am As String, strPersGmd_Link_bestätigt_IP As String, _
                                    strPersGmd_Link_inaktuell_am As String, strPersGmd_Link_inaktuell_IP As String) As Boolean




On Error GoTo sprFehler


If strPersGmd_Link_bestätigt_am = "0000-00-00" Then strPersGmd_Link_bestätigt_am = Format(Date, "yyyy-mm-dd")
If strPersGmd_Link_inaktuell_am = "0000-00-00" Then strPersGmd_Link_inaktuell_am = Format(Date, "yyyy-mm-dd")



'Eintragen, dass die Gemeindemitarbeit inaktuell ist - höherstellen des letzten Änderungsdatums
If intPersGmd_ID <> 0 Then
   
   'Code zuletzt geändert am: 28.10.2020
   If SPAktionsabfrage("Prod_Update_PersGmd", 1, intPersGmd_ID, , , , , , , , , , , strPersGmd_Link_bestätigt_am, strPersGmd_Link_bestätigt_IP, _
                       Format(strPersGmd_Link_inaktuell_am, "YYYYMMDD"), strPersGmd_Link_inaktuell_IP, , , 1, Format(Date, "YYYYMMDD"), TempVars("Benutzer_ID").Value, 1, "automatisch nach MA-Rückmeldung GM_ID " & intGM_ID) = 0 Then GoTo sprFehler
    
   End If




Funktion_PersGmd_inaktuell = True

Exit Function



sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Datenimport", "Funktion_PersGmd_inaktuell")
   End If

Funktion_PersGmd_inaktuell = False


End Function




'---------------------------------------------------------------------------------------
' Prozedur         : Funktion_Datenimport_Importmenü
' Autor            : Stefan Bauer
' Datum            : 20.10.2013
' Letzte Anpassung : 10.07.2019
' Beschreibung     : Startet den Importvorgang des Importmenüs
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Importmenü(intXMLid As Long) As Boolean

Dim strHinweistext As String
Dim bHinweistext As Boolean

Dim intPersFZ_ID As Long
Dim intRes_ID As Integer
Dim intGeschlechtTNmaxTemp As Integer
Dim intVerknüpfungsart As Integer

Dim rst As DAO.Recordset
Dim rst_Person As DAO.Recordset
Dim rst_Freizeit As DAO.Recordset
Dim rst_XML As DAO.Recordset
Dim rst_XML_Res As DAO.Recordset
Dim IM As Object


On Error GoTo sprFehler

Set IM = Forms("Import Menü")

intVerknüpfungsart = UFO_Verknüpfungsart_HFO("Import Menü")


'Nicht mehr benötigte Seiten ausblenden
Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, False, False, False, True, True, True, False, True, False, True)


'Jetzt die Person importieren
Select Case Funktion_Datenimport_Person
       Case Is = 0
            Exit Function
       Case Is = 2
            GoTo sprAusstieg
       End Select
   

'Jetzt die Adresse importieren
Select Case Funktion_Datenimport_Adresse(intXMLid, intVerknüpfungsart)
       Case Is = 0
            Exit Function
       Case Is = 2
            GoTo sprAusstieg
       End Select


'Jetzt die E-Mailadresse importieren
Select Case Funktion_Datenimport_Emailadresse(intXMLid, intVerknüpfungsart)
       Case Is = 0
            Exit Function
       Case Is = 2
            GoTo sprAusstieg
       End Select


'Jetzt die Rufnummer importieren
Select Case Funktion_Datenimport_Rufnummer(intXMLid, intVerknüpfungsart)
       Case Is = 0
            Exit Function
       Case Is = 2
            GoTo sprAusstieg
       End Select


'Jetzt die Handynummer importieren
Select Case Funktion_Datenimport_Handynummer(intXMLid, intVerknüpfungsart)
       Case Is = 0
            Exit Function
       Case Is = 2
            GoTo sprAusstieg
       End Select




'*********************************************************************************************
'*********************************************************************************************

Set rst_Person = SPRecordset("Prod_Aufruf_Person", 1, Forms("Import Menü").Pers_ID.Value, 1)
Set rst_Freizeit = SPRecordset("Prod_Aufruf_Freizeit", 1, Forms("Import Menü").FZ_ID.Value)
Set rst_XML = SPRecordset("Prod_Aufruf_XML", 1, intXMLid)


'Prüfen, ob die Person eine Freizeitsperre hat - falls ja, abbrechen
If rst_Person("Pers_Freizeitsperre").Value = True Then
   Meldung "Achtung!" & vbCrLf & vbCrLf & "Bei der Person ist eine Freizeitsperre eingetragen! " & _
          "Der Importvorgang wird daher abgebrochen. Nähere Infos zur Sperre können dem Hinweistext bei der Person " & _
          "entnommen werden.", vbExclamation

   'Das Importmenü  & Formular schließen
   DoCmd.Close acForm, "Import Menü", acSaveNo
   GoTo sprAusstieg
   End If


'Warnung ausgeben, wenn schon eine Verknüpfung zwischen Person und Freizeit besteht
intPersFZ_ID = SPAktionsabfrage("Prod_Suche_PersFZ", 1, rst_Person("Pers_ID").Value, rst_Freizeit("FZ_ID").Value)

If intPersFZ_ID > 0 Then
   
   Select Case Meldung("Offensichtlich besteht schon eine Verknüpfung zwischen der Person und der Freizeit!" & vbCrLf & vbCrLf & _
                      "Wollen Sie direkt zu der Anmeldung springen?", vbInformation + vbYesNo, "Anmeldung bereits vorhanden!")
          
          Case vbYes
               
               'Jetzt das Anmeldemenü aufrufen
               If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then
                  Call Erfolgsmeldung(2, "Fehler beim Aufruf der Freizeitanmeldung im Anmeldung-Menü!", 1, True, False)
                  GoTo sprFehler
                  Else
                  intPersonAufrufart = 1 'Ändern der Person beim Aufruf aus dem Anmeldemenü ermöglichen
                  DoCmd.Close acForm, "Import Menü", acSaveNo
                  GoTo sprImportende
                  End If
                
          Case vbNo
               DoCmd.Close acForm, "Import Menü", acSaveNo
               GoTo sprImportende
                      
          End Select
                      
   End If




'Bei Teilnehmern prüfen, ob zu alt oder zu jung für die Freizeit - falls kein Alter eingetragen wurde, dann erst rückfragen
If Forms("Import Menü").PersFZ_Status_Person.Value < 300 Then
   If IsDate(rst_Person("Pers_Geburtsdatum").Value) = False Then
      Select Case Meldung("Für die Person ist kein Geburtsdatum eingetragen. Daher kann keine Altersprüfung erfolgen. " & _
                         "Soll die Person trotzdem angemeldet werden?", vbQuestion + vbYesNo, "Fehlendes Geburtsdatum")
             Case vbNo
                  DoCmd.Close acForm, "Import Menü", acSaveNo
                  GoTo sprImportende

             End Select

      Else

      If Funktion_Alter_Freizeitteilnehmer_prüfen(rst_Freizeit("FZ_Alter_min").Value, _
                                                  rst_Freizeit("FZ_Alter_max").Value, _
                                                  rst_Person("Pers_Geburtsdatum").Value, _
                                                  rst_Freizeit("FZ_Beginn").Value) = False Then
         DoCmd.Close acForm, "Import Menü", acSaveNo
         GoTo sprImportende
         End If
      End If
   End If


'Da offensichtlich noch keine Verknüpfung besteht - diese jetzt erstellen - zuletzt geändert am: 14.10.2020
intPersFZ_ID = SPAktionsabfrage("Prod_Insert_PersFZ", 1, rst_Person("Pers_ID").Value, rst_Freizeit("FZ_ID").Value, Forms("Import Menü").PersFZ_Status_Person.Value, _
                                0, 0, 0, 0, 0, , 0, 0, , , , 0, , 0, 0, , _
                                Format(rst_XML("XML_Anmeldedatum").Value, "dd.mm.yyyy"), Format(Mid(rst_XML("XML_Anmeldezeit").Value, 1, 8), "HH:MM:SS"), rst_XML("XML_IP").Value, _
                                , , 0, , 0, , , 0, , , rst_XML("XML_Quellinfo").Value, 0, rst_XML("XML_Gruppe").Value, _
                                rst_XML("XML_Hinweis").Value, rst_XML("XML_Optionsfeld_1_Beschr").Value, rst_XML("XML_Optionsfeld_1").Value, _
                                rst_XML("XML_Optionsfeld_2_Beschr").Value, rst_XML("XML_Optionsfeld_2").Value, rst_XML("XML_Optionsfeld_3_Beschr").Value, rst_XML("XML_Optionsfeld_3").Value, _
                                rst_XML("XML_Aufmerksam").Value, 0, TempVars("Benutzer_ID").Value, 3)



If intPersFZ_ID = 0 Then GoTo sprFehler


'Prüfen, ob die Anmeldung korrekt eingetragen wurde
If intPersFZ_ID = 0 Then
   Meldung "Fehler beim Erstellen der Freizeitanmeldung!", vbExclamation
   DoCmd.Close acForm, "Import Menü", acSaveNo
   GoTo sprAusstieg
   End If



'Falls Zusatzoptionen ausgewählt wurden, dann hier abarbeiten
If rst_XML("XML_Anzahl_FZO").Value > 0 Then

   Set rst_XML_Res = SPRecordset("Prod_Aufruf_XML_Res", 1, rst_XML("XML_ID").Value, 2)
      
   'Falls aus irgendwelchen Gründen keine Auswahlmöglichkeiten übertragen wurden - hier aussteigen
   If rst_XML_Res.EOF Then GoTo sprFehlerBeiZusatzoptionen
      
   rst_XML_Res.MoveFirst
           
   'Jetzt für jede ausgewählte Zusatzoption einen entsprechenden Eintrag erzeugen
   Do Until rst_XML_Res.EOF
       
      'Zuerst muss geprüft werden, ob es die Auswahlmöglichkeit überhaupt nocht gibt
      If SPCount("Res_ID", "Ressourcen", "Res_ID=" & rst_XML_Res.Fields("Res_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Als Zusatzoption wurde die Auswahlmöglichkeit '" & rst_XML_Res.Fields("Res_Titel").Value & " ausgewählt. " & _
                                "Diese gibt es jetzt aber nicht mehr in der Datenbank (ggf. gelöscht?)", 3, True, False)
         
         GoTo sprWeiterFZO
         End If
       
       
      If SPCount("FZO_ID", "Freizeitoptionen", "FZO_ID=" & rst_XML_Res.Fields("FZO_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Die Zusatzoption '" & rst_XML_Res.Fields("FZO_Titel").Value & " wurde ausgewählt. " & _
                                "Diese gibt es jetzt aber nicht mehr in der Datenbank (ggf. gelöscht?)", 3, True, False)
         
         GoTo sprWeiterFZO
         End If
       
      
      'Die Funktion zum hinzufügen der Optionsauswahl aufrufen - geprüft am 12.05.2019
      If Funktion_PersFZ_Optionsauswahl_hinzufügen(3, 0, rst_XML_Res.Fields("Res_ID").Value, rst_XML_Res.Fields("FZ_ID").Value, intPersFZ_ID, _
                                                   rst_XML_Res.Fields("FZO_ID").Value, IM.Pers_Geschlecht.Value, _
                                                   0, False, rst_XML_Res.Fields("Res_Buchung_Betrag").Value, Forms("Import Menü").PersFZ_Status_Person.Value) = False Then
         Call Erfolgsmeldung(2, "Fehler bei der Prüfung und beim Hinzufügen der Optionsauswahl mit der ID " & rst_XML_Res.Fields("Res_ID").Value, 3, True, False)
         GoTo sprWeiterFZO
         End If
       
       
sprWeiterFZO:
      
      rst_XML_Res.MoveNext
      Loop
           
   rst_XML_Res.Close
   Set rst_XML_Res = Nothing

   End If




sprFehlerBeiZusatzoptionen:



'Das Importmenü  & Formular schließen
DoCmd.Close acForm, "Import Menü", acSaveNo



'Prüfen, ob der XML-importierte Datensatz schon als importiert markiert ist - zuletzt geändert am: 14.10.2020
If rst_XML("XML_importiert").Value = False Then
   If SPAktionsabfrage("Prod_Update_XML", 0, rst_XML("ID").Value, rst_Person("Pers_ID").Value, , , , , , , , , , , , _
                       , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value) = 0 Then
      
      Call Erfolgsmeldung(1, "Fehler beim Datenimport! Der importierte Datensatz konnte nicht als ausgetragen werden!", 3, True, False, vbExclamation, "Fehlermeldung")
      
      Else
      
      'Hauptmenü aktualisieren
      Forms("Hauptmenü").Unterformular_Import.Form.Filter = Forms("Hauptmenü").Unterformular_Import.Form.Filter
      
      End If
   
   End If



'Bei Geschwisterrabatt Hinweistext anzeigen
If rst_XML("XML_Geschwisterrabatt").Value = True Then
   strHinweistext = strHinweistext & "Der Teilnehmer hat im Anmeldeformular angekreuzt, dass er Anspruch auf Geschwisterrabatt hat. " & _
                    "Die Angaben müssen auf Plausibilität geprüft werden - falls sie stimmig sind, kann der Geschwisterrabatt vergeben werden." & vbCrLf & vbCrLf & vbCrLf
   bHinweistext = True
   End If

'Bei Option 1 Hinweistext anzeigen
If rst_XML("XML_Optionsfeld_1").Value <> "" Then
   strHinweistext = strHinweistext & "Der Teilnehmer hat im Anmeldeformular folgende Angaben bei der Option '" & rst_XML("XML_Optionsfeld_1_Beschr").Value & "' gemacht: " & rst_XML("XML_Optionsfeld_1").Value & ". " & vbCrLf & vbCrLf & vbCrLf
   bHinweistext = True
   End If

'Bei Option 2 Hinweistext anzeigen
If rst_XML("XML_Optionsfeld_2").Value <> "" Then
   strHinweistext = strHinweistext & "Der Teilnehmer hat im Anmeldeformular folgende Angaben bei der Option '" & rst_XML("XML_Optionsfeld_2_Beschr").Value & "' gemacht: " & rst_XML("XML_Optionsfeld_2").Value & ". " & vbCrLf & vbCrLf & vbCrLf
   bHinweistext = True
   End If

'Bei Option 3 Hinweistext anzeigen
If rst_XML("XML_Optionsfeld_3").Value <> "" Then
   strHinweistext = strHinweistext & "Der Teilnehmer hat im Anmeldeformular folgende Angaben bei der Option '" & rst_XML("XML_Optionsfeld_3_Beschr").Value & "' gemacht: " & rst_XML("XML_Optionsfeld_3").Value & ". " & vbCrLf & vbCrLf & vbCrLf
   bHinweistext = True
   End If


'Jetzt den zusammengestellten Hinweistext anzeigen
If bHinweistext = True Then
   DoCmd.OpenForm "Infofenster Importmenü", acNormal, , , acFormEdit, acHidden
   Forms("Infofenster Importmenü").Hinweistext.Caption = strHinweistext
   Forms("Infofenster Importmenü").visible = True
   End If



'Jetzt das Anmeldemenü aufrufen
If Aufruf_Anmeldemenü(intPersFZ_ID, 1, False) = False Then
   Call Erfolgsmeldung(2, "Fehler beim Aufruf der Freizeitanmeldung im Anmeldung-Menü!", 2, True, False)
   GoTo sprFehler
   Else
   Call Erfolgsmeldung(2, "Das Anmeldemenü wurde aufgerufen und wird jetzt im Hintergrund eingestellt", 1, False, False)
   End If



'Frühbucherrabatt eintragen, falls möglich
If Funktion_Frühbucherrabatt = False Then
   Call Erfolgsmeldung(1, "Fehler beim Überprüfen, ob ein Frühbucherrabatt vergeben werden kann!", 2, True, False)
   End If



'Wenn es sich um eine Gruppenanmeldung handelt - Reiter Gruppe und passende Buttons einblenden
If rst_XML("XML_Gruppe_ID").Value > 0 Then
   Forms("Anmeldung Menü").Reiter_Gruppe.visible = True
   Forms("Anmeldung Menü").Anmeldebestätigung_EE_Mail_GL_PDF.visible = True
   Forms("Anmeldung Menü").Elternbestätigung_A_Mail_GL_PDF.visible = True

   'Handelt es sich um einen Gruppenleiter, dann prüfen, ob die Gruppe bereits angelegt ist
   If rst_XML("XML_Gruppenleiter").Value = True Then

      'Die Gruppe ist noch nicht angelegt - Fehlermeldung anzeigen
      If SPCount("Res_ID", "Ressourcen", "XML_ID=" & rst_XML("XML_Gruppe_ID").Value) = 0 Then
         Meldung "Fehler! Die Gruppe des Gruppenleiters ist offensichtlich noch nicht " & _
                "fehlerfrei in die Datenbank importiert worden!", vbExclamation
         GoTo sprFehler

         Else

         'Die Gruppe ist bereits angelegt - jetzt die ID holen
         intRes_ID = SPLookup("Res_ID", "Ressourcen", "Res_Kategorie=100 AND XML_ID=" & rst_XML("XML_Gruppe_ID").Value)

         'Den Gruppenleiter eintragen und den Button für Gruppenleiter ausblenden
         'Code zuletzt überprüft am: 10.03.2020
         If SPAktionsabfrage("Prod_Update_Ressource", 1, intRes_ID, Null, Null, rst_Person("Pers_ID").Value, Null, Null, Null, Null, _
                             Null, Null, Null, Null, Null, Null, Null, Null, Null, Null, Null, Null, Null, TempVars("Benutzer_ID").Value, 1) = 0 Then
            Call Erfolgsmeldung(1, "Fehler bei der Zuteilung der Person als Gruppenleiter!", 1, True, False)
            Else
            Forms("Anmeldung Menü").Unterformular_ausgewählte_Gruppe.Form.Button_zum_GL_machen.visible = False
            End If

         End If


      Else

      'Prüfen, ob die Gruppe bereits angelegt ist
      If SPCount("Res_ID", "Ressourcen", "Res_Kategorie=100 AND Res_Zugangscode='" & rst_XML("XML_Gruppenleiter_Code").Value & "'") = 0 Then
         Call Erfolgsmeldung(5, "Die Gruppe des Teilnehmers existiert (noch) nicht! Bitte ordnen Sie die Person manuell einer Gruppe zu.", 3, True, False, vbExclamation, "Fehlermeldung")
         GoTo sprFehlerBeiGruppe
         End If

      'Die Gruppe ist bereits angelegt - jetzt die ID holen
      intRes_ID = SPLookup("Res_ID", "Ressourcen", "Res_Kategorie=100 AND Res_Zugangscode='" & rst_XML("XML_Gruppenleiter_Code").Value & "'")

      End If



   'Die ID der Gruppe ist bestimmt - jetzt die Anmeldung damit verknüpfen
   If intRes_ID > 0 Then

      'Zuerst prüfen, ob schon eine Verknüpfung zwischen Anmeldung und Gruppe besteht - falls nicht, erstellen
      If SPCount("PersFZRes_ID", "PersFZRes", "Res_ID=" & intRes_ID & " AND PersFZ_ID=" & intPersFZ_ID) = 0 Then

         'Freizeitanmeldung mit der Gruppe verbinden
         If SPAktionsabfrage("Prod_Insert_PersFZRes", 1, intRes_ID, intPersFZ_ID, Null, 0, Null, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Fehler! Die Anmeldung konnte keiner Gruppe zugeordnet werden!", 1, True, False, vbExclamation, "Fehlermeldung")
            End If

         '(((Logfile-Eintrag bzgl. der neuen Gruppenanmeldung erstellen)))
         If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Gruppenanmeldung mit Datenimport automatisch erzeugt", 0, _
                             "Die Anmeldung erfolgte im Rahmen einer Gruppenanmeldung mit der Gruppe " & rst_XML("XML_Gruppe").Value & _
                                              " (ID: " & intRes_ID & ")", TempVars("Benutzer_ID").Value, 1) = False Then
            Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
            End If
         
         End If
      End If
   
   
   'Jetzt noch das Anmeldemenü hinsichtlich der Gruppen erneuern
   Forms("Anmeldung Menü").Unterformular_ausgewählte_Gruppe.Form.Filter = Forms("Anmeldung Menü").Unterformular_ausgewählte_Gruppe.Form.Filter
   Forms("Anmeldung Menü").Unterformular_verfügbare_Gruppen.Form.Filter = Forms("Anmeldung Menü").Unterformular_verfügbare_Gruppen.Form.Filter
   
   End If


sprFehlerBeiGruppe:


'Anhand des Geschlechts, die maximale Teilnehmerzahl für dieses Geschlecht herausfinden
If rst_Person("Pers_Geschlecht").Value = 10 Then
   If Not IsNull(rst_Freizeit("FZ_TN_max_männlich").Value) Then intGeschlechtTNmaxTemp = rst_Freizeit("FZ_TN_max_männlich").Value
   Else
   If Not IsNull(rst_Freizeit("FZ_TN_max_weiblich").Value) Then intGeschlechtTNmaxTemp = rst_Freizeit("FZ_TN_max_weiblich").Value
   End If



'Prüfen, ob die Freizeit schon voll ist
If rst_XML.Fields("XML_Status_Person").Value < 300 Then
   If Funktion_Freizeitbelegung_prüfen(intPersFZ_ID, 2) = 0 Then Call Erfolgsmeldung(2, "Fehler bei der Prüfung der Warteliste!", 2, True, False)
   End If


'Bei einer Mitarbeiteranmeldung prüfen, ob für die Freizeit ein Führungszeugnis benötigt wird und dieses schon vorhanden ist
If CBool(rst_XML("FÜZ_erforderlich").Value) = True Then
     
   'Gesonderte Prüfung, da es sein kann, dass die per Alternativtreffer gefundene Person übernommen wurde
   If SPAktionsabfrage("Prod_Dlookup_Führungszeugnis", 1, rst_Person("Pers_ID").Value) > 0 Then
     
      'Prüfen, ob das Schreibrecht für Führungszeugnisse vorhanden ist
      If TempVars("Benutzer_Führungszeugnis_email").Value = True Then
      
         'Vor dem Versand der Anforderung nachfragen
         Select Case Meldung("Der angemeldete Mitarbeiter muss noch ein Führungszeugnis vorlegen." & vbCrLf & vbCrLf & _
                             "Soll nun eine E-Mail mit der Anforderung zur Übersendung des Führungszeugnisses erstellt werden", vbQuestion + vbYesNo, _
                             "Fehlendes Führungszeugnis für Mitarbeiteranmeldung")
                Case vbYes
                     'Funktion zur Erzeugung der Anforderung des Führungszeugnis aufrufen
                     If Funktion_Führungszeugnis_anfordern(rst_Person("Pers_ID").Value, rst_Person("Pers_Vorname").Value, _
                                                           rst_Person("Pers_Nachname").Value, 2) = False Then
                        Debug.Print "Fehler bei der Erzeugung der Anforderung des Führungszeugnisses"
                        End If
                   
                End Select

      
         'Kein Schreibrecht - dann nur Hinweis anzeigen
         Else
      
         Meldung "Der angemeldete Mitarbeiter muss noch ein Führungszeugnis vorlegen." & vbCrLf & vbCrLf & _
                "Bitte verständigen Sie den Beauftragten für die Anforderung dieser Führungszeugnisse!", vbInformation, _
                "Fehlendes Führungszeugnis für Mitarbeiteranmeldung"
         End If
      End If
   End If


'Jetzt das Freizeit-Verknüpfen Menü einrichten
Call Anmeldungmenü_Voreinstellungen(1, intPersFZ_ID)


'Ändern der Person beim Aufruf aus dem Anmeldemenü ermöglichen
intPersonAufrufart = 1

'Das Anmeldemenü anzeigen
Forms("Anmeldung Menü").visible = True

'Jetzt gleich den Reiter mit den Bestätigungen aktivieren
Forms("Anmeldung Menü").Controls("Anmeldung_Menü_Register").Pages("Reiter_Bestätigungen").SetFocus




'*******************************************************************************************
'*******************************************************************************************

sprAusstieg:

On Error Resume Next
rst_Person.Close
rst_Freizeit.Close
rst_XML.Close

Set rst = Nothing
Set rst_Person = Nothing
Set rst_Freizeit = Nothing
Set rst_XML = Nothing
Set rst_XML_Res = Nothing

Funktion_Datenimport_Importmenü = True



Exit Function



sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Datenimport", "Funktion_Datenimport_Importmenü")
   End If

Set rst = Nothing
Set rst_Person = Nothing
Set rst_Freizeit = Nothing
Set rst_XML = Nothing
Set rst_XML_Res = Nothing

Funktion_Datenimport_Importmenü = False


Exit Function


sprImportende:

'Prüfen, ob der XML-importierte Datensatz schon als importiert markiert ist - zuletzt geändert am: 14.10.2020
If rst_XML("XML_importiert").Value = False Then
   
   If SPAktionsabfrage("Prod_Update_XML", 0, rst_XML("ID").Value, rst_Person("Pers_ID").Value, , , , , , , , , , , , _
                       , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , 1, TempVars("Benutzer_ID").Value) = 0 Then
   
      Call Erfolgsmeldung(1, "Fehler beim Datenimport! Der importierte Datensatz konnte nicht als ausgetragen werden!", 3, True, False, vbExclamation, "Fehlermeldung")
      
      Else
      
      'Hauptmenü aktualisieren
      Forms("Hauptmenü").Unterformular_Import.Form.Filter = Forms("Hauptmenü").Unterformular_Import.Form.Filter
      
      End If
   
   End If


GoTo sprAusstieg


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_Person
' Autor          : Stefan
' Datum          : 21.03.2018
' Beschreibung   : Prüft, ob die Person schon vorhanden ist und importiert sie ggf. in die Datenbank
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Person() As Integer

On Error GoTo sprFehler

Dim IM As Form

Set IM = Forms("Import Menü")



'Bei bereits eingetragener Personen-ID noch einmal deren Vorhandensein prüfen
If IM.Pers_ID.Value > 0 Then
   If SPCount("Pers_ID", "Personen", "Pers_ID=" & IM.Pers_ID.Value) = 0 Then
      IM.Pers_ID.Value = 0
      Call Erfolgsmeldung(2, "Fehler! Es ist eine Personen-ID eingetragen - diese gibt es aber gar nicht mehr. Ggf. wurde die Person gelöscht?", 2, True, False)
      End If
   End If



'Zuerst nicht vorhandene Personen erstellen
If IM.Pers_ID.Value = 0 Then
      
   'Die Seite für die Personensuche einblenden
   Call Datenimport_Importmenü_einstellen(True, True, False, True, False, False, False, False, False, False, True, True, True, False, True, False, True)
      
   If Person_Suchen(Forms("Import Menü").Datenimport_Unterformular_Person, _
                          "Import Menü", "Person Suchtreffer", 2, Null, IM.Pers_Vorname.Value, _
                          IM.Pers_Nachname.Value, Format(IM.Pers_Geburtsdatum.Value, "YYYYMMDD"), IM.Pers_Geschlecht.Value) = False Then
      Funktion_Datenimport_Person = 0
      Else
      Funktion_Datenimport_Person = 2
      End If
   
   Else
   Funktion_Datenimport_Person = 1
   End If



Set IM = Nothing


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set IM = Nothing
      
Call Fehler("Datenimport", "Funktion_Datenimport_Person", 0, Err.Description)


End Function


Private Sub Funktion_Datenimport_keine_Person()

Call Erfolgsmeldung(2, "Fehler! Die Person ist nicht korrekt erfasst!", 2, True, False)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_Adresse
' Autor          : Stefan
' Datum          : 21.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Adresse(intXMLid As Long, intVerknüpfungsart As Integer) As Integer


On Error GoTo sprFehler

Dim IM As Form

Set IM = Forms("Import Menü")


'Fehler abfangen - die Person wurde nicht bestimmt
If IM.Pers_ID.Value = 0 Then
   Call Funktion_Datenimport_keine_Person
   Funktion_Datenimport_Adresse = -2
   GoTo sprAusstieg
   End If
   

'Falls es keine Adresse gibt, dann aussteigen
If Leer(IM.Adr_Ort.Value) = True Then
   Funktion_Datenimport_Adresse = -1
   GoTo sprAusstieg
   End If


'Bei bereits eingetragener Adress-ID noch einmal deren Vorhandensein prüfen
If IM.Adr_ID.Value > 0 Then
   If SPCount("Adr_ID", "Adressen", "Adr_ID=" & IM.Adr_ID.Value) = 0 Then
      IM.Adr_ID.Value = 0
      Call Erfolgsmeldung(2, "Fehler! Es ist eine Adress-ID eingetragen - diese gibt es aber gar nicht mehr. Ggf. wurde die Adresse gelöscht?", 2, True, False)
      End If
   End If


'Wenn noch keine Adresse vorhanden ist, dann diese jetzt erzeugen
If IM.Adr_ID.Value = 0 Then
   
   Select Case Funktion_Adresse_suchen("Import Menü", "Datenimport_Unterformular_Adresse", _
                                       "Adresse Einfachtreffer", "Adresse Suchtreffer", _
                                       1, True, intVerknüpfungsart, 2, Null, IM.Adr_Straße.Value, _
                                       IM.Adr_Nr_von.Value, IM.Adr_Nr_bis.Value, IM.Adr_Buchstabe.Value, _
                                       IM.Adr_PLZ.Value, IM.Adr_Ort.Value, Null, Null, _
                                       Null, IM.Pers_ID.Value)
      
          Case Is = 0
               Funktion_Datenimport_Adresse = 0
               GoTo sprAusstieg
               
          Case Is = 2
               Funktion_Datenimport_Adresse = 2
               GoTo sprAusstieg
               
          Case Is = 3
               Funktion_Datenimport_Adresse = 3
               
          End Select
               
   End If
      
      
'Prüfen, ob die Adresse bestimmt ist, aber noch keine Verbindung besteht
If IM.Adr_ID.Value > 0 And IM.PersAdr_ID.Value = 0 Then

   IM.PersAdr_ID.Value = SPAktionsabfrage("Prod_Insert_PersAdr", 1, IM.Pers_ID.Value, , , , , , , IM.Adr_ID.Value, , , 0, , TempVars("Benutzer_ID").Value, 1)
   
   'Adresse auf grün schalten
   If IM.PersAdr_ID.Value > 0 Then Call Datenimport_Farbe_Adresse_einstellen(6750105, 6750105)
   
   Funktion_Datenimport_Adresse = 3
   
   GoTo sprAusstieg
   
   End If
      

'Falls die Adresse bereits besteht, muss noch der Timestamp der Verbindung hochgesetzt werden
If IM.Adr_ID.Value > 0 And IM.PersAdr_ID.Value > 0 Then
   If SPAktionsabfrage("Prod_Update_PersAdr", 1, IM.PersAdr_ID.Value, , , , , , , "Automatisch aktualisiert beim Datenimport der Anmeldung XML_ID " & intXMLid, 0, , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
   Funktion_Datenimport_Adresse = 1
   End If



sprAusstieg:

Set IM = Nothing

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Funktion_Datenimport_Adresse", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_Emailadresse
' Autor          : Stefan
' Datum          : 21.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Emailadresse(intXMLid As Long, intVerknüpfungsart As Integer) As Integer

On Error GoTo sprFehler


Dim IM As Form

Set IM = Forms("Import Menü")


'Fehler abfangen - die Person wurde nicht bestimmt
If IM.Pers_ID.Value = 0 Then
   Call Funktion_Datenimport_keine_Person
   Funktion_Datenimport_Emailadresse = -2
   GoTo sprAusstieg
   End If
   

'Falls es keine E-Mailadresse gibt, dann aussteigen
If Leer(IM.Email_Adresse.Value) = True Then
   Funktion_Datenimport_Emailadresse = -1
   GoTo sprAusstieg
   End If


'Bei bereits eingetragener E-Mail-ID noch einmal deren Vorhandensein prüfen
If IM.Email_ID.Value > 0 Then
   If SPCount("Email_ID", "Emailadressen", "Email_ID=" & IM.Email_ID.Value) = 0 Then
      IM.Email_ID.Value = 0
      Call Erfolgsmeldung(2, "Fehler! Es ist eine E-Mail-ID eingetragen - diese gibt es aber gar nicht mehr. Ggf. wurde die E-Mailadresse gelöscht?", 2, True, False)
      End If
   End If



'Wenn noch keine E-Maildresse vorhanden ist, dann diese jetzt erzeugen
If IM.Email_ID.Value = 0 Then
       
   Select Case Funktion_Emailadresse_suchen("Import Menü", "Datenimport_Unterformular_Email", _
                                            "Email Einfachtreffer", "Email Suchtreffer", _
                                            1, True, intVerknüpfungsart, 2, Null, _
                                            IM.Email_Adresse.Value, Null, Null, Null, IM.Pers_ID.Value)


          Case Is = 0
               Funktion_Datenimport_Emailadresse = 0
               GoTo sprAusstieg
               
          Case Is = 2
               Funktion_Datenimport_Emailadresse = 2
               GoTo sprAusstieg
               
          Case Is = 3
               Funktion_Datenimport_Emailadresse = 3
               
          End Select
               
   End If


   
'Prüfen, ob die Person und E-Mailadresse bestimmt ist, aber noch keine Verbindung besteht
If IM.Email_ID.Value > 0 And IM.PersEmail_ID.Value = 0 Then

   IM.PersEmail_ID.Value = SPAktionsabfrage("Prod_Insert_PersEmail", 1, IM.Pers_ID.Value, , , , , , , IM.Email_ID.Value, , , 0, , TempVars("Benutzer_ID").Value, 1)
                          
   'E-Mailadresse auf grün schalten
   If IM.PersEmail_ID.Value > 0 Then Call Datenimport_Farbe_Emailadresse_einstellen(6750105, 6750105)
   
   Funktion_Datenimport_Emailadresse = 3
   
   GoTo sprAusstieg
   
   End If


'Falls die E-Mailadresse bereits besteht, muss noch der Timestamp der Verbindung hochgesetzt werden
If IM.Email_ID.Value > 0 And IM.PersEmail_ID.Value > 0 Then
   If SPAktionsabfrage("Prod_Update_PersEmail", 1, IM.PersEmail_ID.Value, , , , , , , "Automatisch aktualisiert beim Datenimport der Anmeldung XML_ID " & intXMLid, 0, , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
   Funktion_Datenimport_Emailadresse = 1
   End If
   



sprAusstieg:

Set IM = Nothing



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Funktion_Datenimport_Emailadresse", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_Rufnummer
' Autor          : Stefan
' Datum          : 23.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Rufnummer(intXMLid As Long, intVerknüpfungsart As Integer) As Integer

On Error GoTo sprFehler


Dim IM As Form

Set IM = Forms("Import Menü")



'Fehler abfangen - die Person wurde nicht bestimmt
If IM.Pers_ID.Value = 0 Then
   Call Funktion_Datenimport_keine_Person
   Funktion_Datenimport_Rufnummer = -2
   GoTo sprAusstieg
   End If
   

'Falls es keine Handynummer gibt, dann aussteigen
If Leer(IM.Tel_Rufnummer.Value) = True Then
   Funktion_Datenimport_Rufnummer = -1
   GoTo sprAusstieg
   End If


'Bei bereits eingetragener Tel-ID noch einmal deren Vorhandensein prüfen
If IM.Tel_ID.Value > 0 Then
   If SPCount("Tel_ID", "Rufnummern", "Tel_ID=" & IM.Tel_ID.Value) = 0 Then
      IM.Tel_ID.Value = 0
      Call Erfolgsmeldung(2, "Fehler! Es ist eine Telefon-ID eingetragen - diese gibt es aber gar nicht mehr. Ggf. wurde die Telefonnummer gelöscht?", 2, True, False)
      End If
   End If


'Wenn noch keine Adresse vorhanden ist, dann diese jetzt erzeugen
If IM.Tel_ID.Value = 0 Then
   
   Select Case Funktion_Rufnummer_suchen("Import Menü", "Datenimport_Unterformular_Telefon", _
                                   "Rufnummer Einfachtreffer", "Rufnummer Suchtreffer", _
                                   1, True, intVerknüpfungsart, 2, _
                                   Null, Null, IM.Tel_Vorwahl.Value, IM.Tel_Rufnummer.Value, Null, _
                                   Null, Null, Null, Null, Null, IM.Pers_ID.Value)
      
          
          Case Is = 0
               Funktion_Datenimport_Rufnummer = 0
               GoTo sprAusstieg
               
          Case Is = 2
               Funktion_Datenimport_Rufnummer = 2
               GoTo sprAusstieg
               
          Case Is = 3
               Funktion_Datenimport_Rufnummer = 3
               
          End Select
               
   End If




'Prüfen, ob die Person und Rufnummer bestimmt ist, aber noch keine Verbindung besteht
If IM.Tel_ID.Value > 0 And IM.PersTel_ID.Value = 0 Then
   
   'Verbindung zur Rufnummer erstellen - zuletzt geändert am: 14.03.2018
   IM.PersTel_ID.Value = SPAktionsabfrage("Prod_Insert_PersTel", 1, IM.Pers_ID.Value, , , , , , , IM.Tel_ID.Value, , , 0, Null, TempVars("Benutzer_ID").Value, 1)
   
   'Rufnummer auf grün schalten
   If IM.PersTel_ID.Value > 0 Then Call Datenimport_Farbe_Rufnummer_einstellen(6750105, 6750105)
   
   Funktion_Datenimport_Rufnummer = 3
   
   GoTo sprAusstieg
   
   End If



'Falls die Rufnummer bereits besteht, muss noch der Timestamp der Verbindung hochgesetzt werden
If IM.Tel_ID.Value > 0 And IM.PersTel_ID.Value > 0 Then
   If SPAktionsabfrage("Prod_Update_PersTel", 1, IM.PersTel_ID.Value, , , , , , , "Automatisch aktualisiert beim Datenimport der Anmeldung XML_ID " & intXMLid, 0, , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
   Funktion_Datenimport_Rufnummer = 1
   End If





sprAusstieg:

Set IM = Nothing

On Error GoTo 0
Exit Function

sprFehler:

Funktion_Datenimport_Rufnummer = 0


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Funktion_Datenimport_Rufnummer", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_Handynummer
' Autor          : Stefan
' Datum          : 23.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_Handynummer(intXMLid As Long, intVerknüpfungsart As Integer) As Integer

On Error GoTo sprFehler


Dim IM As Form

Set IM = Forms("Import Menü")


'Fehler abfangen - die Person wurde nicht bestimmt
If IM.Pers_ID.Value = 0 Then
   Call Funktion_Datenimport_keine_Person
   Funktion_Datenimport_Handynummer = -2
   GoTo sprAusstieg
   End If
   

'Falls es keine Handynummer gibt, dann aussteigen
If Leer(IM.Handy_Rufnummer.Value) = True Then
   Funktion_Datenimport_Handynummer = -1
   GoTo sprAusstieg
   End If


'Bei bereits eingetragener Handy-ID noch einmal deren Vorhandensein prüfen
If IM.Handy_ID.Value > 0 Then
   If SPCount("Tel_ID", "Rufnummern", "Tel_ID=" & IM.Handy_ID.Value) = 0 Then
      IM.Handy_ID.Value = 0
      Call Erfolgsmeldung(2, "Fehler! Es ist eine Handy-ID eingetragen - diese gibt es aber gar nicht mehr. Ggf. wurde die Handynummer gelöscht?", 2, True, False)
      End If
   End If



'Wenn noch keine Handynummer vorhanden ist, dann diese jetzt erzeugen
If IM.Handy_ID.Value = 0 Then
   
   Select Case Funktion_Rufnummer_suchen("Import Menü", "Datenimport_Unterformular_Handy", _
                                         "Rufnummer Einfachtreffer", "Rufnummer Suchtreffer", _
                                         1, True, intVerknüpfungsart, 2, _
                                         Null, Null, IM.Handy_Vorwahl.Value, IM.Handy_Rufnummer.Value, Null, _
                                         Null, Null, -1, Null, Null, IM.Pers_ID.Value)
      
          
          Case Is = 0
               Funktion_Datenimport_Handynummer = 0
               GoTo sprAusstieg
               
          Case Is = 2
               Funktion_Datenimport_Handynummer = 2
               GoTo sprAusstieg
               
          Case Is = 3
               Funktion_Datenimport_Handynummer = 3
               
          End Select
               
   End If




'Prüfen, ob die Person und Handynummer bestimmt ist, aber noch keine Verbindung besteht
If IM.Handy_ID.Value > 0 And IM.PersHandy_ID.Value = 0 Then
   
   'Verbindung zur Handynummer erstellen - zuletzt geändert am: 14.03.2018
   IM.PersHandy_ID.Value = SPAktionsabfrage("Prod_Insert_PersTel", 1, IM.Pers_ID.Value, , , , , , , IM.Handy_ID.Value, , , 0, Null, TempVars("Benutzer_ID").Value, 1)
   
   'Handynummer auf grün schalten
   If IM.PersHandy_ID.Value > 0 Then Call Datenimport_Farbe_Handynummer_einstellen(6750105, 6750105)
   
   Funktion_Datenimport_Handynummer = 3
   
   GoTo sprAusstieg
   
   End If



'Falls die Handynummer bereits besteht, muss noch der Timestamp der Verbindung hochgesetzt werden
If IM.Handy_ID.Value > 0 And IM.PersHandy_ID.Value > 0 Then
   If SPAktionsabfrage("Prod_Update_PersTel", 1, IM.PersHandy_ID.Value, , , , , , , "Automatisch aktualisiert beim Datenimport der Anmeldung XML_ID " & intXMLid, 0, , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
   Funktion_Datenimport_Handynummer = 1
   End If



sprAusstieg:

Set IM = Nothing

On Error GoTo 0
Exit Function

sprFehler:

Funktion_Datenimport_Handynummer = 0


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Funktion_Datenimport_Handynummer", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Importmenü_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt im Importmenü die sichtbaren Reiter ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Importmenü_einstellen(bSeite_DÜ As Boolean, bSeite_DÜ2 As Boolean, bSeite_DÜ3 As Boolean, _
                                      Seite_Person As Boolean, bSeite_Adresse As Boolean, bSeite_Email As Boolean, _
                                      bSeite_Telefon As Boolean, bSeite_Handy As Boolean, bSeite_Fax As Boolean, _
                                      bSeite_Freizeit As Boolean, bAbbrechen As Boolean, bWeiter As Boolean, bZurück As Boolean, _
                                      bAbbrechenSetFocus As Boolean, bWeiterSetFocus As Boolean, bZurückSetFocus As Boolean, _
                                      bStartseiteSetFocus As Boolean)
On Error GoTo sprFehler




With Forms("Import Menü")
     If bAbbrechenSetFocus = True Then .Datenimport_abbrechen.SetFocus
     If bWeiterSetFocus = True Then .Button_Weiter.SetFocus
     If bZurückSetFocus = True Then .Datenimport_zurück.SetFocus
     .Datenimport_Seite_DÜ.visible = bSeite_DÜ
     .Datenimport_Seite_DÜ2.visible = bSeite_DÜ2
     .Datenimport_Seite_DÜ3.visible = bSeite_DÜ3
     .Datenimport_Seite_Person.visible = Seite_Person
     .Datenimport_Seite_Adresse.visible = bSeite_Adresse
     .Datenimport_Seite_Email.visible = bSeite_Email
     .Datenimport_Seite_Telefon.visible = bSeite_Telefon
     .Datenimport_Seite_Handy.visible = bSeite_Handy
     .Datenimport_Seite_Fax.visible = bSeite_Fax
     .Datenimport_Seite_Freizeit.visible = bSeite_Freizeit
     .Datenimport_abbrechen.visible = bAbbrechen
     .Button_Weiter.visible = bWeiter
     .Datenimport_zurück.visible = bZurück
     If bStartseiteSetFocus = True Then .Datenimport_Seite_DÜ.SetFocus
     End With

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "Datenimport_Importmenü_einstellen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Person_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Person im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Person_einstellen(intPers_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next


Forms("Import Menü").Pers_ID.BackColor = intPers_ID_Farbe
Forms("Import Menü").Pers_Vorname.BackColor = intPers_ID_Farbe
Forms("Import Menü").Pers_Nachname.BackColor = intPers_ID_Farbe
Forms("Import Menü").Pers_Geburtsdatum.BackColor = intPers_ID_Farbe

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Adresse_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Adresse im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Adresse_einstellen(intAdr_ID_Farbe As Long, intPersAdr_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next

Forms("Import Menü").Adr_ID.BackColor = intAdr_ID_Farbe
Forms("Import Menü").PersAdr_ID.BackColor = intPersAdr_ID_Farbe
Forms("Import Menü").Adr_Straße.BackColor = intAdr_ID_Farbe
Forms("Import Menü").Adr_Nr_von.BackColor = intAdr_ID_Farbe
Forms("Import Menü").Adr_PLZ.BackColor = intAdr_ID_Farbe
Forms("Import Menü").Adr_Ort.BackColor = intAdr_ID_Farbe


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Emailadresse_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Emailadresse im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Emailadresse_einstellen(intEmail_ID_Farbe As Long, intPersEmail_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next


'ID und Farbe der E-Mailadresse eintragen
Forms("Import Menü").Email_ID.BackColor = intEmail_ID_Farbe
Forms("Import Menü").PersEmail_ID.BackColor = intPersEmail_ID_Farbe
Forms("Import Menü").Email_Adresse.BackColor = intEmail_ID_Farbe


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Rufnummer_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Rufnummer im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Rufnummer_einstellen(intTel_ID_Farbe As Long, intPersTel_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next


'ID und Farbe der Rufnummer eintragen
Forms("Import Menü").Tel_ID.BackColor = intTel_ID_Farbe
Forms("Import Menü").PersTel_ID.BackColor = intPersTel_ID_Farbe
Forms("Import Menü").Tel_Landesvorwahl.BackColor = intTel_ID_Farbe
Forms("Import Menü").Tel_Vorwahl.BackColor = intTel_ID_Farbe
Forms("Import Menü").Tel_Rufnummer.BackColor = intTel_ID_Farbe

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Handynummer_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Handynummer im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Handynummer_einstellen(intHandy_ID_Farbe As Long, intPersHandy_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next

'ID und Farbe der Handynummer eintragen
Forms("Import Menü").Handy_ID.BackColor = intHandy_ID_Farbe
Forms("Import Menü").PersHandy_ID.BackColor = intPersHandy_ID_Farbe
Forms("Import Menü").Handy_Landesvorwahl.BackColor = intHandy_ID_Farbe
Forms("Import Menü").Handy_Vorwahl.BackColor = intHandy_ID_Farbe
Forms("Import Menü").Handy_Rufnummer.BackColor = intHandy_ID_Farbe


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Farbe_Faxnummer_einstellen
' Autor          : Stefan Bauer
' Datum          : 25.10.2013
' Beschreibung   : Stellt die Farbe der Felder der Faxnummer im Importmenü ein
'---------------------------------------------------------------------------------------
'
Sub Datenimport_Farbe_Faxnummer_einstellen(intFax_ID_Farbe As Long, intPersFax_ID_Farbe As Long)


'Bewusst ohne Fehlermeldung: nur Farbe im Importmenü
On Error Resume Next

'ID und Farbe der Faxnummer eintragen
Forms("Import Menü").Fax_ID.BackColor = intFax_ID_Farbe
Forms("Import Menü").PersFax_ID.BackColor = intPersFax_ID_Farbe
Forms("Import Menü").Fax_Landesvorwahl.BackColor = intFax_ID_Farbe
Forms("Import Menü").Fax_Vorwahl.BackColor = intFax_ID_Farbe
Forms("Import Menü").Fax_Rufnummer.BackColor = intFax_ID_Farbe


End Sub



'---------------------------------------------------------------------------------------
' Prozedur        : Excelvorlage_Dateiauswahl
' Autor           : Stefan
' Datum           : 19.09.2017
' Letzte Änderung : 01.04.2021
' Beschreibung    : Übernimmt eine Excelliste für den Import
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Dateiauswahl()
On Error GoTo sprFehler


Dim strDateiauswahl As String


strDateiauswahl = Dateiauswahl(Application.CurrentProject.Path, "Bitte wählen Sie die gewünschte Excelliste aus. Diese muss im passenden Vorlagen-Format sein:", "*.xlsx")


If Leer(strDateiauswahl) = True Then Exit Sub


'Jetzt die ausgewählte Datei übernehmen
Forms("Excelimport").Importdatei.Value = strDateiauswahl

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "Excelvorlage_Dateiauswahl")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_ADO_Fehler_abfangen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_ADO_Fehler_abfangen(strDateiname As String, strArbeitsblatt As String, Optional strBereich As String)
On Error GoTo sprFehler


Dim rst As ADODB.Recordset
Dim Excel_con As ADODB.Connection
Dim strConnection As String
Dim strSQL As String

Set Excel_con = New ADODB.Connection
Set rst = New ADODB.Recordset


'Den Treiber festlegen
strConnection = "DRIVER={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};DBQ=" & strDateiname & ";"


'Datenverbindung öffnen
With Excel_con
     .Open strConnection
     .CursorLocation = adUseClient
     End With


'Abfragestring zusammenstellen und Abfrage starten
strSQL = "SELECT * FROM [" & strArbeitsblatt & "$" & strBereich & "]"


With rst
     .Source = strSQL
     .CursorLocation = adUseClient
     .LockType = adLockReadOnly
     .CursorType = adOpenDynamic
     .ActiveConnection = Excel_con
     .Open
     DoEvents
     End With



rst.Close
Excel_con.Close
Set rst = Nothing
Set Excel_con = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "Excelvorlage_ADO_Fehler_abfangen")

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Datenimport_Person_Status_prüfen
' Autor          : Stefan
' Datum          : 19.09.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Person_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)


Dim strWhere As String

Dim rst As ADODB.Recordset

Dim strSuchstring As String
Dim strSuchstringKurz As String
Dim varDatum As Variant
Dim intGeschlecht As Integer

On Error GoTo sprFehler



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Personen geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Pers_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Nachname") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Vorname") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Geburtsdatum") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Geschlecht") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "Pers-ID" steht, dann weitermachen
        If IsNumeric(.Fields("Pers_ID").Value) = True Then
           .Fields("Pers_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_Person
           End If
        
        strSuchstring = ""
        varDatum = Null
        
        strSuchstring = strSuchstring & "Pers_Nachname='" & .Fields("Pers_Nachname").Value & "' "
        strSuchstring = strSuchstring & "AND Pers_Vorname='" & .Fields("Pers_Vorname").Value & "' "
        strSuchstringKurz = strSuchstring
        
        
        'Falls ein gültiges Geburtsdatum vorhanden ist, dann dieses übernehmen
        If IsDate(.Fields("Pers_Geburtsdatum").Value) = True Then
           strSuchstring = strSuchstring & "AND Pers_Geburtsdatum='" & Format(.Fields("Pers_Geburtsdatum").Value, "YYYYMMDD") & "' "
           End If
        
        
        'Jetzt prüfen, ob die Person schon vorhanden ist
        Select Case SPCount("Pers_ID", "Personen", strSuchstring)
                         
               Case Is = 0
                     
                    'Zur Sicherheit noch einmal prüfen, ob die Person nicht bereits ohne Geburtsdatum angelegt wurde
                    If IsDate(.Fields("Pers_Geburtsdatum").Value) = True Then
                  
                       If SPCount("Pers_ID", "Personen", strSuchstringKurz) > 0 Then
                          .Fields("Pers_Status").Value = "Ohne Geburtsdatum vorhanden"
                          GoTo sprWeiter_Person
                          End If
               
                       End If
               
               'Wenn das Anlegen von Personen deaktiviert ist, dann weiter springen
               If bAnlegen = False Then
                  .Fields("Pers_Status").Value = "Kein Treffer"
                  GoTo sprWeiter_Person
                  End If
               
               'Variable für Geschlecht füllen
               Select Case .Fields("Pers_Geschlecht").Value
                      
                      Case Is = "männlich", "Herr"
                           intGeschlecht = 10
                      
                      Case Is = "weiblich", "Frau"
                           intGeschlecht = 20
                      
                      Case Else
                           intGeschlecht = 30
                      
                      End Select
               
               
               
               'Die nicht vorhandene Person soll angelegt werden
               .Fields("Pers_ID").Value = SPAktionsabfrage("Prod_Insert_Person", 1, .Fields("Pers_Nachname").Value, Null, _
                                                           .Fields("Pers_Vorname").Value, Null, _
                                                           SQLDatum(.Fields("Pers_Geburtsdatum").Value), Null, Null, _
                                                           intGeschlecht, Null, "301100", TempVars("Benutzer_ID").Value, 1)
               
               .Fields("Pers_Status").Value = "Neu erstellt"
               
               
          Case Is = 1
               .Fields("Pers_ID").Value = SPLookup("Pers_ID", "Personen", strSuchstring)
               .Fields("Pers_Status").Value = "Bereits vorhanden"
          
          Case Else
               .Fields("Pers_Status").Value = "Mehrfach"
          
          
          End Select
        
       
        
sprWeiter_Person:
        
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     .Close
    
     End With
     


'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Personen wurden überprüft und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


Set rst = Nothing


   
Call Fehler("Datenimport", "Excelvorlage_Person_prüfen_und_anlegen", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Person_Geschlecht_ergänzen
' Autor          : Stefan
' Datum          : 17.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Person_Geschlecht_ergänzen(strDateiname As String, intErfolgsmeldung As Integer)

On Error GoTo sprFehler


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String

Dim intLänge As Integer
Dim i As Integer


On Error GoTo sprFehler


strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Personen geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Pers_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Nachname") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Vorname") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Geburtsdatum") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Geschlecht") = False Or _
        Recordset_Feld_existiert(rst, "Pers_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
          
          
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Bereits bestehende Werte prüfen und ggf. bereinigen
        If IsNull(.Fields("Pers_Geschlecht").Value) = False And .Fields("Pers_Geschlecht").Value <> vbNullString Then
           
           'Zulässige oder klar definierte Werte behandeln
           Select Case .Fields("Pers_Geschlecht").Value
                  
                  Case Is = "männlich", "weiblich"
                             GoTo sprWeiter_Person
                        
                  Case Is = "Mann", "Herr", "Herrn"
                            .Fields("Pers_Geschlecht").Value = "männlich"
                            GoTo sprWeiter_Person
                  
                  Case Is = "Frau"
                            .Fields("Pers_Geschlecht").Value = "weiblich"
                            GoTo sprWeiter_Person
                  
                  End Select
           
           End If
           
           
        'Das Feld Geschlecht ist entweder leer, oder es enthält einen unplausiblen Inhalt - jetzt Geschlecht heraussuchen
        If SPCount("VN_Geschlecht", "Zentraldateien.dbo.Vornamen", "VN_Vorname='" & .Fields("Pers_Vorname").Value & "'", vbNullString) = 1 Then
           .Fields("Pers_Geschlecht").Value = SPLookup("VN_Geschlecht", "Zentraldateien.dbo.Vornamen", "VN_Vorname='" & .Fields("Pers_Vorname").Value & "'", vbNullString)
           End If
        
        

sprWeiter_Person:
        
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With



'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Geschlechtsangaben zu den Personen wurden erfolgreich bereinigt. Bitte überprüfen Sie das Ergebnis", 0, True, False)
       



sprAusstieg:

Set rst = Nothing




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Person_Geschlecht_ergänzen", 0, Err.Description)


End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Adresse_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Adresse_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)

On Error GoTo sprFehler

Dim strWhere As String
Dim strSuchstring As String
Dim strSuchstringKurz As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL AND Adr_Straße IS NOT NULL AND Adr_Ort IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Adr_ID") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Straße") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Nr_von") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Buchstabe") = False Or _
        Recordset_Feld_existiert(rst, "Adr_PLZ") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Ort") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Land") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "Adr-ID" steht, dann weitermachen
        If IsNumeric(.Fields("Adr_ID").Value) = True Then
           .Fields("Adr_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_Adresse
           End If
        
        strSuchstring = ""
        strSuchstring = strSuchstring & "Adr_Straße='" & .Fields("Adr_Straße").Value & "' "
        strSuchstring = strSuchstring & "AND Adr_Nr_von=" & .Fields("Adr_Nr_von").Value & " "
        If IsNull(.Fields("Adr_Buchstabe").Value) = False Then strSuchstring = strSuchstring & "AND Adr_Buchstabe='" & .Fields("Adr_Buchstabe").Value & "' "
        If IsNull(.Fields("Adr_PLZ").Value) = False Then strSuchstring = strSuchstring & "AND Adr_PLZ='" & .Fields("Adr_PLZ").Value & "' "
        strSuchstringKurz = strSuchstring
        strSuchstring = strSuchstring & "AND Adr_Ort='" & .Fields("Adr_Ort").Value & "' "


        'Jetzt prüfen, ob die Adresse schon vorhanden ist
        Select Case SPCount("Adr_ID", "Adressen", strSuchstring)
                         
               Case Is = 0
                     
                    'Zur Sicherheit noch einmal prüfen, ob die Adresse nicht bereits mit einem abweichenden Ort / Ortsteil angelegt wurde
                    If SPCount("Adr_ID", "Adressen", strSuchstringKurz) > 0 Then
                       .Fields("Adr_Status").Value = "Mit abweichendem Ort vorhanden"
                       GoTo sprWeiter_Adresse
                       End If
               
               'Wenn das Anlegen von Adresseen deaktiviert ist, dann weiter springen
               If bAnlegen = False Then
                  .Fields("Adr_Status").Value = "Kein Treffer"
                  GoTo sprWeiter_Adresse
                  End If
               
               
               'Die nicht vorhandene Adresse soll angelegt werden
               .Fields("Adr_ID").Value = SPAktionsabfrage("Prod_Insert_Adresse", 1, .Fields("Adr_Straße").Value, .Fields("Adr_Nr_von").Value, _
                                                          Null, .Fields("Adr_Buchstabe").Value, .Fields("Adr_PLZ").Value, _
                                                          .Fields("Adr_Ort").Value, .Fields("Adr_Land").Value, Null, _
                                                          1, 0, "Datenimport Excelliste", TempVars("Benutzer_ID").Value, 1)
               
               .Fields("Adr_Status").Value = "Neu erstellt"
               
               
          Case Is = 1
               .Fields("Adr_ID").Value = SPLookup("Adr_ID", "Adressen", strSuchstring)
               .Fields("Adr_Status").Value = "Bereits vorhanden"
          
          Case Else
               .Fields("Adr_Status").Value = "Mehrfach"
          
          
          End Select

        
sprWeiter_Adresse:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Adressen wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")



sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Adresse_prüfen_und_anlegen", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_PersAdr_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_PersAdr_prüfen_und_anlegen(strDateiname As String, intErfolgsmeldung As Integer)


On Error GoTo sprFehler

Dim strWhere As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "PersAdr_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_ID") = False Or _
        Recordset_Feld_existiert(rst, "Adr_ID") = False Or _
        Recordset_Feld_existiert(rst, "PersAdr_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "PersAdr_ID" steht, dann weitermachen
        If IsNumeric(.Fields("PersAdr_ID").Value) = True Then
           .Fields("PersAdr_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_PersAdr
           End If
        
        'Wenn im Feld "Pers_ID" oder "Adr_ID" keine gültige ID steht, dann weiterspringen
        If IsNumeric(.Fields("Pers_ID").Value) = False Then GoTo sprWeiter_PersAdr
        If IsNumeric(.Fields("Adr_ID").Value) = False Then GoTo sprWeiter_PersAdr
        
        'Jetzt die Funktion zum Herausfinden der PersAdr_ID bzw. Neuerstellung aufrufen
        'Code zuletzt geändert am: 06.12.2018
        .Fields("PersAdr_ID").Value = SPAktionsabfrage("Prod_Insert_PersAdr", 1, .Fields("Pers_ID").Value, Null, Null, Null, Null, Null, Null, _
                                                       .Fields("Adr_ID").Value, "Datenimport Excelliste", Null, _
                                                       0, Null, TempVars("Benutzer_ID").Value, 1)
               
        .Fields("PersAdr_Status").Value = "Erstellt / vorhanden"
        

sprWeiter_PersAdr:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Adressverknüpfungen wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_PersAdr_prüfen_und_anlegen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Emailadresse_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Emailadresse_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)

On Error GoTo sprFehler

Dim strWhere As String
Dim strSuchstring As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL AND Email_Adresse IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die E-Mailadresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Email_ID") = False Or _
        Recordset_Feld_existiert(rst, "Email_Adresse") = False Or _
        Recordset_Feld_existiert(rst, "Email_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "Email_ID" steht, dann weitermachen
        If IsNumeric(.Fields("Email_ID").Value) = True Then
           .Fields("Email_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_Email
           End If
        
        strSuchstring = ""
        strSuchstring = strSuchstring & "Email_Adresse='" & .Fields("Email_Adresse").Value & "'"


        'Jetzt prüfen, ob die E-Mailadresse schon vorhanden ist
        Select Case SPCount("Email_ID", "Emailadressen", strSuchstring)
                         
               Case Is = 0
                     
                    'Wenn das Anlegen von E-Mailadresseen deaktiviert ist, dann weiter springen
                    If bAnlegen = False Then
                       .Fields("Email_Status").Value = "Kein Treffer"
                       GoTo sprWeiter_Email
                       End If
               
               'Die nicht vorhandene E-Mailadresse soll angelegt werden
               .Fields("Email_ID").Value = SPAktionsabfrage("Prod_Insert_Emailadresse", 1, .Fields("Email_Adresse").Value, 0, 1, 0, 1, 0, 0, 0, _
                                                            "Datenimport Excelliste", TempVars("Benutzer_ID").Value, 1)
               
               .Fields("Email_Status").Value = "Neu erstellt"
               
               
          Case Is = 1
               .Fields("Email_ID").Value = SPLookup("Email_ID", "Emailadressen", strSuchstring)
               .Fields("Email_Status").Value = "Bereits vorhanden"
          
          Case Else
               .Fields("Email_Status").Value = "Mehrfach"
          
          
          End Select

        
sprWeiter_Email:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die E-Mailadressen wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Emailadresse_prüfen_und_anlegen", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_PersEmail_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_PersEmail_prüfen_und_anlegen(strDateiname As String, intErfolgsmeldung As Integer)


On Error GoTo sprFehler

Dim strWhere As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "PersEmail_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_ID") = False Or _
        Recordset_Feld_existiert(rst, "Email_ID") = False Or _
        Recordset_Feld_existiert(rst, "PersEmail_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "PersEmail_ID" steht, dann weitermachen
        If IsNumeric(.Fields("PersEmail_ID").Value) = True Then
           .Fields("PersEmail_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_PersEmail
           End If
        
        'Wenn im Feld "Pers_ID" oder "Email_ID" keine gültige ID steht, dann weiterspringen
        If IsNumeric(.Fields("Pers_ID").Value) = False Then GoTo sprWeiter_PersEmail
        If IsNumeric(.Fields("Email_ID").Value) = False Then GoTo sprWeiter_PersEmail
        
        'Jetzt die Funktion zum Herausfinden der PersEmail_ID bzw. Neuerstellung aufrufen
        'Code zuletzt geändert am: 06.12.2018
        .Fields("PersEmail_ID").Value = SPAktionsabfrage("Prod_Insert_PersEmail", 1, .Fields("Pers_ID").Value, Null, Null, Null, Null, Null, Null, _
                                                       .Fields("Email_ID").Value, "Datenimport Excelliste", Null, _
                                                       0, Null, TempVars("Benutzer_ID").Value, 1)
               
        .Fields("PersEmail_Status").Value = "Erstellt / vorhanden"
        

sprWeiter_PersEmail:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Verknüpfung zur E-Mailadresse wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_PersEmail_prüfen_und_anlegen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Rufnummer_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Rufnummer_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)

On Error GoTo sprFehler

Dim intTel_Handy As Integer
Dim strWhere As String
Dim strSuchstring As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL AND TEL_Vorwahl IS NOT NULL AND Tel_Rufnummer IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Rufnummer geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Tel_ID") = False Or _
        Recordset_Feld_existiert(rst, "Tel_Vorwahl") = False Or _
        Recordset_Feld_existiert(rst, "Tel_Rufnummer") = False Or _
        Recordset_Feld_existiert(rst, "Tel_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "Tel_ID" steht, dann weitermachen
        If IsNumeric(.Fields("Tel_ID").Value) = True Then
           .Fields("Tel_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_Rufnummer
           End If
        
        strSuchstring = ""
        strSuchstring = strSuchstring & "Tel_Vorwahl='" & .Fields("Tel_Vorwahl").Value & "' "
        strSuchstring = strSuchstring & "AND Tel_Rufnummer='" & .Fields("Tel_Rufnummer").Value & "'"


        'Jetzt prüfen, ob die Rufnummer schon vorhanden ist
        Select Case SPCount("Tel_ID", "Rufnummern", strSuchstring)
                         
               Case Is = 0
                     
                    'Wenn das Anlegen von Rufnummeren deaktiviert ist, dann weiter springen
                    If bAnlegen = False Then
                       .Fields("Tel_Status").Value = "Kein Treffer"
                       GoTo sprWeiter_Rufnummer
                       End If
               
               'Bestimmen, ob es ggf. eine Handynummer ist
               If Len(.Fields("Tel_Vorwahl").Value) > 2 Then
                  
                  Select Case Left(.Fields("Tel_Vorwahl").Value, 3)
                         Case Is = "015", "016", "017"
                              intTel_Handy = 1
                         Case Else
                              intTel_Handy = 0
                         End Select
                  
                  Else
                  intTel_Handy = 0
                  End If
               
               
               
               'Die nicht vorhandene Rufnummer soll angelegt werden
               .Fields("Tel_ID").Value = SPAktionsabfrage("Prod_Insert_Rufnummer", 1, "0049", .Fields("Tel_Vorwahl").Value, _
                                                          .Fields("Tel_Rufnummer").Value, Null, 0, 1, intTel_Handy, 0, 1, _
                                                            "Datenimport Excelliste", TempVars("Benutzer_ID").Value, 1)
               
               .Fields("Tel_Status").Value = "Neu erstellt"
               
               
          Case Is = 1
               .Fields("Tel_ID").Value = SPLookup("Tel_ID", "Rufnummern", strSuchstring)
               .Fields("Tel_Status").Value = "Bereits vorhanden"
          
          Case Else
               .Fields("Tel_Status").Value = "Mehrfach"
          
          
          End Select

        
sprWeiter_Rufnummer:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Rufnummern wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Rufnummer_prüfen_und_anlegen", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_PersTel_prüfen_und_anlegen
' Autor          : Stefan
' Datum          : 14.10.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_PersTel_prüfen_und_anlegen(strDateiname As String, intErfolgsmeldung As Integer)


On Error GoTo sprFehler

Dim strWhere As String

Dim rst As ADODB.Recordset



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "PersTel_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_ID") = False Or _
        Recordset_Feld_existiert(rst, "Tel_ID") = False Or _
        Recordset_Feld_existiert(rst, "PersTel_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        'Wenn schon ein Wert im Feld "PersTel_ID" steht, dann weitermachen
        If IsNumeric(.Fields("PersTel_ID").Value) = True Then
           .Fields("PersTel_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_PersTel
           End If
        
        'Wenn im Feld "Pers_ID" oder "Tel_ID" keine gültige ID steht, dann weiterspringen
        If IsNumeric(.Fields("Pers_ID").Value) = False Then GoTo sprWeiter_PersTel
        If IsNumeric(.Fields("Tel_ID").Value) = False Then GoTo sprWeiter_PersTel
        
        'Jetzt die Funktion zum Herausfinden der PersTel_ID bzw. Neuerstellung aufrufen
        'Code zuletzt geändert am: 06.12.2018
        .Fields("PersTel_ID").Value = SPAktionsabfrage("Prod_Insert_PersTel", 1, .Fields("Pers_ID").Value, Null, Null, Null, Null, Null, Null, _
                                                       .Fields("Tel_ID").Value, "Datenimport Excelliste", Null, _
                                                       0, Null, TempVars("Benutzer_ID").Value, 1)
               
        .Fields("PersTel_Status").Value = "Erstellt / vorhanden"
        

sprWeiter_PersTel:
        
        .MoveNext
        Loop


     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch

     End With



'Ggf. eine Erfolgsmeldung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Verknüpfung zur Rufnummer wurden überprüft, ggf. angelegt und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis!", 0, True, False, 64, "Datenprüfung erfolgt")
       

sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_PersTel_prüfen_und_anlegen", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Straße_bereinigen
' Autor          : Stefan
' Datum          : 17.09.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Straße_bereinigen(strDateiname As String, intErfolgsmeldung As Integer)

Dim rst As ADODB.Recordset

Dim strAdr_Straße As String
Dim strAdr_Buchstabe As String
Dim strWhere As String
Dim strSuchstring As String

Dim intLänge As Integer
Dim i As Integer


On Error GoTo sprFehler



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Adr_ID") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Straße") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Nr_von") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Buchstabe") = False Or _
        Recordset_Feld_existiert(rst, "Adr_PLZ") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Ort") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Land") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF

        'Wenn schon ein Wert im Feld "Adr-ID" steht, dann weitermachen
        If IsNumeric(.Fields("Adr_ID").Value) = True Then
           .Fields("Adr_Status").Value = "Bereits vorhanden"
           GoTo sprWeiter_Adresse
           End If
        
        strSuchstring = ""

        If IsNull(.Fields("Adr_Straße").Value) = True Then GoTo sprWeiter_Adresse
        If Len(.Fields("Adr_Straße").Value) < 4 Then GoTo sprWeiter_Adresse
   
        intLänge = Len(.Fields("Adr_Straße").Value)

        For i = 1 To intLänge
            If IsNumeric(Mid(.Fields("Adr_Straße").Value, i, 1)) = True Then Exit For
            Next i
        
        strAdr_Straße = .Fields("Adr_Straße").Value

        .Fields("Adr_Straße").Value = CStr(Straßenbereinigung(Trim(Mid(strAdr_Straße, 1, i - 1))))

        If Len(Mid(strAdr_Straße, i)) > 0 Then

           If IsNumeric(Mid(strAdr_Straße, i)) Then
              
              .Fields("Adr_Nr_von").Value = Mid(strAdr_Straße, i)
              Else

              strAdr_Buchstabe = Mid(strAdr_Straße, i)
              intLänge = Len(Mid(strAdr_Straße, i))

              For i = 1 To intLänge
                  If IsNumeric(Mid(strAdr_Buchstabe, i, 1)) = False Then Exit For
                  Next i

              .Fields("Adr_Nr_von").Value = Trim(Funktion_Buchstaben_entfernen(Mid(strAdr_Buchstabe, 1, i - 1), 3))
              .Fields("Adr_Buchstabe").Value = Trim(Mid(strAdr_Buchstabe, i))

              End If
           End If


        i = 0
        intLänge = 0
        strAdr_Straße = ""
        strAdr_Buchstabe = ""


sprWeiter_Adresse:
        
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With

 


'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Straßen wurden erfolgreich bereinigt. Bitte überprüfen Sie das Ergebnis und speichern Sie dann die Datei manuell ab!", 0, True, False, 64, "Datenbereinigung erfolgt")
       


sprAusstieg:

Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Straße_bereinigen", 0, Err.Description)


End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Ort_bereinigen
' Autor          : Stefan
' Datum          : 113.013.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Ort_bereinigen(strDateiname As String, intErfolgsmeldung As Integer)


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strAdr_Ort As String
Dim strAdr_PLZ As String

Dim intLänge As Integer
Dim i As Integer


On Error GoTo sprFehler


strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Adr_ID") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Straße") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Nr_von") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Buchstabe") = False Or _
        Recordset_Feld_existiert(rst, "Adr_PLZ") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Ort") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Land") = False Or _
        Recordset_Feld_existiert(rst, "Adr_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF
        
        If IsNull(.Fields("Adr_Ort").Value) = True Then GoTo sprWeiter_Adresse
        If Len(.Fields("Adr_Ort").Value) < 4 Then GoTo sprWeiter_Adresse
   
        intLänge = Len(.Fields("Adr_Ort").Value)

        For i = 1 To intLänge
            If IsNumeric(Mid(.Fields("Adr_Ort").Value, i, 1)) = False Then Exit For
            Next i
        
        If i = 1 Then GoTo sprWeiter_Adresse
        
        strAdr_Ort = .Fields("Adr_Ort").Value

        .Fields("Adr_Ort").Value = Trim(Mid(strAdr_Ort, i))
            
        'Die Postleitzahl übernehmen
        If Len(Trim(Mid(strAdr_Ort, 1, intLänge - i))) > 0 Then
        
           .Fields("Adr_PLZ").Value = Trim(Mid(strAdr_Ort, 1, i))
                
           'Jetzt noch die Plausibilität der PLZ prüfen
           If SPCount("PLZ_ID", "Zentraldateien.dbo.PLZVorwahl", "PLZ_PLZ='" & .Fields("Adr_PLZ").Value & "'", vbNullString) = 0 Then
              .Fields("Adr_Status").Value = "PLZ nicht plausibel"
              End If
           
                
           End If
        
        
       
        i = 0
        intLänge = 0
        strAdr_Ort = ""
        strAdr_PLZ = ""

sprWeiter_Adresse:
        
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With



'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Orte wurden erfolgreich bereinigt. Bitte überprüfen Sie das Ergebnis (insbesondere die Hinweise im Feld 'Adr_Status')", 0, True, False, 64, "Datenbereinigung erfolgt")
       



sprAusstieg:

Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Ort_bereinigen", 0, Err.Description)


End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Excelvorlage_Gemeinde_prüfen
' Autor          : Stefan
' Datum          : 20.09.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Gemeinde_prüfen(strDateiname As String, intErfolgsmeldung As Integer)


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String
Dim strSuchstringKurz As String


On Error GoTo sprFehler


strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Gmd_ID") = False Or _
        Recordset_Feld_existiert(rst, "Gmd_Name") = False Or _
        Recordset_Feld_existiert(rst, "Gmd_Ort") = False Or _
        Recordset_Feld_existiert(rst, "Gmd_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF

        If IsNumeric(.Fields("Gmd_ID").Value) = True And IsNull(.Fields("Gmd_ID").Value) = False And _
           .Fields("Gmd_ID").Value <> vbNullString Then GoTo sprWeiter_Gemeinde

        strSuchstring = ""
        strSuchstring = strSuchstring & "Gmd_Name='" & .Fields("Gmd_Name").Value & "' "
        strSuchstringKurz = strSuchstring


        'Falls ein Ort vorhanden ist, dann diesen übernehmen
        If .Fields("Gmd_Ort").Value <> vbNullString And IsNull(.Fields("Gmd_Ort").Value) = False Then
           strSuchstring = strSuchstring & "AND Gmd_Ort='" & .Fields("Gmd_Ort").Value & "' "
           End If


        'Jetzt prüfen, ob die Gemeinde schon vorhanden ist
        Select Case SPCount("Gmd_ID", "Gemeinden", strSuchstring)

               Case Is = 0
                                
                    'Zur Sicherheit noch einmal prüfen, ob die Gemeinde nicht bereits ohne Ort angelegt wurde
                    If .Fields("Gmd_Ort").Value <> vbNullString And IsNull(.Fields("Gmd_Ort").Value) = False Then
                            
                       If SPCount("Gmd_ID", "Gemeinden", strSuchstringKurz) > 0 Then
                          .Fields("Gmd_Status").Value = "Alternativtreffer"
                          GoTo sprWeiter_Gemeinde
                          End If
                             
                       'Wenn es nur eine Gemeinde am Ort gibt, dann deren Daten übernehmen
                       If SPCount("Gmd_ID", "Gemeinden", "Gmd_Ort='" & .Fields("Gmd_Ort").Value & "'") = 1 Then
                          .Fields("Gmd_ID").Value = SPLookup("Gmd_ID", "Gemeinden", "Gmd_Ort='" & .Fields("Gmd_Ort").Value & "'")
                          .Fields("Gmd_Status").Value = "Alternativtreffer " & SPLookup("Gmd_Name", "Gemeinden", "Gmd_Ort='" & .Fields("Gmd_Ort").Value & "'")
                          GoTo sprWeiter_Gemeinde
                          End If
                             
                             
                       End If

               Case Is = 1
                    .Fields("Gmd_ID").Value = SPLookup("Gmd_ID", "Gemeinden", strSuchstring)
                    .Fields("Gmd_Status").Value = "Bereits vorhanden"

               Case Else
                    .Fields("Gmd_Status").Value = "Mehrfach"


               End Select


sprWeiter_Gemeinde:

        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With




'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Gemeinden wurden überprüft und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis und speichern Sie dann die Datei manuell ab!", 0, True, False, 64, "Datenprüfung erfolgt")



sprAusstieg:
Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume



Call Fehler("Datenimport", "Excelvorlage_Gemeinde_prüfen", 0, Err.Description)


End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Excelvorlage_Gemeindemitarbeit_prüfen_und_anlegen
' Autor           : Stefan
' Datum           : 27.09.2017
' Letzte Änderung : 23.10.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
' Im Rahmen der Umstellung der Gemeindemitarbeit auf Katalogwerte aktualisiert
'
Sub Excelvorlage_Gemeindemitarbeit_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String
Dim varDatum As Variant



On Error GoTo sprFehler




strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "PersGmd_ID") = False Or _
        Recordset_Feld_existiert(rst, "PersGmd_Status") = False Or _
        Recordset_Feld_existiert(rst, "Gmd_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_ID") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF

        'Prüfen, ob für die Person eine ID eingetragen ist
        If IsNumeric(.Fields("Pers_ID").Value) = False Or IsNull(.Fields("Pers_ID").Value) = True Or _
           .Fields("Pers_ID").Value = vbNullString Then GoTo sprWeiter_Gemeindemitarbeiter
         
        'Prüfen, ob für die Gemeinde eine ID eingetragen ist
        If IsNumeric(.Fields("Gmd_ID").Value) = False Or IsNull(.Fields("Gmd_ID").Value) = True Or _
           .Fields("Gmd_ID").Value = vbNullString Then GoTo sprWeiter_Gemeindemitarbeiter
   
        strSuchstring = ""
        varDatum = Null
        
        strSuchstring = strSuchstring & "Pers_ID=" & .Fields("Pers_ID").Value
        strSuchstring = strSuchstring & " AND Gmd_ID=" & .Fields("Gmd_ID").Value

        
        'Jetzt prüfen, ob die Gemeindemitarbeit schon vorhanden ist
        Select Case SPCount("PersGmd_ID", "PersGmd", strSuchstring)
   
               Case Is = 0
               
                    'Wenn das Anlegen von Personen deaktiviert ist, dann weiter springen
                    If bAnlegen = False Then
                       .Fields("PersGmd_Status").Value = "Kein Treffer"
                       GoTo sprWeiter_Gemeindemitarbeiter
                       End If
               
               
                    'Die nicht vorhandene Gemeindemitarbeit soll angelegt werden
                    .Fields("PersGmd_ID").Value = SPAktionsabfrage("Prod_Insert_PersGmd", 1, .Fields("Pers_ID").Value, .Fields("Gmd_ID").Value, _
                                                                   0, Null, TempVars("Benutzer_ID").Value, 1)
                    

                    
                    'Jetzt noch ergänzen, ob es sich um ein Gemeindemitglied handelt  - zuletzt geändert am: 28.10.2020
                    If SPAktionsabfrage("Prod_Update_PersGmd", 1, .Fields("PersGmd_ID").Value, , , PersGmd_Inhalt(rst, "PersGmd_Mitglied"), _
                                         , , , , , , , , , , , , , 0, , TempVars("Benutzer_ID").Value, 1, "Datenimport") = 0 Then GoTo sprWeiter_Gemeindemitarbeiter
                                          
                    .Fields("PersGmd_Status").Value = "Neu erstellt"
               
               
               Case Is = 1
                    .Fields("PersGmd_ID").Value = SPLookup("PersGmd_ID", "PersGmd", strSuchstring)
                    .Fields("PersGmd_Status").Value = "Bereits vorhanden"
          
               Case Else
                    .Fields("PersGmd_Status").Value = "Mehrfach"
          
          
               End Select
      
     

sprWeiter_Gemeindemitarbeiter:
   
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With




'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Personen wurden überprüft und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis und speichern Sie dann die Datei manuell ab!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Gemeindemitarbeit_prüfen_und_anlegen", 0, Err.Description)


End Sub



Private Function PersGmd_Inhalt(rst As ADODB.Recordset, strEingabeFeld As String) As Variant
On Error GoTo sprFehler



'Wenn das Feld nicht existiert, dann den Wert 0 übergeben
If Recordset_Feld_existiert(rst, strEingabeFeld) = False Then
   PersGmd_Inhalt = Null
   Exit Function
   End If


'Wenn das Feld eine Nummer ist, dann numerisch übernehmen
If IsNumeric(Trim(rst.Fields(strEingabeFeld).Value)) = True Then
   PersGmd_Inhalt = CInt(Trim(rst.Fields(strEingabeFeld).Value))
   Exit Function
   End If


'Sonst einfach übernehmen - Nullwerte und Leerwerte bleiben Null
PersGmd_Inhalt = CNull(rst.Fields(strEingabeFeld).Value)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenimport", "PersGmd_Inhalt")

End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Excelvorlage_Organisation_prüfen
' Autor           : Stefan
' Datum           : 07.01.2026
' Letzte Änderung : 07.01.2026
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Sub Excelvorlage_Organisation_prüfen(strDateiname As String, intErfolgsmeldung As Integer)


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String
Dim strSuchstringKurz As String


On Error GoTo sprFehler


strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "Org_ID") = False Or _
        Recordset_Feld_existiert(rst, "Org_Name") = False Or _
        Recordset_Feld_existiert(rst, "Org_Status") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF

        If IsNumeric(.Fields("Org_ID").Value) = True And IsNull(.Fields("Org_ID").Value) = False And _
           .Fields("Org_ID").Value <> vbNullString Then GoTo sprWeiter_Organisation

        strSuchstring = ""
        strSuchstring = strSuchstring & "Org_Name='" & .Fields("Org_Name").Value & "' "
        strSuchstringKurz = strSuchstring


        'Jetzt prüfen, ob die Organisation schon vorhanden ist
        Select Case SPCount("Org_ID", "Organisationen", strSuchstring)

               Case Is = 0
                                
               Case Is = 1
                    .Fields("Org_ID").Value = SPLookup("Org_ID", "Organisationen", strSuchstring)
                    .Fields("Org_Status").Value = "Bereits vorhanden"

               Case Else
                    .Fields("Org_Status").Value = "Mehrfach"


               End Select


sprWeiter_Organisation:

        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With




'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Organisationen wurden überprüft und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis und speichern Sie dann die Datei manuell ab!", 0, True, False, 64, "Datenprüfung erfolgt")



sprAusstieg:
Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume



Call Fehler("Datenimport", "Excelvorlage_Organisation_prüfen", 0, Err.Description)


End Sub





'------------------------------------------------------------------------------------------
' Prozedur        : Excelvorlage_Organisationszugehörigkeit_prüfen_und_anlegen
' Autor           : Stefan
' Datum           : 07.01.2026
' Letzte Änderung : 07.01.2026
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Excelvorlage_Organisationszugehörigkeit_prüfen_und_anlegen(strDateiname As String, bAnlegen As Boolean, intErfolgsmeldung As Integer)


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String
Dim varDatum As Variant



On Error GoTo sprFehler



strWhere = "Pers_Nachname IS NOT NULL AND Pers_Vorname IS NOT NULL"
Set rst = SPRecordset_Excel(strDateiname, "Datenimport", strWhere, "A3:AZ20000")

With rst
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     'Prüfen, ob die benötigten Felder vorhanden sind, damit die Adresse geprüft und angelegt werden können
     If Recordset_Feld_existiert(rst, "OrgVer_ID") = False Or _
        Recordset_Feld_existiert(rst, "OrgVer_Status") = False Or _
        Recordset_Feld_existiert(rst, "Org_ID") = False Or _
        Recordset_Feld_existiert(rst, "Pers_ID") = False Then
        Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt - die Überschriften stimmen nicht mit der Standardvorlage überein!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     'Jetzt die Durchlaufschleife starten
     Do Until .EOF

        'Prüfen, ob für die Person eine ID eingetragen ist
        If IsNumeric(.Fields("Pers_ID").Value) = False Or IsNull(.Fields("Pers_ID").Value) = True Or _
           .Fields("Pers_ID").Value = vbNullString Then GoTo sprWeiter_Organisationsverknüpfung
         
        'Prüfen, ob für die Organisation eine ID eingetragen ist
        If IsNumeric(.Fields("Org_ID").Value) = False Or IsNull(.Fields("Org_ID").Value) = True Or _
           .Fields("Org_ID").Value = vbNullString Then GoTo sprWeiter_Organisationsverknüpfung
   
        strSuchstring = ""
        varDatum = Null
        
        strSuchstring = strSuchstring & "Pers_ID=" & .Fields("Pers_ID").Value
        strSuchstring = strSuchstring & " AND Org_ID=" & .Fields("Org_ID").Value

        
        'Jetzt prüfen, ob die Organisationsverknüpfung schon vorhanden ist
        Select Case SPCount("OrgVer_ID", "OrgVerknüpfung", strSuchstring)
   
               Case Is = 0
               
                    'Wenn das Anlegen von Personen deaktiviert ist, dann weiter springen
                    If bAnlegen = False Then
                       .Fields("OrgVer_Status").Value = "Kein Treffer"
                       GoTo sprWeiter_Organisationsverknüpfung
                       End If
               
               
                    'Die nicht vorhandene Organisationsverknüpfung soll angelegt werden
                    .Fields("OrgVer_ID").Value = SPAktionsabfrage("Prod_Insert_OrgVerknüpfung", 1, .Fields("Org_ID").Value, .Fields("Pers_ID").Value, _
                                                                  CIntNull(.Fields("OrgVer_Art").Value), 1, Null, TempVars("Benutzer_ID").Value, 1)
                    
                                          
                    .Fields("OrgVer_Status").Value = "Neu erstellt"
               
               
               Case Is = 1
                    .Fields("OrgVer_ID").Value = SPLookup("OrgVer_ID", "OrgVerknüpfung", strSuchstring)
                    .Fields("OrgVer_Status").Value = "Bereits vorhanden"
          
               Case Else
                    .Fields("OrgVer_Status").Value = "Mehrfach"
          
          
               End Select
      
     

sprWeiter_Organisationsverknüpfung:
   
        .MoveNext
        Loop
     
     
     'Ganz am Ende die Änderungen anwenden
     .UpdateBatch
     
     End With




'Ggf. eine Erfolgsmeldung zur Datenbereinigung anzeigen
Call Erfolgsmeldung(intErfolgsmeldung, "Die Personen wurden überprüft und der Status in die Excelliste eingetragen. Bitte überprüfen Sie das Ergebnis und speichern Sie dann die Datei manuell ab!", 0, True, False, 64, "Datenprüfung erfolgt")
       


sprAusstieg:

Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenimport", "Excelvorlage_Organisationszugehörigkeit_prüfen_und_anlegen", 0, Err.Description)


End Sub