Option Compare Database

'---------------------------------------------------------------------------------------
' Prozedur        : Dokument_Upload
' Autor           : Stefan Bauer
' Datum           : 05.08.2015
' Letzte Änderung : 16.05.2020
' Beschreibung    : Lädt das ein Dokument in die Datenbank
'---------------------------------------------------------------------------------------
'
Function Dokument_Upload(strSpeicherpfad As String, intVER_ID As Integer, _
                         intFZ_ID As Integer, intPersFZ_ID As Long, _
                         strDS_Dateiname As String, strDS_Dateiendung As String) As Long

     


Dim rst As New ADODB.Recordset
Dim conn As New ADODB.Connection
Dim adStr As ADODB.stream

Set rst = New ADODB.Recordset
Set adStr = New ADODB.stream


On Error GoTo sprFehler


If Dir(strSpeicherpfad) = "" Then
   Meldung "Die Datei" & vbCrLf & vbCrLf & strSpeicherpfad & vbCrLf & vbCrLf & "ist nicht vorhanden!", vbExclamation
   GoTo sprFehler
   End If


'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLOLEDBds = vbNullString Then
   strSQLOLEDBds = Funktion_Connection_String("SQLOLEDBDS", "", "")
   End If


'Jetzt die direkte Verbindung zum SQL-Server öffnen
With conn
     .CursorLocation = adUseClient
     .ConnectionString = strSQLOLEDBds
     .Open
     End With


'Den Stream öffnen
With adStr
     .type = adTypeBinary
     .Open
     .LoadFromFile strSpeicherpfad
     End With


'Den Recordset öffnen
With rst
     .ActiveConnection = conn
     .CursorLocation = adUseClient
     .LockType = adLockOptimistic
     .CursorType = adOpenStatic
     .Source = "SELECT * FROM Dokumentenspeicher"
     .Open
     .AddNew
     
     .Fields("VER_ID").Value = intVER_ID
     .Fields("FZ_ID").Value = intFZ_ID
     .Fields("PersFZ_ID").Value = intPersFZ_ID
     .Fields("DS_Dateiname").Value = strDS_Dateiname
     .Fields("DS_Dateiendung").Value = strDS_Dateiendung
     .Fields("DS_Copyright").Value = vbNullString
     .Fields("DS_Copyright_Link").Value = vbNullString
     .Fields("DS_Hashwert").Value = Hashwert_von_Datei(strSpeicherpfad)
     .Fields("DS_Anlagedatum").Value = Format(Date, "yyyy-mm-dd")
     .Fields("DS_angelegt_durch").Value = TempVars("Benutzer_ID").Value
     .Fields("DS_Letzte_Änderung").Value = Format(Date, "yyyy-mm-dd")
     .Fields("DS_geändert_durch").Value = TempVars("Benutzer_ID").Value
     .Fields("DS_Dokument") = adStr.Read
     .Update
          
     Dokument_Upload = .Fields("DS_ID").Value
     
     End With


Set conn = Nothing
Set rst = Nothing
Set adStr = Nothing


Exit Function
    
sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Dokumente_Modul", "Dokument_Upload")
   End If

Dokument_Upload = 0

Set conn = Nothing
Set rst = Nothing
Set adStr = Nothing


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Freizeitdateien_Online
' Autor           : Stefan
' Datum           : 27.06.2020
' Letzte Änderung : 27.06.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Function Freizeitdateien_Online(intFZ_ID As Long) As Boolean



On Error GoTo sprFehler

Dim strParameter As String
Dim strDomain As String
Dim strDateiname As String
Dim strDS_Hashwert As String
Dim intAnzahl As Integer

Dim xmlDoc As MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim oURL As Object
Dim rst As DAO.Recordset

Const STR_BOUNDARY  As String = "3fbd04f5-b1ed-4060-99b9-fca7ff59c113"
Dim nFile           As Integer
Dim baBuffer()      As Byte
Dim sPostData       As String




'Jetzt alle zusätzlichen Veranstalter durchlaufen
strParameter = strParameter & "Benutzer_ID=" & TempVars("Benutzer_ID").Value & "&"
strParameter = Replace(strParameter, " ", "%20")


strDomain = TempVars("DE_Online_URL").Value & "dokumentenspeicher_insert.php?"



'Recordset mit den Bezeichnungen der Dateien öffnen, die zum Upload anstehen
Set rst = SPRecordset("Prod_Aufruf_Freizeit_Dokumente", 1, intFZ_ID, 4)



