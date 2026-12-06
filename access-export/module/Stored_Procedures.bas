Option Compare Database
Option Explicit


Public strRückmeldungSQLServer As String
Public strSQLOLEDB As String
Public strSQLOLEDBds As String
Public strSQLODBC As String
Public strSQLNCLI As String
Private oDAO_DB As DAO.Database
'
'


'---------------------------------------------------------------------------------------
' Prozedur       : CurrentDbC
' Autor          : Stefan
' Datum          : 18.10.2019
' Beschreibung   : Funktion zur Performancesteigerung - ruft bereits bestehende DB-Objekte auf
'---------------------------------------------------------------------------------------
'
Public Property Get CurrentDbC() As DAO.Database
On Error GoTo sprFehler


If (oDAO_DB Is Nothing) Then
   Set oDAO_DB = CurrentDb
   End If

Set CurrentDbC = oDAO_DB

Exit Property

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Stored_Procedures", "CurrentDbC")

End Property


'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Connection_String
' Autor          : Stefan
' Datum          : 24.06.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
' strSQLODBC
' strSQLNCLI
' strSQLOLEDB

Function Funktion_Connection_String(strVerbindungsart As String, _
                                    strUID As String, _
                                    strPasswort As String) As String


Dim strServer As String
Dim strServer_MySQL As String
Dim strPort As String
Dim strPort_MySQL As String
Dim strDatenbank As String
Dim strDatenbank_MySQL As String

Dim db As Database
Dim rst As DAO.Recordset


On Error GoTo sprFehler



'Zuerst einmal die aktive Verbindung aufrufen
Set db = CurrentDbC
Set rst = db.OpenRecordset("SELECT * FROM Verbindungseinstellungen WHERE Verb_Aktiv<>0")


'Dann die Verbindungseinstellungen in die Variablen übernehmen
With rst
     strServer = rst.Fields("Verb_Server").Value
     strServer_MySQL = rst.Fields("Verb_Server_MySQL").Value
     strPort = rst.Fields("Verb_Port").Value
     strPort_MySQL = rst.Fields("Verb_Port_MySQL").Value
     If strUID = "" Then strUID = rst.Fields("Verb_UID").Value
     If strPasswort = "" Then strPasswort = rst.Fields("Verb_Passwort").Value
     strDatenbank = rst.Fields("Verb_Datenbank").Value
     strDatenbank_MySQL = rst.Fields("Verb_Datenbank_MySQL").Value
     End With



'Jetzt den Connection-String zusammensetzen
Select Case strVerbindungsart
   
       Case Is = "ODBC"
            
            ' {ODBC Driver 17 for SQL Server}
            '{SQL Server Native Client 11.0}
            Funktion_Connection_String = "ODBC;" & _
                                         "DRIVER={ODBC Driver 18 for SQL Server};" & _
                                         "SERVER=" & strServer & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "PWD=" & strPasswort & ";" & _
                                         "DATABASE=" & strDatenbank & ";" & _
                                         "Encrypt=No;"

            Exit Function
            
            
       Case Is = "ODBC_SQL_Server"

            Funktion_Connection_String = "ODBC;" & _
                                         "DRIVER={SQL Server};" & _
                                         "SERVER=" & strServer & ";" & _
                                         "PORT=" & strPort & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "PWD=" & strPasswort & ";" & _
                                         "DATABASE=" & strDatenbank & ";" & _
                                         "Encrypt=No;" & _
                                         "ADDRESS=" & strServer & ";"

            Exit Function
            
            
       
       Case Is = "SQLOLEDB"
            Funktion_Connection_String = "PROVIDER=SQLOLEDB.1;" & _
                                         "PASSWORD=" & strPasswort & ";" & _
                                         "PERSIST SECURITY INFO=TRUE;" & _
                                         "USER ID=" & strUID & ";" & _
                                         "INITIAL CATALOG=" & strDatenbank & ";" & _
                                         "DATA SOURCE=" & strServer
            Exit Function
       
       
       Case Is = "SQLNCLI"
            Funktion_Connection_String = "Provider=SQLNCLI11;" & _
                                         "SERVER=" & strServer & ";" & _
                                         "DATABASE=" & strDatenbank & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "Pwd=" & strPasswort & ";" & _
                                         "Trust Server Certificate=False;" & _
                                         "Application Intent=ReadOnly;"
            Exit Function
       
       
       Case Is = "SQLNCLIODBC"
            Funktion_Connection_String = "Driver={SQL Server Native Client 11.0};" & _
                                         "SERVER=" & strServer & ";" & _
                                         "DATABASE=" & strDatenbank & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "Pwd=" & strPasswort & ";" & _
                                         "Application Intent=ReadOnly;"
            Exit Function
       
       
       Case Is = "ODBCDS"
            Funktion_Connection_String = "ODBC;" & _
                                         "DRIVER={SQL-Server};" & _
                                         "SERVER=" & strServer & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "PWD=" & strPasswort & ";" & _
                                         "Trusted_Connection=No;" & _
                                         "APP=Microsoft® Windows® Operating System;" & _
                                         "DATABASE=" & strDatenbank & ";"
            
            Exit Function
       
              
       Case Is = "SQLOLEDBDS"
            Funktion_Connection_String = "PROVIDER=SQLOLEDB.1;" & _
                                         "PASSWORD=" & strPasswort & ";" & _
                                         "PERSIST SECURITY INFO=TRUE;" & _
                                         "USER ID=" & strUID & ";" & _
                                         "INITIAL CATALOG=" & strDatenbank & ";" & _
                                         "DATA SOURCE=" & strServer
            
            Exit Function
       
       
       
       Case Is = "MySQL"
            Funktion_Connection_String = "ODBC;" & _
                                         "DRIVER={MySQL ODBC 8.0 ANSI Driver};" & _
                                         "SERVER=" & strServer_MySQL & ";" & _
                                         "Port=" & strPort_MySQL & ";" & _
                                         "UID=" & strUID & ";" & _
                                         "PWD=" & strPasswort & ";" & _
                                         "DATABASE=" & strDatenbank_MySQL & ";"
            
            Exit Function
       
       
       
       Case Else
            Meldung "Fehler beim Verbinden der Datenbankverbindungen", vbExclamation
            Exit Function
            
       End Select