With rst
     
     'Falls es keine Anhänge für die Freizeit gibt, dann aussteigen
     If .EOF Then GoTo sprAusstieg
     
     'Jetzt alle Anhänge durchlaufen
     Do Until .EOF
        
        'Dateinamen bestimmen
        strDateiname = vbNullString
        strDateiname = Application.CurrentProject.Path & "\Dokumente\" & .Fields("DS_ID").Value & "_" & .Fields("DS_Dateiname").Value & _
                                            "." & .Fields("DS_Dateiendung").Value
        
                
        'Prüfen, ob der Anhang schon vorhanden ist, falls nicht, dann herunterladen
        If Dir$(strDateiname) = vbNullString Then
           If Dokument_Download(.Fields("DS_ID").Value, .Fields("DS_Dateiname").Value, .Fields("DS_Dateiendung").Value) = False Then
              GoTo sprWeiter
              End If
           
           'Prüfen, ob ein Hashwert vorhanden ist und übernehmen - falls nicht vorhanden, dann erzeugen
           If Leer(.Fields("DS_Hashwert").Value) = True Then
              strDS_Hashwert = Hashwert_von_Datei(strDateiname)
              
              'Code zuletzt geändert am: 15.06.2021 (durch: Stefan)
              If SPAktionsabfrage("Prod_Update_Dokumente", 1, .Fields("DS_ID").Value, Null, Null, Null, Null, Null, Null, Null, _
                                  Null, Null, Null, strDS_Hashwert, TempVars("Benutzer_ID").Value, 1) = 0 Then
                 Call Erfolgsmeldung(2, "Fehler beim Updaten der Angaben zum Dokument / zur Datei!", 3, True, False)
                 GoTo sprWeiter
                 End If
            
              
              Else
              strDS_Hashwert = CNullString(.Fields("DS_Hashwert").Value)
              End If
           
           Else
           
           'Prüfen, ob ein Hashwert vorhanden ist und übernehmen - falls nicht vorhanden, dann erzeugen
           If Leer(.Fields("DS_Hashwert").Value) = True Then
              strDS_Hashwert = Hashwert_von_Datei(strDateiname)
              
              'Code zuletzt geändert am: 15.06.2021 (durch: Stefan)
              If SPAktionsabfrage("Prod_Update_Dokumente", 1, .Fields("DS_ID").Value, Null, Null, Null, Null, Null, Null, Null, _
                                  Null, Null, Null, strDS_Hashwert, TempVars("Benutzer_ID").Value, 1) = 0 Then
                 Call Erfolgsmeldung(2, "Fehler beim Updaten der Angaben zum Dokument / zur Datei!", 3, True, False)
                 GoTo sprWeiter
                 End If
            
              
              Else
              strDS_Hashwert = CNullString(.Fields("DS_Hashwert").Value)
              End If
         
           
           'Wenn der Haswert der gespeicherten Datei nicht mit der online verfügbaren Datei identisch ist, dann diese downloaden
           If Hashwert_von_Datei(strDateiname) <> strDS_Hashwert Then
              
              'Vorherige Dateiversion löschen
              On Error GoTo sprDownload_übersprungen
              Kill strDateiname
              On Error GoTo sprFehler
              
              If Dokument_Download(.Fields("DS_ID").Value, .Fields("DS_Dateiname").Value, .Fields("DS_Dateiendung").Value) = False Then
                 GoTo sprWeiter
                 End If
              