Set rst = Nothing
Set db = Nothing



On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing
Set db = Nothing

Call Fehler("Stored_Procedures", "Funktion_Connection_String", 0, Err.Description)

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : SPRecordset_Excel
' Autor          : Stefan
' Datum          : 09.10.2017
' Beschreibung   : Ruft eine Excelliste als Recordset auf und übergibt diesen
'---------------------------------------------------------------------------------------
'
Function SPRecordset_Excel(strExceldatei As String, strArbeitsblatt As String, strWhere As String, Optional strBereich As String, _
                           Optional strDatenfelder As String = "*", Optional intFehlerbehandlung As Integer = 1, _
                           Optional strReadOnly As String = "ReadOnly=0;", Optional bVerbindung_wieder_abbauen As Boolean = False) As ADODB.Recordset


Dim rst As ADODB.Recordset
Dim Excel_con As ADODB.Connection
Dim strConnection As String
Dim strSQL As String
Dim bZweiterVersuch As Boolean


bZweiterVersuch = False


'Je nach Aufrufart die Fehlerbehandlung einstellen
Select Case intFehlerbehandlung
       
       Case Is = 1
            On Error GoTo sprFehler
            
       Case Is = 2
            On Error Resume Next
            
       End Select



'Den Treiber festlegen
'strConnection = "DRIVER={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};DBQ=" & strExceldatei & ";" & strReadOnly
strConnection = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" & strExceldatei & ";Extended Properties=""Excel 12.0 Xml;IMEX=0"";"



Set Excel_con = New ADODB.Connection

'Datenverbindung öffnen
With Excel_con
     .Open strConnection
     .CursorLocation = adUseClient
     End With


'Abfragestring zusammenstellen und Abfrage starten
strSQL = "SELECT " & strDatenfelder & " FROM [" & strArbeitsblatt & "$" & strBereich & "] WHERE " & strWhere

Set rst = New ADODB.Recordset

With rst
     .Source = strSQL
     .CursorLocation = adUseClient
     .LockType = adLockBatchOptimistic
     .CursorType = adOpenDynamic
     .ActiveConnection = Excel_con
sprZweiterVersuch:
     .Open
     DoEvents
     End With


'Das Ergebnis übergeben oder die Verbindung wieder abbauen
If bVerbindung_wieder_abbauen = False Then
   Set SPRecordset_Excel = rst
   Else
   rst.Close
   Excel_con.Close
   Set rst = Nothing
   Set Excel_con = Nothing
   End If


sprEnde:


On Error GoTo 0
Exit Function

sprFehler:

If Err.Number = -2147467259 And bZweiterVersuch = False Then
   Err.Clear
   bZweiterVersuch = True
   Debug.Print "Fehler 2147467259 abgefangen"
   GoTo sprZweiterVersuch
   End If
   


Set Excel_con = Nothing
Set rst = Nothing

Set SPRecordset_Excel = Nothing


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "SPRecordset_Excel", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : SPRecordset
' Autor          : Stefan Bauer
' Datum          : 16.11.2013
' Beschreibung   : Globale Routine um einen DAO-Recordset zu laden
'                  Aufruftyp:   0 = Ohne Parameter
'                               1 = Mit Parameter
'---------------------------------------------------------------------------------------
'
Public Function SPRecordset(strStoredProcedure As String, intAufruftyp As Integer, _
                            ParamArray varParameter() As Variant) As DAO.Recordset
On Error GoTo sprFehler


Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim strParameter As String

Set db = CurrentDbC
Set qdf = db.CreateQueryDef("")

'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLODBC = vbNullString Then strSQLODBC = Funktion_Connection_String("ODBC", "", "")


'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler



With qdf
     .Connect = strSQLODBC
     
     Select Case intAufruftyp
     
            Case Is = 0
                 .SQL = "EXEC " & strStoredProcedure
            
            Case Is = 1
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter
                 
            End Select
                 
     Set SPRecordset = .OpenRecordset
     On Error GoTo sprFehler
     End With

Set db = Nothing



Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume

Call Fehler("Stored_Procedures", "SPRecordset")

Set qdf = Nothing
Set db = Nothing

End Function






'---------------------------------------------------------------------------------------
' Prozedur       : SPRecordsource
' Autor          : Stefan Bauer
' Datum          : 16.11.2013
' Beschreibung   : Erzeugt eine Recordsource und gibt deren Namen zurück
'---------------------------------------------------------------------------------------
'
Public Function SPRecordsource(strStoredProcedure As String, strNamenszusatz As String, ParamArray varParameter() As Variant) As String
On Error GoTo sprFehler


Dim db As DAO.Database
Dim qdf As DAO.QueryDef

Dim strParameter As String
Dim strName_Recordsource As String




'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler



'Den Namen der Recordsource zusammensetzen
strName_Recordsource = "pt" & strStoredProcedure & strNamenszusatz
strName_Recordsource = Replace(strName_Recordsource, ".", "_")


'Wenn die Abfrage schon existiert, dann direkt laden
If Abfrage_existiert(strName_Recordsource) = True Then
   
   Set db = CurrentDbC
   Set qdf = db.QueryDefs(strName_Recordsource)
   

' Vorherige Alternative - Löschung
'   On Error Resume Next
'   db.QueryDefs.Delete strName_Recordsource
'   On Error GoTo 0
   
   
   
   'Die Abfrage existiert noch nicht - dann erzeugen
   Else
   
   'Wenn der Connection-String noch unbelegt ist, jetzt holen
   If strSQLODBC = vbNullString Then strSQLODBC = Funktion_Connection_String("ODBC", "", "")
   
   Set db = CurrentDbC
   Set qdf = db.CreateQueryDef(strName_Recordsource)
   
   qdf.Connect = strSQLODBC
   
   End If



'Jetzt den SQL-Inhalt der Abfrage bestimmen
With qdf
     
     If strParameter <> "'Ohne_Parameter'" And strParameter <> vbNullString Then
        .SQL = "EXEC " & strStoredProcedure & " " & strParameter
        Else
        .SQL = "EXEC " & strStoredProcedure
        End If
     
     End With



Set db = Nothing

SPRecordsource = strName_Recordsource

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
SPRecordsource = ""
Call Fehler("Stored_Procedures", "SPRecordsource")

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : SPAktionsabfrage
' Autor          : Stefan Bauer
' Datum          : 16.11.2013
' Beschreibung   : Führt eine Aktionsabfrage mit einer Stored Procedure aus
'                  Rückgabetyp: 0 = Anzahl betroffene Zeilen,
'                               1 = Rückgabewert der SP mit Parameter
'                               2 = Ohne Parameter mit Anzahl betroffener Zeilen
'                               3 = Ohne Parameter und mit Rückgabewert der SP
'---------------------------------------------------------------------------------------
'
Public Function SPAktionsabfrage(strStoredProcedure As String, intRückgabetyp As Integer, _
                                 ParamArray varParameter() As Variant) As Long


Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim rst As DAO.Recordset

Dim strParameter As String

On Error GoTo sprFehler


'Rückgabevariable leeren
strRückmeldungSQLServer = ""