sprDownload_übersprungen:
              
              If Err.Number > 0 Then
                 Err.Clear
                 Call Erfolgsmeldung(2, "Das Dokument " & .Fields("DS_Dateiname").Value & "." & .Fields("DS_Dateiendung").Value & " konnte nicht heruntergeladen werden!", 2, True)
                 End If
              
              End If
           
           
           End If
        
        
       

        
        'Die Datei signiert hochladen (Modul MunusZugang). Jedes Feld nur einmal;
        'die Signatur deckt alle Felder und den Dateiinhalt ab.
        Set xmlDoc = New MSXML2.DOMDocument60
        xmlDoc.loadXML Munus_Datei_Senden(strDomain, Array( _
                       "DS_ID", .Fields("DS_ID").Value, _
                       "VER_ID", TempVars("VER_ID").Value, _
                       "FZ_ID", intFZ_ID, _
                       "PersFZ_ID", .Fields("PersFZ_ID").Value, _
                       "DS_Versand", CInt(.Fields("FZ_Versand").Value), _
                       "DS_Verwendungszweck", .Fields("DS_Verwendungszweck").Value, _
                       "DS_Zielgruppe", .Fields("DS_Zielgruppe").Value, _
                       "DS_Dateiname", .Fields("DS_Dateiname").Value, _
                       "DS_Dateiendung", .Fields("DS_Dateiendung").Value, _
                       "DS_Copyright", .Fields("DS_Copyright").Value, _
                       "DS_Copyright_Link", .Fields("DS_Copyright_Link").Value, _
                       "DS_Hashwert", strDS_Hashwert, _
                       "Benutzer_ID", TempVars("Benutzer_ID").Value, _
                       "Benutzer", Benutzername), _
                       "uploadfile", strDateiname)
        
        
        Set xmlKnoten = xmlDoc.selectSingleNode("/Dateiupload/Rueckmeldung")


        Select Case CInt(xmlKnoten.text)
                     
               Case -5 To 0
                    Call Erfolgsmeldung(2, "Fehler beim Upload einer Datei zur Freizeit!", 2, True, False)

               Case Is = 1
                    intAnzahl = intAnzahl + 1
                     
               End Select
                     
       
        Set xmlKnoten = Nothing
        Set xmlDoc = Nothing
                             
               
        
        
        
sprWeiter:
        
        .MoveNext
        Loop
     
     .Close
     End With




sprAusstieg:


Set rst = Nothing
Set xmlKnoten = Nothing
Set xmlDoc = Nothing


Freizeitdateien_Online = True


On Error GoTo 0
Exit Function



sprFehler:


Freizeitdateien_Online = False

If Fehler_Entwickler() = True Then Stop: Resume