Set db = CurrentDbC
Set qdf = db.CreateQueryDef("")

'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLODBC = vbNullString Then strSQLODBC = Funktion_Connection_String("ODBC", "", "")


'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)


With qdf
     .Connect = strSQLODBC
     .ReturnsRecords = True
     
     'Entsprechend Rückgabetyp ggf. ergänzen
     Select Case intRückgabetyp
            
            Case Is = 0
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                
            Case Is = 1
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter
                 
            Case Is = 2
                 .SQL = "EXEC " & strStoredProcedure & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                 
            Case Is = 3
                 .SQL = "EXEC " & strStoredProcedure
                 
            End Select
                
     Set rst = .OpenRecordset
     
     SPAktionsabfrage = CIntNull(rst.Fields(0))
     If rst.Fields.count > 1 Then strRückmeldungSQLServer = CNullString(rst.Fields(1))
     End With


rst.Close
Set rst = Nothing
Set qdf = Nothing
Set db = Nothing


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
Set qdf = Nothing
Set db = Nothing
   
   
Call Fehler("Stored_Procedures", "SPAktionsabfrage", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : SPAktionsabfrage_dbl
' Autor          : Stefan Bauer
' Datum          : 07.09.2017
' Beschreibung   : Führt eine Aktionsabfrage mit einer Stored Procedure aus und gibt Double zurück
'                  Rückgabetyp: 0 = Anzahl betroffene Zeilen,
'                               1 = Rückgabewert der SP mit Parameter
'                               2 = Ohne Parameter mit Anzahl betroffener Zeilen
'                               3 = Ohne Parameter und mit Rückgabewert der SP
'---------------------------------------------------------------------------------------
'
Public Function SPAktionsabfrage_dbl(strStoredProcedure As String, intRückgabetyp As Integer, _
                                     ParamArray varParameter() As Variant) As Double

Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim rst As DAO.Recordset

Dim strParameter As String


On Error GoTo sprFehler



'Rückgabevariable leeren
strRückmeldungSQLServer = ""



Set db = CurrentDbC
Set qdf = db.CreateQueryDef("")

'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLODBC = vbNullString Then strSQLODBC = Funktion_Connection_String("ODBC", "", "")


'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler



With qdf
     .Connect = strSQLODBC
     .ReturnsRecords = True
     
     'Entsprechend Rückgabetyp ggf. ergänzen
     Select Case intRückgabetyp
            
            Case Is = 0
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                
            Case Is = 1
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter
                 
            Case Is = 2
                 .SQL = "EXEC " & strStoredProcedure & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                 
            Case Is = 3
                 .SQL = "EXEC " & strStoredProcedure
                 
            End Select
                
     Set rst = .OpenRecordset
     
     SPAktionsabfrage_dbl = CNullDbl(rst.Fields(0))
     If rst.Fields.count > 1 Then strRückmeldungSQLServer = CNullString(rst.Fields(1))
     End With


Set rst = Nothing
Set qdf = Nothing
Set db = Nothing


On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing
Set qdf = Nothing
Set db = Nothing


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "SPAktionsabfrage_dbl", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SPAktionsabfrage_dbl
' Autor          : Stefan Bauer
' Datum          : 03.10.2018
' Beschreibung   : Führt eine Aktionsabfrage mit einer Stored Procedure aus und gibt string zurück
'                  Rückgabetyp: 0 = Anzahl betroffene Zeilen,
'                               1 = Rückgabewert der SP mit Parameter
'                               2 = Ohne Parameter mit Anzahl betroffener Zeilen
'                               3 = Ohne Parameter und mit Rückgabewert der SP
'---------------------------------------------------------------------------------------
'
Public Function SPAktionsabfrage_str(strStoredProcedure As String, intRückgabetyp As Integer, _
                                     ParamArray varParameter() As Variant) As String

Dim db As DAO.Database
Dim qdf As DAO.QueryDef
Dim rst As DAO.Recordset

Dim strParameter As String


On Error GoTo sprFehler



'Rückgabevariable leeren
strRückmeldungSQLServer = ""



Set db = CurrentDbC
Set qdf = db.CreateQueryDef("")


'Wenn der Connection-String noch unbelegt ist, jetzt holen
If strSQLODBC = vbNullString Then strSQLODBC = Funktion_Connection_String("ODBC", "", "")



'Hier folgt die Prüfung, ob Werte übergeben wurden. Nur dann wird der Parameter-String zusammengestellt - 25.08.2019
On Error Resume Next

If ((LBound(varParameter) = 0) And (UBound(varParameter) = -1)) Then
   Else
   strParameter = Parameterliste(varParameter)
   End If

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)



With qdf
     .Connect = strSQLODBC
     .ReturnsRecords = True
     
     'Entsprechend Rückgabetyp ggf. ergänzen
     Select Case intRückgabetyp
            
            Case Is = 0
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                
            Case Is = 1
                 .SQL = "EXEC " & strStoredProcedure & " " & strParameter
                 
            Case Is = 2
                 .SQL = "EXEC " & strStoredProcedure & vbCrLf & "SELECT @@ROWCOUNT AS RecordsAffected"
                 
            Case Is = 3
                 .SQL = "EXEC " & strStoredProcedure
                 
            End Select
                
     Set rst = .OpenRecordset
     
     'Liefert die Prozedur keine Zeile, ist das kein Fehler: dann leere Rückgabe
     If rst.EOF Then
        SPAktionsabfrage_str = vbNullString
        Else
        SPAktionsabfrage_str = CNullString(rst.Fields(0))
        If rst.Fields.count > 1 Then strRückmeldungSQLServer = CNullString(rst.Fields(1))
        End If
     End With


Set rst = Nothing
Set qdf = Nothing
Set db = Nothing


On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing
Set qdf = Nothing
Set db = Nothing


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "SPAktionsabfrage_str", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Parameterliste
' Autor          : Stefan Bauer
' Datum          : 16.11.2013
' Beschreibung   : Stellt aus übergebenen Parametern einen String zusammen
'---------------------------------------------------------------------------------------
'
Public Function Parameterliste(ByVal varParameter As Variant) As String



Dim strParameter As String
Dim i As Integer


On Error Resume Next
i = UBound(varParameter(0))



If CBool(Err.Number = 0) Then
   
   On Error GoTo sprFehler
   
   For i = LBound(varParameter(0)) To UBound(varParameter(0))
    
       Select Case VarType(varParameter(0)(i))
           
              Case vbString
                   If varParameter(0)(i) = "NULL" Then
                      strParameter = strParameter & ", " & varParameter(0)(i)
                      Else
                      strParameter = strParameter & ", '" & varParameter(0)(i) & "'"
                      End If
           
              Case 0, 1
                   strParameter = strParameter & ", NULL"

              Case Else
                   strParameter = strParameter & ", " & Replace(CStr(varParameter(0)(i)), ",", ".")
           
              End Select

       Next i
   
   Else
   
   On Error GoTo sprFehler
   
   For i = LBound(varParameter) To UBound(varParameter)
    
       Select Case VarType(varParameter(i))
              
              Case vbString
                   If varParameter(i) = "NULL" Then
                      strParameter = strParameter & ", " & varParameter(i)
                      Else
                      varParameter(i) = Replace(varParameter(i), "'", "''")
                      strParameter = strParameter & ", '" & varParameter(i) & "'"
                      End If
           
              Case 0, 1, 10
                   strParameter = strParameter & ", NULL"
                   
              'Boolean
              Case 11
                   strParameter = strParameter & ", " & CStr(CNullInt(varParameter(i)))

              Case Else
                   strParameter = strParameter & ", " & Replace(CStr(varParameter(i)), ",", ".")
           
              End Select

       Next i

   End If
   
   
   


If Len(strParameter) > 0 Then
   strParameter = Mid$(strParameter, 3)
   End If


Parameterliste = strParameter







On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "Parameterliste", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : SPLookup
' Autor          : Stefan Bauer
' Datum          : 29.06.2014
' Beschreibung   : Führt eine Abfrage analog zu SPLookup mit einer Stored Procedure durch
'---------------------------------------------------------------------------------------
'
Public Function SPLookup(strFeld As String, strTabelle As String, _
                         Optional strKriterium As String, Optional strSchema As String = "dbo") As Variant


On Error GoTo sprFehler


Dim rst As DAO.Recordset




If Not Len(strKriterium) = 0 Then
   Set rst = SPRecordset("Prod_Dlookup", 1, strFeld, strSchema, strTabelle, strKriterium)
   Else
   Set rst = SPRecordset("Prod_Dlookup", 1, strFeld, strSchema, strTabelle, strKriterium)
   End If


If rst.EOF = True Then Exit Function


SPLookup = rst.Fields(0)

Set rst = Nothing