Call Fehler("Dokumente_Modul", "Freizeitdateien_Online", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Dokument_online_entfernen
' Autor           : Stefan
' Datum           : 01.07.2021
' Letzte Änderung : 01.07.2021
' Beschreibung    : Löscht ein Dokument aus der Onlinekomponente
'---------------------------------------------------------------------------------------
'
Public Function Dokument_online_entfernen(intAufrufart As Integer, intErfolgsmeldung As Integer, intDS_ID As Long, intFZ_ID As Long) As Boolean
On Error GoTo sprFehler


Dim strParameter As String




'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If Leer(TempVars("DE_Online_URL").Value) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Anmeldedaten hinterlegt, um ein Dokument online zu entfernen!", 1, True, False, vbInformation, "Fehlende Anmeldedaten")
   Exit Function
   End If
    
'Parameter zusammenstellen
strParameter = strParameter & "Aufrufart=" & intAufrufart & "&"
strParameter = strParameter & "DS_ID=" & intDS_ID & "&"
strParameter = strParameter & "FZ_ID=" & intFZ_ID

'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

'Jetzt den Löschvorgang ausführen
If Onlineschnittstelle("dokumentenspeicher_delete.php", 1, strParameter, "Dateiupload") < 1 Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Entfernen des Dokumentes aus der Onlinekomponente!", 2, True, False)
   Exit Function
   End If


'Jetzt die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Das Dokument wurde erfolgreich aus der Onlinedatenbank entfernt!", 0, True, False)
 
   
'Funktion erfolgreich ausgeführt
Dokument_online_entfernen = True
   
   
Exit Function
   
   
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Dokumente_Modul", "Dokument_online_entfernen")
Dokument_online_entfernen = False
   
   
End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Dokument_Download
' Autor          : Stefan
' Datum          : 07.08.2015
' Beschreibung   : Lädt ein Dokument aus der Datenbank herunter
'---------------------------------------------------------------------------------------
'
Public Function Dokument_Download(intDS_ID As Integer, strDS_Dateiname As String, strDS_Dateiendung As String) As Boolean
On Error GoTo sprFehler


Dim rst As New ADODB.Recordset
Dim conn As New ADODB.Connection
Dim adStr As ADODB.stream

Set rst = New ADODB.Recordset


'Den Mauszeiger auf beschäftigt schalten
DoCmd.Hourglass True



'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLOLEDBds = vbNullString Then
   strSQLOLEDBds = Funktion_Connection_String("SQLOLEDBDS", "", "")
   End If


'Jetzt die direkte Verbindung zum SQL-Server öffnen
With conn
     .CursorLocation = adUseClient
     .ConnectionString = strSQLOLEDBds
     .Open
     End With



'Den Recordset öffnen
With rst
     .ActiveConnection = conn
     .CursorLocation = adUseClient
     .LockType = adLockOptimistic
     .CursorType = adOpenKeyset
     .Source = "SELECT * FROM Dokumentenspeicher WHERE DS_ID=" & intDS_ID
     .Open
     End With


' ADO-Stream definieren
Set adStr = New ADODB.stream


' Festlegen, daß ein Binäres Format gelesen wird und Stream öffnen
With adStr
     .type = adTypeBinary
     .Open
     End With


' Stream aus DB-Feld einlesen
adStr.Write rst.Fields("DS_Dokument")

'Prüfen, ob der Speicherpfad vorhanden ist, falls nicht, dann anlegen
If Dir(Application.CurrentProject.Path & "\Dokumente\", vbDirectory) = "" Then
   MkDir (Application.CurrentProject.Path & "\Dokumente\")
   End If

'Prüfen, ob die Datei vorhanden ist, falls ja, dann ggf. löschen
If Dir$(Application.CurrentProject.Path & "\Dokumente\" & intDS_ID & "_" & strDS_Dateiname & "." & strDS_Dateiendung) <> vbNullString Then
   Kill Application.CurrentProject.Path & "\Dokumente\" & intDS_ID & "_" & strDS_Dateiname & "." & strDS_Dateiendung
   End If


' Stream als Datei speichern
adStr.SaveToFile Application.CurrentProject.Path & "\Dokumente\" & intDS_ID & "_" & strDS_Dateiname & "." & strDS_Dateiendung

'Den Mauszeiger auf fertig schalten
DoCmd.Hourglass False


Dokument_Download = True


adStr.Close
rst.Close
conn.Close


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing


Exit Function


sprFehler:
DoCmd.Hourglass False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Dokumente_Modul", "Dokument_Download")

On Error Resume Next

adStr.Close
rst.Close
conn.Close


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Aufruf_Dokument
' Autor           : Stefan
' Datum           : 27.07.2020
' Letzte Änderung : 27.07.2020
' Beschreibung    : Ruft die Details eines Dokuments im Freizeitmenü auf
'------------------------------------------------------------------------------------------
'
Public Function Aufruf_Dokument(intDS_ID As Long) As Boolean


On Error GoTo sprFehler



'Das Formular mit der Liste schließen
DoCmd.Close acForm, "Freizeit Dokumente", acSaveNo

'Jetzt das Formular mit dem Datensatz aufrufen
If intDS_ID > 0 Then

   'Datengrundlage für die Zielgruppe erstellen
   If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_4") = False Then
      If SPRecordsource("Prod_Aufruf_Katalogwerte", "_4", 1, 4) = "" Then GoTo sprFehler
      End If

   'Datengrundlage für den Verwendungszweck erstellen
   If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_32") = False Then
      If SPRecordsource("Prod_Aufruf_Katalogwerte", "_32", 1, 32) = "" Then GoTo sprFehler
      End If

   'Formular laden
   Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.SourceObject = "Dokument Einfachtreffer"
   
   'Datengrundlage laden
   If SPRecordsource("Prod_Aufruf_Dokumente", "", intDS_ID, 1) = vbNullString Then
      Call Erfolgsmeldung(2, "Fehler beim Laden der Daten zum Dokument / zur Datei", 2, True, False)
      Exit Function
      End If
   
   'Die Felder des Formulars mit Daten befüllen lassen
   If Formular_füllen(Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form, "Prod_Aufruf_Dokumente", intDS_ID) = False Then Exit Function

   'Dropdownwerte setzen
   Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.DS_Verwendungszweck_Klartext.Value = Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.DS_Verwendungszweck.Value
   Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.DS_Zielgruppe_Klartext.Value = Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form.DS_Zielgruppe.Value
   
   'Felder sperren, falls nur im Lesemodus geöffnet
   If isloaded("Freizeit Menü") = True Then
      If Forms("Freizeit Menü").Aufrufart.Value = 0 Then
         If Formular_Felder_sperren(Forms("Freizeit Menü").Freizeit_Unterformular_Dokumente.Form) = False Then GoTo sprFehler
         End If
      End If


   Else

   'Fehlermeldung ausgeben
   Call Erfolgsmeldung(2, "Fehler beim Erstellen der neuen Auswahlmöglichkeit!", 1, True, False)
   Exit Function

   End If



Aufruf_Dokument = True
    


On Error GoTo 0
Exit Function


sprFehler:

Aufruf_Dokument = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Dokumente_Modul", "Aufruf_Dokument", 0, Err.Description)


End Function


Private Function pvToByteArray(sText As String) As Byte()

pvToByteArray = StrConv(sText, vbFromUnicode)

End Function