On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "SPLookup", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SPCount
' Autor          : Stefan Bauer
' Datum          : 09.08.2014
' Beschreibung   : Führt eine Abfrage analog zu SPCount mit einer Stored Procedure durch
'---------------------------------------------------------------------------------------
'
Public Function SPCount(strFeld As String, strTabelle As String, _
                        Optional strKriterium As String, Optional strSchema As String = "dbo") As Variant

On Error GoTo sprFehler


Dim rst As DAO.Recordset


On Error GoTo sprFehler



If Not Len(strKriterium) = 0 Then
   Set rst = SPRecordset("Prod_DCount", 1, strFeld, strSchema, strTabelle, strKriterium)
   Else
   Set rst = SPRecordset("Prod_DCount", 1, strFeld, strSchema, strTabelle, strKriterium)
   End If



SPCount = rst.Fields(0)

Set rst = Nothing



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Stored_Procedures", "SPCount", 0, Err.Description & vbCrLf & vbCrLf & "Prod_DCount" & vbTab & strFeld & vbTab & strSchema & vbTab & strTabelle & vbTab & strKriterium)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : SPMax
' Autor          : Stefan Bauer
' Datum          : 12.10.2014
' Beschreibung   : Führt eine Abfrage analog zu SPMax mit einer Stored Procedure durch
'---------------------------------------------------------------------------------------
'
Public Function SPMax(strFeld As String, strTabelle As String, _
                      Optional strKriterium As String) As Variant


Dim rst As DAO.Recordset


On Error GoTo sprFehler



If Not Len(strKriterium) = 0 Then
   Set rst = SPRecordset("Prod_DMax", 1, strFeld, "dbo", strTabelle, strKriterium)
   Else
   Set rst = SPRecordset("Prod_DMax", 1, strFeld, "dbo", strTabelle, strKriterium)
   End If



SPMax = rst.Fields(0)

Set rst = Nothing



On Error GoTo 0
Exit Function


sprFehler:

Call Fehler("Stored_Procedures", "SPMax", 0, Err.Description)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SPMin
' Autor          : Stefan Bauer
' Datum          : 20.01.2017
' Beschreibung   : Führt eine Abfrage analog zu DMin mit einer Stored Procedure durch
'---------------------------------------------------------------------------------------
'
Public Function SPMin(strFeld As String, strTabelle As String, Optional strKriterium As String) As Variant


Dim rst As DAO.Recordset


On Error GoTo sprFehler


If Not Len(strKriterium) = 0 Then
   Set rst = SPRecordset("Prod_DMin", 1, strFeld, "dbo", strTabelle, strKriterium)
   Else
   Set rst = SPRecordset("Prod_DMin", 1, strFeld, "dbo", strTabelle, strKriterium)
   End If



SPMin = rst.Fields(0)

Set rst = Nothing


On Error GoTo 0
Exit Function



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Stored_Procedures", "SPMin", 0, Err.Description)

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : SPSum
' Autor          : Stefan
' Datum          : 27.01.2017
' Beschreibung   : Führt eine Abfrage analog zu DSum mit einer Stored Procedure durch
'---------------------------------------------------------------------------------------
'
Public Function SPSum(strFeld As String, strTabelle As String, _
                      Optional strKriterium As String) As Variant



Dim rst As DAO.Recordset



On Error GoTo sprFehler



If Not Len(strKriterium) = 0 Then
   Set rst = SPRecordset("Prod_DSum", 1, strFeld, "dbo", strTabelle, strKriterium)
   Else
   Set rst = SPRecordset("Prod_DSum", 1, strFeld, "dbo", strTabelle, strKriterium)
   End If



SPSum = rst.Fields(0)

Set rst = Nothing



On Error GoTo 0
Exit Function



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Stored_Procedures", "SPSum", 0, Err.Description)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Recordset_Feld_existiert
' Autor          : Stefan
' Datum          : 09.10.2017
' Beschreibung   : Prüft, ob in einem ADODB-Recordset ein bestimmtes Feld vorhanden ist
'---------------------------------------------------------------------------------------
'
Public Function Recordset_Feld_existiert(rst As ADODB.Recordset, strFeldname As String) As Boolean

Dim strTemp As String


'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next

strTemp = rst.Fields(strFeldname).Name


Recordset_Feld_existiert = Err.Number = 0


'Dim oFeld As Variant
'
'
'For Each oFeld In rst.fields
'    If oFeld.Name = strFeldname Then
'       Recordset_Feld_existiert = True
'       Exit For
'       End If
'    Next oFeld


End Function