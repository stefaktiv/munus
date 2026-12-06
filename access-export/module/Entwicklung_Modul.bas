Option Compare Database
Option Explicit




   


Sub Testbetrieb()
On Error GoTo sprFehler


Call Zufallsnamen_erzeugen
Call Zufallsadressen_erzeugen
Call Zufallsemails_erzeugen
Call Zufallsrufnummer_erzeugen

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Testbetrieb")

End Sub


Sub Zufallsnamen_erzeugen()


Dim rst As ADODB.Recordset
Dim conn As ADODB.Connection

Dim strAktNachname As String
Dim strAktVorname As String
Dim strAktGeburtsdatum As String
Dim strAktGeschlecht As String
Dim strZufallsNachname As String
Dim strZufallsVorname As String
Dim strZufallsgeburtsdatum As String
Dim strZufallsgeschlecht As String

Dim intDatensatzzähler As Integer
Dim intBearbeiteteDatensätze As Integer
Dim intZufallszahl As Integer
Dim intZufallsGeburtstag As Integer
Dim dGeburtstag As Date


intDatensatzzähler = SPMax("Pers_ID", "Personen", "Pers_ID>0")
intBearbeiteteDatensätze = 0


Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


With rst
     .Open "Select * FROM Personen ORDER BY Pers_ID", conn, adOpenDynamic, adLockOptimistic
     .MoveFirst
     
     Do Until .EOF
         
        If IsNull(.Fields("Pers_Nachname").Value) = False Then strAktNachname = .Fields("Pers_Nachname").Value
        If IsNull(.Fields("Pers_Vorname").Value) = False Then strAktVorname = .Fields("Pers_Vorname").Value
        If IsNull(.Fields("Pers_Geburtsdatum").Value) = False Then strAktGeburtsdatum = .Fields("Pers_Geburtsdatum").Value
        If IsNull(.Fields("Pers_Geschlecht").Value) = False Then strAktGeschlecht = .Fields("Pers_Geschlecht").Value
         
sprZufallsnummer1:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, neuer Versuch mit anderer Zufallszahl
          
        On Error GoTo sprZufallsnummer1
          
        'Zufallszahl erstellen, Nachname heraussuchen und zufällig gewählten Nachnamen eintragen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        'Prüfen, ob es mit der Nummer eine Person gibt
        If SPCount("Pers_ID", "Personen", "Pers_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer1
           End If
        
        If IsNull(SPLookup("Pers_Nachname", "Personen", "Pers_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer1
        strZufallsNachname = SPLookup("Pers_Nachname", "Personen", "Pers_ID=" & intZufallszahl)
        .Fields("Pers_Nachname").Value = strZufallsNachname
        .Fields("Pers_Geburtsname").Value = ""
        
        
sprZufallsnummer2:
        
        On Error GoTo sprZufallsnummer2
        
        'Zufallszahl erstellen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        'Prüfen, ob es mit der Nummer eine Person gibt
        If SPCount("Pers_ID", "Personen", "Pers_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer2
           End If
        
        'Prüfen, ob das Geschlecht der zufällig ausgewählten Person passt
        If SPLookup("Pers_Geschlecht", "Personen", "Pers_ID=" & intZufallszahl) <> _
           .Fields("Pers_Geschlecht").Value Or .Fields("Pers_Geschlecht").Value = "" Or _
           IsNull(.Fields("Pers_Geschlecht").Value) Then
           
           'Wenn das Geschlecht leer ist, kann auch der zufällig ausgewählte Vorname eingetragen werden
           If .Fields("Pers_Geschlecht").Value = "" Or IsNull(.Fields("Pers_Geschlecht").Value) Then
              
              strZufallsVorname = SPLookup("Pers_Vorname", "Personen", "Pers_ID=" & intZufallszahl)
              .Fields("Pers_Vorname").Value = strZufallsVorname
           
              Else
              
              'Sonst zurückspringen und neue Nummer ziehen
              GoTo sprZufallsnummer2
              End If
           
           Else
           
           'Wenn das Geschlecht passt, dann zufällig ausgewählten Vornamen eintragen
           If IsNull(SPLookup("Pers_Vorname", "Personen", "Pers_ID=" & intZufallszahl)) Then GoTo sprZufallsnummer2
           strZufallsVorname = SPLookup("Pers_Vorname", "Personen", "Pers_ID=" & intZufallszahl)
           .Fields("Pers_Vorname").Value = strZufallsVorname
           
           End If
        
        'Wenn ein Geburtsdatum vorhanden ist, dann den Tag des Geburtsdatums austauschen
        If Not IsNull(.Fields("Pers_Geburtsdatum").Value) Then
           intZufallsGeburtstag = Int((28 * Rnd) + 1)
           dGeburtstag = .Fields("Pers_Geburtsdatum").Value
           strZufallsgeburtsdatum = intZufallsGeburtstag & "." & _
                                    Val(Format(dGeburtstag, "mm")) & "." & _
                                    Val(Format(dGeburtstag, "yyyy"))
           
           .Fields("Pers_Geburtsdatum").Value = strZufallsgeburtsdatum
                                              
           End If
                 
        .Update
        
        Debug.Print "Datensatz " & intBearbeiteteDatensätze & ": " & _
                    strAktVorname & " " & strAktNachname & ", * " & strAktGeburtsdatum
        Debug.Print "               wird zu: " & _
                    strZufallsVorname & " " & strZufallsNachname & ", * " & strZufallsgeburtsdatum
          
        strAktNachname = ""
        strAktVorname = ""
        strAktGeburtsdatum = ""
        strAktGeschlecht = ""
        strZufallsNachname = ""
        strZufallsVorname = ""
        strZufallsgeburtsdatum = ""
        strZufallsgeschlecht = ""
        
        intBearbeiteteDatensätze = intBearbeiteteDatensätze + 1
        
        .MoveNext
        Loop
         
     .Close
         
     End With
     
     

Set rst = Nothing
Set conn = Nothing



End Sub



Sub Zufallsemails_erzeugen()
On Error GoTo sprFehler


Dim rst As ADODB.Recordset
Dim conn As ADODB.Connection
Dim strAktEmailadresse As String
Dim strBereinigteEmailadresse As String
Dim strNutzerDerEmailadresse As String
Dim intPers_ID As Variant
Dim intEmailzähler As Integer
Dim strDomain As String

'Domain der Testadressen abfragen (z. B. ein eigenes Sammelpostfach mit Catch-all);
'vorbelegt ist die Beispieldomain example.org
strDomain = Trim$(Eingabe("Domain für die Testadressen (Vorname.Nachname@Domain):", "Zufallsemails erzeugen", "example.org"))
If Left$(strDomain, 1) = "@" Then strDomain = Mid$(strDomain, 2)
If Len(strDomain) = 0 Then Exit Sub

intEmailzähler = 1

Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


With rst
     .Open "SELECT * FROM Emailadressen ORDER BY Email_Timestamp", conn, adOpenDynamic, adLockOptimistic
     .MoveFirst
     
     Do Until .EOF
        
        'If InStr(1, .fields("Email_Adresse").Value, "@" & strDomain) <> 0 Then GoTo sprWeiter
        
        strAktEmailadresse = .Fields("Email_Adresse").Value
        
        intPers_ID = SPLookup("Min(Pers_ID)", "PersEmail", "Email_ID=" & .Fields("Email_ID").Value)
                
        If IsNull(intPers_ID) = True Then GoTo sprWeiter
                
        strNutzerDerEmailadresse = Pers_Name_zu_ID(CInt(intPers_ID))
        strNutzerDerEmailadresse = Replace(strNutzerDerEmailadresse, " ", ".")
        strBereinigteEmailadresse = Funktion_Umlaute_entfernen(strNutzerDerEmailadresse) & "@" & strDomain
        
        'strAktEmailadresse = .fields("Email_Adresse").Value
        'strBereinigteEmailadresse = Replace(strAktEmailadresse, "@", "_at_")
        
        .Fields("Email_Adresse").Value = strBereinigteEmailadresse
        '.fields("Email_Adresse").Value = "testbestand" & intEmailzähler & "@" & strDomain
        
        Debug.Print "Aus " & strAktEmailadresse & " wird " & strBereinigteEmailadresse
        'Debug.Print "Aus " & strAktEmailadresse & " wird " & "testbestand" & intEmailzähler & "@" & strDomain
        
        intEmailzähler = intEmailzähler + 1
        .Update
        
sprWeiter:
        
        .MoveNext
        
        Loop
        
     End With



Set rst = Nothing
Set conn = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Zufallsemails_erzeugen")

End Sub


Sub Zufallsadressen_erzeugen()

Dim rst As ADODB.Recordset
Dim conn As ADODB.Connection
Dim strAktStraße As String
Dim strAktNr As String
Dim strAktPLZ As String
Dim strAktOrt As String
Dim strZufStraße As String
Dim strZufNr As String
Dim strZufPLZ As String
Dim strZufOrt As String
Dim intZufallszahl As Integer
Dim intDatensatzzähler As Integer

intDatensatzzähler = SPMax("Adr_ID", "Adressen", "Adr_ID>0")



Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


With rst
     .Open "Select * FROM Adressen ORDER BY Adr_ID", conn, adOpenDynamic, adLockOptimistic
     .MoveFirst
     
     Do Until .EOF
        
        If IsNull(.Fields("Adr_Straße").Value) = False Then strAktStraße = .Fields("Adr_Straße").Value
        If IsNull(.Fields("Adr_Nr_von").Value) = False Then strAktNr = .Fields("Adr_Nr_von").Value
        If IsNull(.Fields("Adr_PLZ").Value) = False Then strAktPLZ = .Fields("Adr_PLZ").Value
        If IsNull(.Fields("Adr_Ort").Value) = False Then strAktOrt = .Fields("Adr_Ort").Value
        
sprZufallsnummer1:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, neuer Versuch mit anderer Zufallszahl
        
        On Error GoTo sprZufallsnummer1
          
        'Zufallszahl erstellen, Nachname heraussuchen und zufällig gewählten Nachnamen eintragen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        'Prüfen, ob es mit der Nummer eine Person gibt
        If SPCount("Adr_ID", "Adressen", "Adr_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer1
           End If
                
        If IsNull(SPLookup("Adr_Straße", "Adressen", "Adr_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer1
        
        strZufStraße = SPLookup("Adr_Straße", "Adressen", "Adr_ID=" & intZufallszahl)
        strZufNr = Int((100 * Rnd) + 1)
        
        .Fields("Adr_Straße").Value = strZufStraße
        .Fields("Adr_Zusatz").Value = ""
        .Fields("Adr_Nr_von").Value = strZufNr
        .Fields("Adr_Nr_bis").Value = Null
        
        
        
sprZufallsnummer2:
        
        On Error GoTo sprZufallsnummer2
          
        'Zufallszahl erstellen, Nachname heraussuchen und zufällig gewählten Nachnamen eintragen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        'Prüfen, ob es mit der Nummer eine Person gibt
        If SPCount("Adr_ID", "Adressen", "Adr_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer1
           End If
                
        If IsNull(SPLookup("Adr_PLZ", "Adressen", "Adr_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer2
        If IsNull(SPLookup("Adr_Ort", "Adressen", "Adr_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer2
        
        strZufPLZ = SPLookup("Adr_PLZ", "Adressen", "Adr_ID=" & intZufallszahl)
        strZufOrt = SPLookup("Adr_Ort", "Adressen", "Adr_ID=" & intZufallszahl)
        
        .Fields("Adr_PLZ").Value = strZufPLZ
        .Fields("Adr_Ort").Value = strZufOrt


        Debug.Print "Aus " & strAktStraße & " " & strAktNr & ", " & strAktPLZ & " " & strAktOrt
        Debug.Print "wird " & strZufStraße & " " & strZufNr & ", " & strZufPLZ & " " & strZufOrt

        .Update
        
         strAktStraße = ""
         strAktNr = ""
         strAktPLZ = ""
         strAktOrt = ""
         strZufStraße = ""
         strZufNr = ""
         strZufPLZ = ""
         strZufOrt = ""
        
        .MoveNext
        
        Loop
        
     End With



Set rst = Nothing
Set conn = Nothing



End Sub



Sub Zufallsrufnummer_erzeugen()

Dim rst As ADODB.Recordset
Dim conn As ADODB.Connection
Dim strAktVW As String
Dim strAktNr As String
Dim strZufVW As String
Dim strZufNr As String
Dim intZufallszahl As Integer
Dim intDatensatzzähler As Integer


intDatensatzzähler = SPMax("Tel_ID", "Rufnummern", "Tel_ID>0")



Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


With rst
     .Open "Select * FROM Rufnummern ORDER BY Tel_ID", conn, adOpenDynamic, adLockOptimistic
     .MoveFirst
     
     Do Until .EOF
        
        If IsNull(.Fields("Tel_Vorwahl").Value) = False Then strAktVW = .Fields("Tel_Vorwahl").Value
        If IsNull(.Fields("Tel_Rufnummer").Value) = False Then strAktNr = .Fields("Tel_Rufnummer").Value

        
sprZufallsnummer1:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, neuer Versuch mit anderer Zufallszahl
        
        On Error GoTo sprZufallsnummer1
          
        'Zufallszahl erstellen, Nachname heraussuchen und zufällig gewählten Nachnamen eintragen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        If SPCount("Tel_ID", "Rufnummern", "Tel_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer1
           End If
                
        If IsNull(SPLookup("Tel_Vorwahl", "Rufnummern", "Tel_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer1
        
        strZufVW = SPLookup("Tel_Vorwahl", "Rufnummern", "Tel_ID=" & intZufallszahl)
        
        .Fields("Tel_Vorwahl").Value = strZufVW
        
        If Mid$(strZufVW, 1, 2) = "01" Then
           .Fields("Tel_Handy").Value = True
           Else
           .Fields("Tel_Handy").Value = False
           End If
        
        
sprZufallsnummer2:
        
        On Error GoTo sprZufallsnummer2
          
        'Zufallszahl erstellen, Nachname heraussuchen und zufällig gewählten Nachnamen eintragen
        intZufallszahl = Int((intDatensatzzähler * Rnd) + 1)
        
        If SPCount("Tel_ID", "Rufnummern", "Tel_ID=" & intZufallszahl) = 0 Then
           GoTo sprZufallsnummer2
           End If
                
        If IsNull(SPLookup("Tel_Rufnummer", "Rufnummern", "Tel_ID=" & intZufallszahl)) = True Then GoTo sprZufallsnummer2
        
        strZufNr = SPLookup("Tel_Rufnummer", "Rufnummern", "Tel_ID=" & intZufallszahl)
        
        .Fields("Tel_Rufnummer").Value = strZufNr


        Debug.Print "Aus (" & strAktVW & ") " & strAktNr
        Debug.Print "wird (" & strZufVW & ") " & strZufNr

        .Update
        
         strAktVW = ""
         strAktNr = ""
         strZufVW = ""
         strZufNr = ""
        
        .MoveNext
        
        Loop
        
     End With



Set rst = Nothing
Set conn = Nothing



End Sub




Sub Alle_Tabellennamen_ausgeben()
On Error GoTo sprFehler


Dim Accobj As AccessObject
Dim dbs As CurrentData

Set dbs = Application.CurrentData


For Each Accobj In dbs.AllTables

    If Left$(Accobj.Name, 4) <> "MSys" Then
       Debug.Print Accobj.Name
       End If
       
    Next Accobj

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Alle_Tabellennamen_ausgeben")

End Sub




'Routine um alle Formularfelder anzupassen
Sub Text_in_allen_Formularfeldern_ändern()

Dim obj As AccessObject
Dim ctl As control
    
    
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug für alle Formulare
On Error Resume Next
    
'DoCmd.Echo False
    
For Each obj In Application.CurrentProject.AllForms
    DoCmd.OpenForm obj.Name, acDesign
    
    Debug.Print "Form geöffnet - '" & obj.Name & "'"
    
    For Each ctl In Forms(obj.Name).Controls
        
        Select Case ctl.ControlType

'               Case acImage
'
'                    Debug.Print "Form geöffnet - '" & obj.Name & "' Bild: '" & ctl.Name & "'"

                
               Case acComboBox, acTextBox
                    
                    If ctl.BorderColor = RGB(192, 192, 192) Then
                       ctl.BorderColor = RGB(160, 161, 162)
                       DoCmd.Save acForm, obj.Name
                       End If
                    
                    If ctl.BorderColor = RGB(76, 83, 92) Then
                       ctl.BorderColor = RGB(160, 161, 162)
                       DoCmd.Save acForm, obj.Name
                       End If
                    
                    
                    If ctl.SpecialEffect = 2 Then
                       ctl.SpecialEffect = 0
                       ctl.BorderStyle = 1
                       ctl.BorderWidth = 0
                       ctl.BorderColor = RGB(76, 83, 92)
                       DoCmd.Save acForm, obj.Name
                       End If
                    
'                    If InStr(1, ctl.RowSource, "Evangelisch") Then
'                       Debug.Print "Text gefunden in Formular '" & obj.Name & "' // Dropdown-Box '" & ctl.Name & "'"
'                       Debug.Print ctl.RowSource
'                       Debug.Print
                       
'                    If InStr(1, ctl.DefaultValue, "evangelisch") Then
'                       Debug.Print "Text gefunden in Formular '" & obj.Name & "' // Dropdown-Box '" & ctl.Name & "'"
'                       Debug.Print ctl.DefaultValue
                       
                       'ctl.DefaultValue = "EFG - Evangelisch-Freikirchliche Gemeinde"
                       'DoCmd.Save acForm, obj.Name
'                       Debug.Print
                       
                       
'                       If obj.Name = "Newsletter Suche Gmd" Then
'                          strTemp = ctl.RowSource
'                          Else
'                          ctl.RowSource = strTemp
'                          End If
                       
                       'ctl.RowSource = strTemp

                       
'                       strTemp = ""
'                       strTemp = ctl.RowSource
'                       strTemp = Replace(strTemp, "EFG - evangelisch freikirchliche Gemeinde", "EFG - Evangelisch-Freikirchliche Gemeinde", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "EMK - evangelisch methodistische Gemeinde", "EMK - Evangelisch-methodistische Gemeinde", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "EL - evangelisch lutherische Gemeinde", "EL - Evangelisch-Lutherische Kirche", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "FEG - freie evangelische Gemeinde", "FEG - Freie evangelische Gemeinde", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "FP - freikirchliche Pfingstgemeinde", "BFP - Freikirchliche Pfingstgemeinde", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "BBFP", "BFP", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "BFP - freikirchliche Pfingstgemeinde", "BFP - Freikirchliche Pfingstgemeinde", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "RK - römisch katholische Gemeinde", "RK - Römisch-katholische Kirche", , , vbTextCompare)
'                       strTemp = Replace(strTemp, "ICF - international christian fellowship", "ICF - International Christian Fellowship", , , vbTextCompare)
'
'
'                       Debug.Print strTemp
'
'
'                       ctl.RowSource = strTemp
'
'                       strTemp = ""
'
                       
                       
'                       End If
'
               End Select
        Next ctl
        
    DoCmd.Close acForm, obj.Name
    
    Next obj

'DoCmd.Echo False

End Sub



Sub Text_in_allen_Reportfeldern_ändern()

Dim strFont(1 To 50) As String
Dim intReport_speichern As Integer
Dim i As Integer
Dim X As Integer

Dim obj As AccessObject
Dim ctl As control
    
    
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug für alle Berichte
On Error Resume Next
    
    
i = 1
    
    
For Each obj In Application.CurrentProject.AllReports
    DoCmd.OpenReport obj.Name, acDesign
    
    Debug.Print "report geöffnet - '" & obj.Name & "'"
    
    intReport_speichern = 2
    
    For Each ctl In Reports(obj.Name).Controls
        
        Select Case ctl.ControlType
                
               Case acComboBox, acTextBox
                    
                    If InStr(1, ctl.ControlSource, "[Formulare]![Hauptmenü]!") > 0 Or _
                       InStr(1, ctl.ControlSource, "[Forms]![Hauptmenü]!") > 0 Then
                       
                       Debug.Print ctl.Name & " -- " & ctl.ControlSource
                       ctl.ControlSource = Replace(ctl.ControlSource, "[Forms]![Hauptmenü]!", "[TempVars]!", 1)
                       ctl.ControlSource = Replace(ctl.ControlSource, "[Formulare]![Hauptmenü]!", "[TempVars]!", 1)
                       intReport_speichern = 1
                       End If
                    
                    
                    If InStr(1, ctl.ControlSource, "[TempVar]!") > 0 Then
                       
                       Debug.Print ctl.Name & " -- " & ctl.ControlSource
                       ctl.ControlSource = Replace(ctl.ControlSource, "[TempVar]!", "[TempVars]!", 1)
                       intReport_speichern = 1
                       End If
                    
                    
                    
'                    For x = 1 To i
'                        If ctl.FontName = strFont(x) Then GoTo sprWeiter
'                        Next x
'
'                    i = i + 1
'
'                    strFont(i) = ctl.FontName
                    
                    
               End Select
        
sprWeiter:
        
        Next ctl
        
    DoCmd.Close acReport, obj.Name, intReport_speichern
    
    Next obj



For X = 1 To i
    Debug.Print strFont(X)
    Next X


End Sub



Sub Datenquelle_aller_Berichte_ausgeben()

Dim i As Integer

Dim obj As AccessObject
'Dim ctl As Control
Dim xlApp As Object
Dim xlWB As Object



'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next

i = 2


Set xlApp = CreateObject("Excel.Application")
xlApp.Workbooks.Add

Set xlWB = xlApp.ActiveWorkbook




'For Each obj In Application.CurrentProject.AllForms
'
'    DoCmd.OpenForm obj.Name, acViewDesign
'    Debug.Print obj.Name & "|" & Reports(obj.Name).RecordSource
'    DoCmd.Close acform, obj.Name, acSaveNo
'
'    Next obj


With xlApp
     
     .Range("A" & 1).Value = "Formular"
     .Range("B" & 1).Value = "RecordSource"
     .Range("C" & 1).Value = "Filter"
     .Range("D" & 1).Value = "Breite"
     .Range("E" & 1).Value = "Hoch- oder Querformat"
     .Range("F" & 1).Value = "Rand oben"
     .Range("G" & 1).Value = "Rand unten"
     .Range("H" & 1).Value = "Rand links"
     .Range("I" & 1).Value = "Rand rechts"
     .Range("J" & 1).Value = "Default Size"
     .Range("K" & 1).Value = "Device Name"
     .Range("L" & 1).Value = "Driver Name"
     .Range("M" & 1).Value = "Paper Size"
     .Range("N" & 1).Value = "Color Mode"
     .Range("O" & 1).Value = "Paper Bin"
     
     
     For Each obj In Application.CurrentProject.AllReports
            
         DoCmd.OpenReport obj.Name, acViewDesign
         
         'https://support.microsoft.com/de-de/office/paperbin-eigenschaft-papierschacht-c5d63fcc-d8ee-485e-b843-4a13de0453b9
         '1  acPRBNUpper
         '2  acPRBNLower
         '3  acPRBNMiddle
         '4  acPRBNManual
         '5  acPRBNEnvelope
         '7  acPRBNAuto
         '14 acPRBNCassette
         '15 acPRBNFormSource
         
         
         
         'Das Ausgabefach einstellen
         If Reports(obj.Name).Printer.PaperBin > 0 And Reports(obj.Name).Printer.PaperBin <> acPRBNAuto Then
            Reports(obj.Name).Printer.PaperBin = acPRBNAuto
            End If
                           
         'Jetzt die Seitenränder anpassen
         If Reports(obj.Name).Printer.Orientation = 1 And Reports(obj.Name).Printer.PaperSize = acPRPSA4 Then
            Reports(obj.Name).Printer.TopMargin = 284
            Reports(obj.Name).Printer.BottomMargin = 284
            Reports(obj.Name).Printer.LeftMargin = 284
            Reports(obj.Name).Printer.RightMargin = 284
            End If
         
         
         
         .Range("A" & i).Value = obj.Name
         .Range("B" & i).Value = Reports(obj.Name).RecordSource
         .Range("C" & i).Value = Reports(obj.Name).Filter
         .Range("D" & i).Value = Reports(obj.Name).Width

         If Reports(obj.Name).Printer.Orientation = 1 Then .Range("E" & i).Value = "Hochformat"
         If Reports(obj.Name).Printer.Orientation = 2 Then .Range("E" & i).Value = "Querformat"
         '.Range("E" & i).Value = Reports(obj.Name).PrtDevMode

         .Range("F" & i).Value = Reports(obj.Name).Printer.TopMargin
         .Range("G" & i).Value = Reports(obj.Name).Printer.BottomMargin
         .Range("H" & i).Value = Reports(obj.Name).Printer.LeftMargin
         .Range("I" & i).Value = Reports(obj.Name).Printer.RightMargin
         .Range("J" & i).Value = Reports(obj.Name).Printer.DefaultSize
         .Range("K" & i).Value = Reports(obj.Name).Printer.DeviceName
         .Range("L" & i).Value = Reports(obj.Name).Printer.DriverName
         .Range("M" & i).Value = Reports(obj.Name).Printer.PaperSize
         .Range("N" & i).Value = Reports(obj.Name).Printer.ColorMode
         .Range("O" & i).Value = Reports(obj.Name).Printer.PaperBin
         
         
         
         DoCmd.Close acReport, obj.Name, acSaveYes
         
         i = i + 1
         
         Next obj

     End With


xlApp.visible = True

Set xlWB = Nothing
Set xlApp = Nothing


''Unterformulare ausgeben
'For Each obj In Application.CurrentProject.AllForms
'
'    DoCmd.OpenForm obj.Name, acViewDesign
'
'    For Each ctl In Forms(obj.Name).Controls
'        If ctl.ControlType = 112 Then
'           Debug.Print obj.Name & "|" & ctl.Name & "|" & Forms(obj.Name).Controls(ctl.Name).SourceObject
'           End If
'        Next ctl
'
'    DoCmd.Close acForm, obj.Name, acSaveNo
'
'    Next obj







End Sub


Public Function Druckerbereiche_ausgeben()
On Error GoTo sprFehler


Dim p As Printer
    
For Each p In Application.Printers
    Debug.Print p.DeviceName
    Debug.Print "Rand oben: " & p.TopMargin
    Debug.Print "Rand unten: " & p.BottomMargin
    Debug.Print "Rand links:" & " " & p.LeftMargin
    Debug.Print "Rand rechts:" & " " & p.RightMargin
    Debug.Print " "
    Next

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Druckerbereiche_ausgeben")

End Function


Private Sub Unterberichte_aller_Berichte()

Dim i As Integer

Dim obj As AccessObject
Dim ctl As control
Dim xlApp As Object
Dim xlWB As Object



'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next

i = 2


Set xlApp = CreateObject("Excel.Application")
xlApp.Workbooks.Add

Set xlWB = xlApp.ActiveWorkbook




For Each obj In Application.CurrentProject.AllReports

    DoCmd.OpenReport obj.Name, acViewDesign
    Debug.Print obj.Name & "|" & Reports(obj.Name).RecordSource
    DoCmd.Close acReport, obj.Name, acSaveNo

    Next obj


With xlApp
     
     .Range("A" & 1).Value = "Bericht"
     .Range("B" & 1).Value = "RecordSource"
     .Range("C" & 1).Value = "Filter"
     
     For Each obj In Application.CurrentProject.AllReports

         DoCmd.OpenForm obj.Name, acViewDesign
         
         .Range("A" & i).Value = obj.Name
         .Range("B" & i).Value = Reports(obj.Name).RecordSource
         .Range("C" & i).Value = Reports(obj.Name).Filter
         
         DoCmd.Close acReport, obj.Name, acSaveNo
         
         i = i + 1
         
         Next obj

     End With





'Unterberichte ausgeben
For Each obj In Application.CurrentProject.AllReports

    DoCmd.OpenReport obj.Name, acViewDesign

    For Each ctl In Reports(obj.Name).Controls
        If ctl.ControlType = 112 Then
           Debug.Print obj.Name & "|" & ctl.Name & "|" & Reports(obj.Name).Controls(ctl.Name).SourceObject
           End If
        Next ctl

    DoCmd.Close acReport, obj.Name, acSaveNo

    Next obj


xlApp.visible = True

Set xlWB = Nothing
Set xlApp = Nothing
Set obj = Nothing


End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Generator_Feldtyp
' Datum          : 29.11.2026
' Beschreibung   : Feldtyp für die Prozedurgeneratoren; Bearbeiterspalten (*_angelegt_durch,
'                  *_geändert_durch) werden wie bisher gesondert behandelt (Zweig "String"),
'                  obwohl sie jetzt die Benutzer-ID als Zahl speichern
'---------------------------------------------------------------------------------------
'
Function Generator_Feldtyp(fld As DAO.Field) As Integer

If fld.Name Like "*_angelegt_durch" Or fld.Name Like "*_geändert_durch" Then
   Generator_Feldtyp = 10
   Else
   Generator_Feldtyp = fld.type
   End If

End Function


'---------------------------------------------------------------------------------------
' Prozedur        : Unterberichte_aller_Formulare
' Autor           : Stefan
' Datum           : 08.10.2021
' Letzte Änderung : 08.10.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Private Sub Unterberichte_aller_Formulare()

Dim i As Integer

Dim obj As AccessObject
Dim ctl As control
Dim xlApp As Object
Dim xlWB As Object



'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next

i = 2


Set xlApp = CreateObject("Excel.Application")
xlApp.Workbooks.Add

Set xlWB = xlApp.ActiveWorkbook




For Each obj In Application.CurrentProject.AllForms

    DoCmd.OpenReport obj.Name, acViewDesign
    Debug.Print obj.Name & "|" & Forms(obj.Name).RecordSource
    DoCmd.Close acForm, obj.Name, acSaveNo

    Next obj


With xlApp
     
     .Range("A" & 1).Value = "Formular"
     .Range("B" & 1).Value = "RecordSource"
     .Range("C" & 1).Value = "Filter"
     
     For Each obj In Application.CurrentProject.AllForms

         DoCmd.OpenForm obj.Name, acViewDesign
         
         .Range("A" & i).Value = obj.Name
         .Range("B" & i).Value = Forms(obj.Name).RecordSource
         .Range("C" & i).Value = Forms(obj.Name).Filter
         
         DoCmd.Close acForm, obj.Name, acSaveNo
         
         i = i + 1
         
         Next obj

     End With





'Unterberichte ausgeben
For Each obj In Application.CurrentProject.AllForms

    DoCmd.OpenForm obj.Name, acViewDesign

    For Each ctl In Forms(obj.Name).Controls
        If ctl.ControlType = 112 Then
           Debug.Print obj.Name & "|" & ctl.Name & "|" & Forms(obj.Name).Controls(ctl.Name).SourceObject
           
           
           xlApp.Range("D" & i).Value = obj.Name
           xlApp.Range("E" & i).Value = ctl.Name
           xlApp.Range("F" & i).Value = Forms(obj.Name).Controls(ctl.Name).SourceObject
                  
           i = i + 1
                      
           End If
        Next ctl

    DoCmd.Close acForm, obj.Name, acSaveNo

    Next obj


xlApp.visible = True

Set xlWB = Nothing
Set xlApp = Nothing
Set obj = Nothing


End Sub




Sub Formatübernahme_Unterformulare()
On Error GoTo sprFehler



Dim strQuellart As String

Dim strFormularbezeichnung As String
Dim strVerknüpfungsarten(4) As String
Dim strEntität(4) As String
Dim i As Integer
Dim Y As Integer
Dim ctl As control


strFormularbezeichnung = "Einfachtreffer"
'strFormularbezeichnung = "Mehrfachtreffer"
'strFormularbezeichnung = "Suchtreffer"
'strFormularbezeichnung = "Suche"


strQuellart = "Verband"

strVerknüpfungsarten(1) = "JUR"
'strVerknüpfungsarten(2) = "Verband"
strVerknüpfungsarten(2) = "Pers"
strVerknüpfungsarten(3) = "Gmd"
strVerknüpfungsarten(4) = "VER"

'strEntität(1) = "Adr"
'strEntität(2) = "Email"
strEntität(3) = "Kto"
'strEntität(4) = "Tel"



'Die große Durchlaufschleife der Entitäten öffnen
For i = 3 To 3
    
    If Formular_existiert(strQuellart & strEntität(i) & " " & strFormularbezeichnung) = False Then GoTo sprWeiter
    
    'Die Vorlage öffnen
    DoCmd.OpenForm strQuellart & strEntität(i) & " " & strFormularbezeichnung, acViewDesign
    
    
    'Die kleine Durchlaufschleife der einzelnen Formulare öffnen, die geprüft werden sollen
    For Y = 1 To 4
            
        If Formular_existiert(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung) = False Then GoTo sprWeiter1
            
            
        'Das Formular öffnen, in das die Formate übernommen werden sollen
        DoCmd.OpenForm strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung, acViewDesign
        
        'Höhe und Breite des Formulars angleichen
        Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Width = Forms(strQuellart & strEntität(i) & " " & strFormularbezeichnung).Width
        Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Detailbereich.Height = Forms(strQuellart & strEntität(i) & " " & strFormularbezeichnung).Detailbereich.Height
        
        'Alle Elemente durchlaufen
        For Each ctl In Forms(strQuellart & strEntität(i) & " " & strFormularbezeichnung).Controls
            
            'Wenn das Feld auch im anderen Formular vorhanden ist, Werte übernehmen
            If Feld_existiert(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung, ctl.Name) = True Then
               Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Height = ctl.Height
               Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Width = ctl.Width
               Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Left = ctl.Left
               Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Top = ctl.Top
               
               Select Case ctl.ControlType
               
                      Case Is = acCommandButton, acLabel
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Caption = ctl.Caption
                      
                      Case Is = acTextBox, acComboBox, acListBox, acCheckBox
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).TabIndex = ctl.TabIndex
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).Locked = ctl.Locked
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).enabled = ctl.enabled
               
                      Case Is = acTextBox
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).FontName = ctl.FontName
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).FontSize = ctl.FontSize
                           Forms(strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung).Controls(ctl.Name).FontWeight = ctl.FontWeight
                      
                      End Select
                                    
               End If
            
                
            Next ctl

                   
        'Jetzt wieder schließen
        DoCmd.Close acForm, strVerknüpfungsarten(Y) & strEntität(i) & " " & strFormularbezeichnung, acSaveYes
            
sprWeiter1:
    
        Next Y
    
    'Die Vorlage schließen
    DoCmd.Close acForm, strQuellart & strEntität(i) & " " & strFormularbezeichnung, acSaveNo
    
sprWeiter:
    
    Next i

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Formatübernahme_Unterformulare")

End Sub


Sub Zyklus_in_allen_Formularen_ändern()


Dim obj As AccessObject


'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next



For Each obj In Application.CurrentProject.AllForms

    DoCmd.OpenForm obj.Name, acViewDesign
    
    
    If Forms(obj.Name).Cycle <> 1 And Forms(obj.Name).DefaultView = 0 Then
       Forms(obj.Name).Cycle = 1
       DoCmd.Close acForm, obj.Name, acSaveYes
       Else
       DoCmd.Close acForm, obj.Name, acSaveNo
       End If
    
    
    
    Next obj


End Sub




Sub Schriftart_in_allen_Formularfeldern_ändern()

Dim obj As AccessObject
Dim ctl As control
    
    
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next
    
'DoCmd.Echo False
    
For Each obj In Application.CurrentProject.AllReports
    
    DoCmd.OpenReport obj.Name, acViewDesign
    
    'Debug.Print "Report geöffnet - '" & obj.Name & "'"
    
    
    For Each ctl In Reports(obj.Name).Controls
        
        If ctl.Name = "DE_VER_Bezeichnung" Then
           Debug.Print obj.Name
           End If
        
        
        If ctl.ControlType = 101 Then GoTo sprWeiter
        If ctl.ControlType = 102 Then GoTo sprWeiter
        If ctl.ControlType = 103 Then GoTo sprWeiter
        If ctl.ControlType = 106 Then GoTo sprWeiter
        If ctl.ControlType = 108 Then GoTo sprWeiter
        If ctl.ControlType = 112 Then GoTo sprWeiter
        
'        Debug.Print ctl.Name & " - " & ctl.ControlType & " - "; ctl.FontName
        
        If ctl.FontName = "Calibri" Then
           If ctl.FontSize = 8 Then
              If ctl.FontWeight = 700 Then
                 ctl.FontWeight = 400
                 Debug.Print "Schriftart geändert in Report " & obj.Name & " Control: " & ctl.Name
                 DoCmd.Save acReport, obj.Name
                 End If
              Else
              Debug.Print "Schriftgröße unpassend in Report " & obj.Name & " Control: " & ctl.Name & " ( " & ctl.FontSize & ")"
              End If
           End If
        
        
'         If ctl.FontName = "CorpoS" Then
'           ctl.FontName = "Calibri"
'           Debug.Print "Schriftart geändert in Report " & obj.Name & " Control: " & ctl.Name
'           DoCmd.Save acReport, obj.Name
'           End If
                
                
sprWeiter:
                
        Next ctl
        
    DoCmd.Close acReport, obj.Name
    
    Next obj

'DoCmd.Echo False

End Sub









Sub Tabellen_Strings_erstellen()
On Error GoTo sprFehler


Call Tabelle_Updatestring("dbo.Abrechnungen", "Abrechnungen")
Call Tabelle_Updatestring("dbo.Adressen", "Adressen")
Call Tabelle_Updatestring("dbo.Aufträge", "Aufträge")
Call Tabelle_Updatestring("dbo.Benutzer", "Benutzer")
Call Tabelle_Updatestring("dbo.Jugendringe", "Jugendringe")
Call Tabelle_Updatestring("dbo.Buchungen", "Buchungen")
Call Tabelle_Updatestring("dbo.Buchungskategorien", "Buchungskategorien")
Call Tabelle_Updatestring("dbo.Buchungskonten", "Buchungskonten")
Call Tabelle_Updatestring("dbo.Buchungsschlagworte", "Buchungsschlagworte")
Call Tabelle_Updatestring("dbo.Datenbankeinstellungen", "Datenbankeinstellungen")
Call Tabelle_Updatestring("dbo.Emailadressen", "Emailadressen")
Call Tabelle_Updatestring("dbo.Emailversand", "Emailversand")
Call Tabelle_Updatestring("dbo.Freizeiten", "Freizeiten")
Call Tabelle_Updatestring("dbo.Freizeitoptionen", "Freizeitoptionen")
Call Tabelle_Updatestring("dbo.Führungszeugnisse", "Führungszeugnisse")
Call Tabelle_Updatestring("dbo.FZFin", "FZFin")
Call Tabelle_Updatestring("dbo.Gemeinden", "Gemeinden")
Call Tabelle_Updatestring("dbo.GmdJUR", "GmdJUR")
Call Tabelle_Updatestring("dbo.Verbände", "Verbände")
Call Tabelle_Updatestring("dbo.Katalogwerte", "Katalogwerte")
Call Tabelle_Updatestring("dbo.Konten", "Konten")
Call Tabelle_Updatestring("dbo.LogPersFZ", "LogPersFZ")
Call Tabelle_Updatestring("dbo.Newsletter", "Newsletter")
Call Tabelle_Updatestring("dbo.NLS_XML", "NLS_XML")
Call Tabelle_Updatestring("dbo.PersAdr", "PersAdr")
Call Tabelle_Updatestring("dbo.PersJUR", "PersJUR")
Call Tabelle_Updatestring("dbo.PersEmail", "PersEmail")
Call Tabelle_Updatestring("dbo.PersFin", "PersFin")
Call Tabelle_Updatestring("dbo.PersFZ", "PersFZ")
Call Tabelle_Updatestring("dbo.PersFZRes", "PersFZRes")
Call Tabelle_Updatestring("dbo.PersVER", "PersVER")
Call Tabelle_Updatestring("dbo.PersGmd", "PersGmd")
Call Tabelle_Updatestring("dbo.PersGmd_XML", "PersGmd_XML")
Call Tabelle_Updatestring("dbo.PersKto", "PersKto")
Call Tabelle_Updatestring("dbo.Personen", "Personen")
Call Tabelle_Updatestring("dbo.PersTel", "PersTel")
Call Tabelle_Updatestring("dbo.Organisationen", "Organisationen")
Call Tabelle_Updatestring("dbo.Rechnungen", "Rechnungen")
Call Tabelle_Updatestring("dbo.Ressourcen", "Ressourcen")
Call Tabelle_Updatestring("dbo.Rufnummern", "Rufnummern")
Call Tabelle_Updatestring("dbo.TLA_XML", "TLA_XML")
Call Tabelle_Updatestring("dbo.Umsätze", "Umsätze")
Call Tabelle_Updatestring("dbo.Version", "Version")
Call Tabelle_Updatestring("dbo.XML", "XML")
Call Tabelle_Updatestring("dbo.XML_Res", "XML_Res")



Call Tabelle_Insertstring("dbo.Adressen", "Adressen")
Call Tabelle_Insertstring("dbo.Benutzer", "Benutzer")
Call Tabelle_Insertstring("dbo.Jugendringe", "Jugendringe")
Call Tabelle_Insertstring("dbo.Buchungen", "Buchungen")
Call Tabelle_Insertstring("dbo.Datenbankeinstellungen", "Datenbankeinstellungen")
Call Tabelle_Insertstring("dbo.Emailadressen", "Emailadressen")
Call Tabelle_Insertstring("dbo.Emailversand", "Emailversand")
Call Tabelle_Insertstring("dbo.Freizeiten", "Freizeiten")
Call Tabelle_Insertstring("dbo.Freizeitoptionen", "Freizeitoptionen")
Call Tabelle_Insertstring("dbo.FZFin", "FZFin")
Call Tabelle_Insertstring("dbo.Gemeinden", "Gemeinden")
Call Tabelle_Insertstring("dbo.GmdJUR", "GmdJUR")
Call Tabelle_Insertstring("dbo.Verbände", "Verbände")
Call Tabelle_Insertstring("dbo.Katalogwerte", "Katalogwerte")
Call Tabelle_Insertstring("dbo.Konten", "Konten")
Call Tabelle_Insertstring("dbo.LogPersFZ", "LogPersFZ")
Call Tabelle_Insertstring("dbo.NLS_XML", "NLS_XML")
Call Tabelle_Insertstring("dbo.PersAdr", "PersAdr")
Call Tabelle_Insertstring("dbo.PersJUR", "PersJUR")
Call Tabelle_Insertstring("dbo.PersEmail", "PersEmail")
Call Tabelle_Insertstring("dbo.PersFin", "PersFin")
Call Tabelle_Insertstring("dbo.PersFZ", "PersFZ")
Call Tabelle_Insertstring("dbo.PersFZRes", "PersFZRes")
Call Tabelle_Insertstring("dbo.PersVER", "PersVER")
Call Tabelle_Insertstring("dbo.PersGmd", "PersGmd")
Call Tabelle_Insertstring("dbo.PersGmd_XML", "PersGmd_XML")
Call Tabelle_Insertstring("dbo.PersKto", "PersKto")
Call Tabelle_Insertstring("dbo.Personen", "Personen")
Call Tabelle_Insertstring("dbo.PersTel", "PersTel")
Call Tabelle_Insertstring("dbo.Organisationen", "Organisationen")
Call Tabelle_Insertstring("dbo.Ressourcen", "Ressourcen")
Call Tabelle_Insertstring("dbo.Rufnummern", "Rufnummern")
Call Tabelle_Insertstring("dbo.TLA_XML", "TLA_XML")
Call Tabelle_Insertstring("dbo.Umsätze", "Umsätze")
Call Tabelle_Insertstring("dbo.Version", "Version")
Call Tabelle_Insertstring("dbo.XML", "XML")
Call Tabelle_Insertstring("dbo.XML_Res", "XML_Res")


Stop

Call Tabelle_Feldlänge("dbo.Adressen", "Adressen")
Call Tabelle_Feldlänge("dbo.Benutzer", "Benutzer")
Call Tabelle_Feldlänge("dbo.Jugendringe", "Jugendringe")
Call Tabelle_Feldlänge("dbo.Datenbankeinstellungen", "Datenbankeinstellungen")
Call Tabelle_Feldlänge("dbo.Emailadressen", "Emailadressen")
Call Tabelle_Feldlänge("dbo.Emailversand", "Emailversand")
Call Tabelle_Feldlänge("dbo.Freizeiten", "Freizeiten")
Call Tabelle_Feldlänge("dbo.FZFin", "FZFin")
Call Tabelle_Feldlänge("dbo.Gemeinden", "Gemeinden")
Call Tabelle_Feldlänge("dbo.GmdJUR", "GmdJUR")
Call Tabelle_Feldlänge("dbo.Verbände", "Verbände")
Call Tabelle_Feldlänge("dbo.Konten", "Konten")
Call Tabelle_Feldlänge("dbo.LogPersFZ", "LogPersFZ")
Call Tabelle_Feldlänge("dbo.NLS_XML", "NLS_XML")
Call Tabelle_Feldlänge("dbo.PersAdr", "PersAdr")
Call Tabelle_Feldlänge("dbo.PersJUR", "PersJUR")
Call Tabelle_Feldlänge("dbo.PersEmail", "PersEmail")
Call Tabelle_Feldlänge("dbo.PersFin", "PersFin")
Call Tabelle_Feldlänge("dbo.PersFZ", "PersFZ")
Call Tabelle_Feldlänge("dbo.PersFZRes", "PersFZRes")
Call Tabelle_Feldlänge("dbo.PersVER", "PersVER")
Call Tabelle_Feldlänge("dbo.PersGmd", "PersGmd")
Call Tabelle_Feldlänge("dbo.PersGmd_XML", "PersGmd_XML")
Call Tabelle_Feldlänge("dbo.PersKto", "PersKto")
Call Tabelle_Feldlänge("dbo.Personen", "Personen")
Call Tabelle_Feldlänge("dbo.PersTel", "PersTel")
Call Tabelle_Feldlänge("dbo.Ressourcen", "Ressourcen")
Call Tabelle_Feldlänge("dbo.Rufnummern", "Rufnummern")
Call Tabelle_Feldlänge("dbo.TLA_XML", "TLA_XML")
'Call Tabelle_Feldlänge("dbo.Umsätze", "Umsätze")
Call Tabelle_Feldlänge("dbo.Version", "Version")
Call Tabelle_Feldlänge("dbo.XML", "XML")
Call Tabelle_Feldlänge("dbo.XML_Res", "XML_Res")

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Tabellen_Strings_erstellen")

End Sub




Sub Tabelle_Updatestring(ODBCName As String, neuerName As String)
On Error GoTo sprFehler


Dim strSQL As String
Dim strVBA As String
Dim strFunktionsaufruf As String
Dim strSpeicherpfad As String

Dim i As Integer
Dim intMaxLänge As Integer

Dim fso As FileSystemObject
Dim tsUpdatestring As TextStream

Dim db As DAO.Database
Dim tdf As DAO.TableDef
Dim strConnect As String




'Jetzt den Connection-String zusammensetzen
strConnect = Funktion_Connection_String("ODBC", "", "")

    
If ExistiertTabelle(neuerName) = True Then
   Call TabelleLoeschen(neuerName)
   End If

    
Set db = CurrentDb
Set tdf = db.CreateTableDef(neuerName)
    
    With tdf
        .Connect = strConnect
        .SourceTableName = ODBCName
        .Attributes = dbAttachSavePWD
        End With
    
db.TableDefs.Append tdf
    

'Den Begin des SQL-Strings erzeugen
strSQL = "CREATE PROCEDURE [dbo].[Prod_Update_" & neuerName & "]" & vbCrLf & vbCrLf
strVBA = "Sub TProd_Update_" & neuerName & "(Prod_Update_" & neuerName & " As String, Eins As Integer, "
strFunktionsaufruf = "If SPAktionsabfrage(" & Chr(34) & "Prod_Update_" & neuerName & Chr(34) & ", 1, "
strSpeicherpfad = "C:\Munus\Entwicklung\" & Format(Date, "yyyy-mm-dd") & "_Prod_Update_" & neuerName & ".txt"



'Die maximale Feldlänge bestimmen
For i = 0 To tdf.Fields.count - 1
    If Len(tdf.Fields(i).Name) > intMaxLänge Then intMaxLänge = Len(tdf.Fields(i).Name)
    Next i

intMaxLänge = intMaxLänge + 4 + (4 - (intMaxLänge Mod 4))


'Die übergebenen Variablen für den Kopf der Funktion bestimmen
For i = 0 To tdf.Fields.count - 1
    
    Select Case Generator_Feldtyp(tdf.Fields(i))
           
           'Bit
           Case Is = 1
                strSQL = strSQL & vbTab & "@b" & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "bit" & Mit_Tab_füllen(3, 20) & "= NULL," & vbCrLf
                strVBA = strVBA & "Optional b" & tdf.Fields(i).Name & " as boolean, "
                strFunktionsaufruf = strFunktionsaufruf & " b" & tdf.Fields(i).Name & ","
           
           'Integer
           Case Is = 4
                If tdf.Fields(i).OrdinalPosition = 1 Then
                   strSQL = strSQL & vbTab & "@int" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "int" & Mit_Tab_füllen(3, 20) & "= 0," & vbCrLf
                   strVBA = strVBA & "Optional int" & tdf.Fields(i).Name & " as integer, "
                   strFunktionsaufruf = strFunktionsaufruf & " int" & tdf.Fields(i).Name & ","
                   Else
                   strSQL = strSQL & vbTab & "@int" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "int" & Mit_Tab_füllen(3, 20) & "= NULL," & vbCrLf
                   strVBA = strVBA & "Optional int" & tdf.Fields(i).Name & " as integer, "
                   strFunktionsaufruf = strFunktionsaufruf & " int" & tdf.Fields(i).Name & ","
                   End If
                   
           'Money
           Case Is = 5
                strSQL = strSQL & vbTab & "@int" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "money" & Mit_Tab_füllen(5, 20) & "= NULL," & vbCrLf
                strVBA = strVBA & "Optional int" & tdf.Fields(i).Name & " as integer, "
                strFunktionsaufruf = strFunktionsaufruf & " int" & tdf.Fields(i).Name & ","
           
           'Datetime
           Case Is = 8
                
                If InStr(1, tdf.Fields(i).Name, "Anlagedatum") > 0 Then GoTo sprWeiter
                If InStr(1, tdf.Fields(i).Name, "Letzte_Änderung") > 0 Then GoTo sprWeiter
                
                strSQL = strSQL & vbTab & "@d" & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "datetime" & Mit_Tab_füllen(8, 20) & "= NULL," & vbCrLf
                strVBA = strVBA & "Optional d" & tdf.Fields(i).Name & " as date, "
                strFunktionsaufruf = strFunktionsaufruf & " d" & tdf.Fields(i).Name & ","
           
           'Timestamp
           Case Is = 9
           
           'String
           Case Is = 10
                                
                If InStr(1, tdf.Fields(i).Name, "angelegt_durch") > 0 Then GoTo sprWeiter
                If InStr(1, tdf.Fields(i).Name, "geändert_durch") > 0 Then GoTo sprWeiter
                
                strSQL = strSQL & vbTab & "@str" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "nvarchar(" & tdf.Fields(i).Size & ")" & Mit_Tab_füllen(13, 20) & "= NULL," & vbCrLf
                strVBA = strVBA & "Optional str" & tdf.Fields(i).Name & " as string, "
                strFunktionsaufruf = strFunktionsaufruf & " str" & tdf.Fields(i).Name & ","
           
           'String (MAX)
           Case Is = 12
                strSQL = strSQL & vbTab & "@str" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "nvarchar(MAX)" & Mit_Tab_füllen(13, 20) & "= NULL," & vbCrLf
                strVBA = strVBA & "Optional str" & tdf.Fields(i).Name & " as string, "
                strFunktionsaufruf = strFunktionsaufruf & " str" & tdf.Fields(i).Name & ","
           
           'Undefiniert - Anhalten
           Case Else
                Stop
           
           End Select
           
sprWeiter:
           
    Next i
    
    
    
'Benutzername und Zwischenzeilen ergänzen
strSQL = strSQL & vbTab & "@intBenutzer_ID" & vbTab & vbTab & vbTab & "int" & vbTab & vbTab & "= NULL" & vbCrLf & vbCrLf
strSQL = strSQL & "AS" & vbCrLf & vbCrLf
strSQL = strSQL & "SET NOCOUNT ON" & vbCrLf & vbCrLf
strSQL = strSQL & "IF " & vbTab & "@int" & tdf.Fields(0).Name & " = 0" & vbCrLf & vbTab & "RETURN" & vbCrLf & vbCrLf
strSQL = strSQL & "UPDATE " & tdf.Name & vbCrLf & vbCrLf
strSQL = strSQL & "SET" & vbCrLf & vbCrLf
    
    
    
    
'Die Einzelwerte bestimmen
For i = 0 To tdf.Fields.count - 1
    
    Select Case Generator_Feldtyp(tdf.Fields(i))
           
           'Bit
           Case Is = 1
                strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "= COALESCE(@b" & tdf.Fields(i).Name & ", " & tdf.Fields(i).Name & "), " & vbCrLf
           
           'Integer
           Case Is = 4, 5
                
                If tdf.Fields(i).OrdinalPosition = 1 Then GoTo sprWeiter1
                strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "= COALESCE(@int" & tdf.Fields(i).Name & ", " & tdf.Fields(i).Name & "), " & vbCrLf
           
           'Datetime
           Case Is = 8
                
                If InStr(1, tdf.Fields(i).Name, "Anlagedatum") > 0 Then GoTo sprWeiter1
                
                If InStr(1, tdf.Fields(i).Name, "Letzte_Änderung") > 0 Then
                   strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "= CONVERT(DATE, GETDATE()), " & vbCrLf
                   GoTo sprWeiter1
                   End If
                
                strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "= COALESCE(@d" & tdf.Fields(i).Name & ", " & tdf.Fields(i).Name & "), " & vbCrLf
           
           'Timestamp
           Case Is = 9
           
           'String
           Case Is = 10, 12
                                
                If InStr(1, tdf.Fields(i).Name, "angelegt_durch") > 0 Then GoTo sprWeiter1
                
                If InStr(1, tdf.Fields(i).Name, "geändert_durch") > 0 Then
                   strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "= @intBenutzer_ID " & vbCrLf & vbCrLf & vbCrLf
                   GoTo sprWeiter1
                   End If
                
                strSQL = strSQL & vbTab & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "= COALESCE(@str" & tdf.Fields(i).Name & ", " & tdf.Fields(i).Name & "), " & vbCrLf
           
           'Undefiniert - Anhalten
           Case Else
                Stop
           
           End Select
           
sprWeiter1:
           
    Next i
    
    
    
'Ende bestimmen
strSQL = strSQL & "WHERE " & tdf.Fields(0).Name & "= @int" & tdf.Fields(0).Name & vbCrLf & vbCrLf & vbCrLf
strSQL = strSQL & "SELECT @@ROWCOUNT AS Treffer" & vbCrLf & vbCrLf & "RETURN"
strFunktionsaufruf = strFunktionsaufruf & " TempVars(""Benutzer_ID"").Value) = 0 Then GoTo sprFehler"
    
    
'Tabelle wieder löschen
Call TabelleLoeschen(neuerName)
    

Set fso = CreateObject("Scripting.FileSystemObject")
Set tsUpdatestring = fso.CreateTextFile(strSpeicherpfad, True, True)
    
tsUpdatestring.Write strSQL
tsUpdatestring.Close
    
Set fso = Nothing
Set tsUpdatestring = Nothing
    
'Debug.Print strFunktionsaufruf
Debug.Print strVBA

    
Stop
    
    
Exit Sub
   
    
sprFehler:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, Ausgabe im Direktfenster
Debug.Print "Verbinden der Tabelle " & neuerName & " fehlgeschlagen!"


End Sub




Sub Tabelle_Insertstring(ODBCName As String, neuerName As String)
On Error GoTo sprFehler


Dim strFunktionsaufruf As String
Dim fso As FileSystemObject
Dim tsUpdatestring As TextStream

Dim strSpeicherpfad As String
Dim strSQL As String
Dim i As Integer
Dim intMaxLänge As Integer

Dim db As DAO.Database
Dim tdf As DAO.TableDef
Dim strConnect As String
Dim strID As String



'Jetzt den Connection-String zusammensetzen
strConnect = Funktion_Connection_String("ODBC", "", "")

    
If ExistiertTabelle(neuerName) = True Then
   Call TabelleLoeschen(neuerName)
   End If

    
Set db = CurrentDb
Set tdf = db.CreateTableDef(neuerName)
    
    With tdf
        .Connect = strConnect
        .SourceTableName = ODBCName
        .Attributes = dbAttachSavePWD
        End With
    
db.TableDefs.Append tdf
    

'Den Begin des SQL-Strings erzeugen
strSQL = "CREATE PROCEDURE [dbo].[Prod_Insert_" & neuerName & "]" & vbCrLf & vbCrLf
strFunktionsaufruf = "intID = SPAktionsabfrage(" & Chr(34) & "Prod_Insert_" & neuerName & Chr(34) & ", 1, "
strSpeicherpfad = "C:\Munus\Entwicklung\" & Format(Date, "yyyy-mm-dd") & "_Prod_Insert_" & neuerName & ".txt"



'Die maximale Feldlänge bestimmen
For i = 0 To tdf.Fields.count - 1
    If Len(tdf.Fields(i).Name) > intMaxLänge Then intMaxLänge = Len(tdf.Fields(i).Name)
    Next i

intMaxLänge = intMaxLänge + 4 + (4 - (intMaxLänge Mod 4))



'Die übergebenen Variablen für den Kopf der Funktion bestimmen
For i = 0 To tdf.Fields.count - 1
    
    Select Case Generator_Feldtyp(tdf.Fields(i))
           
           'Bit
           Case Is = 1
                strSQL = strSQL & vbTab & "@b" & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "bit" & vbTab & vbTab & "= NULL," & vbCrLf
                strFunktionsaufruf = strFunktionsaufruf & " b" & tdf.Fields(i).Name & ","
           
           'Integer
           Case Is = 4
                If tdf.Fields(i).OrdinalPosition = 1 Then
                   strID = tdf.Fields(i).Name
                   Else
                   strSQL = strSQL & vbTab & "@int" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "int" & vbTab & vbTab & "= NULL," & vbCrLf
                   strFunktionsaufruf = strFunktionsaufruf & " int" & tdf.Fields(i).Name & ","
                   End If
                   
           'Money
           Case Is = 5
                strSQL = strSQL & vbTab & "@int" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "money" & vbTab & vbTab & "= NULL," & vbCrLf
                strFunktionsaufruf = strFunktionsaufruf & " int" & tdf.Fields(i).Name & ","
           
           'Datetime
           Case Is = 8
                
                If InStr(1, tdf.Fields(i).Name, "Anlagedatum") > 0 Then GoTo sprWeiter
                If InStr(1, tdf.Fields(i).Name, "Letzte_Änderung") > 0 Then GoTo sprWeiter
                
                strSQL = strSQL & vbTab & "@d" & tdf.Fields(i).Name & Mit_Tab_füllen(2 + Len(tdf.Fields(i).Name), intMaxLänge) & "datetime" & vbTab & vbTab & "= NULL," & vbCrLf
                strFunktionsaufruf = strFunktionsaufruf & " d" & tdf.Fields(i).Name & ","
           
           'Timestamp
           Case Is = 9
           
           'String
           Case Is = 10
                                
                If InStr(1, tdf.Fields(i).Name, "angelegt_durch") > 0 Then GoTo sprWeiter
                If InStr(1, tdf.Fields(i).Name, "geändert_durch") > 0 Then GoTo sprWeiter
                
                strSQL = strSQL & vbTab & "@str" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "nvarchar(" & tdf.Fields(i).Size & ")" & vbTab & vbTab & "= NULL," & vbCrLf
                strFunktionsaufruf = strFunktionsaufruf & " str" & tdf.Fields(i).Name & ","
           
           'String (MAX)
           Case Is = 12
                strSQL = strSQL & vbTab & "@str" & tdf.Fields(i).Name & Mit_Tab_füllen(4 + Len(tdf.Fields(i).Name), intMaxLänge) & "nvarchar(MAX)" & vbTab & vbTab & "= NULL," & vbCrLf
                strFunktionsaufruf = strFunktionsaufruf & " str" & tdf.Fields(i).Name & ","
           
           'Undefiniert - Anhalten
           Case Else
                Stop
           
           End Select
           
sprWeiter:
           
    Next i
    
    
    
'Benutzername und Zwischenzeilen ergänzen
strSQL = strSQL & vbTab & "@intBenutzer_ID" & vbTab & vbTab & vbTab & "int" & vbTab & vbTab & "= 0," & vbCrLf & vbCrLf
strSQL = strSQL & vbTab & "@bRückgabeID" & vbTab & vbTab & vbTab & "bit" & vbTab & vbTab & "= 1" & vbCrLf & vbCrLf
strSQL = strSQL & "AS" & vbCrLf & vbCrLf
strSQL = strSQL & "SET NOCOUNT ON" & vbCrLf & vbCrLf
strSQL = strSQL & "DECLARE @int" & strID & vbTab & vbTab & "int" & vbCrLf & vbCrLf
'Bearbeiterspalten speichern die Benutzer-ID (seit 29.11.2026), kein Name mehr nötig



strSQL = strSQL & "INSERT INTO " & tdf.Name & vbTab & " ( " & vbTab
        
    
'Die Felder bestimmen
For i = 0 To tdf.Fields.count - 1
    If tdf.Fields(i).OrdinalPosition = 1 Then GoTo sprWeiter2
    strSQL = strSQL & vbTab & tdf.Fields(i).Name & ", " & vbCrLf
sprWeiter2:
    Next i
    
'Das letzte Komma entfernen
strSQL = Left(strSQL, Len(strSQL) - 4)
    
    
'Zwischentext
strSQL = strSQL & ") " & vbCrLf & vbCrLf & " VALUES " & vbCrLf & vbCrLf & " ("
    
    
'Die Einzelwerte mit Variablen bestimmen
For i = 0 To tdf.Fields.count - 1
    
    Select Case Generator_Feldtyp(tdf.Fields(i))
           
           'Bit
           Case Is = 1
                strSQL = strSQL & vbTab & vbTab & "@b" & tdf.Fields(i).Name & ", " & vbCrLf
           
           'Integer
           Case Is = 4, 5
                
                If tdf.Fields(i).OrdinalPosition = 1 Then GoTo sprWeiter3
                strSQL = strSQL & vbTab & vbTab & "@int" & tdf.Fields(i).Name & ", " & vbCrLf
           
           'Datetime
           Case Is = 8
                                
                If InStr(1, tdf.Fields(i).Name, "Anlagedatum") > 0 Or _
                   InStr(1, tdf.Fields(i).Name, "Letzte_Änderung") > 0 Then
                   strSQL = strSQL & vbTab & vbTab & "CONVERT(DATE, GETDATE()), " & vbCrLf
                   GoTo sprWeiter3
                   End If
                
                strSQL = strSQL & vbTab & vbTab & "@d" & tdf.Fields(i).Name & ", " & vbCrLf

           'Timestamp
           Case Is = 9
           
           'String
           Case Is = 10, 12
                                
                If InStr(1, tdf.Fields(i).Name, "angelegt_durch") > 0 Or _
                   InStr(1, tdf.Fields(i).Name, "geändert_durch") > 0 Then
                   strSQL = strSQL & vbTab & vbTab & "@intBenutzer_ID, " & vbCrLf
                   GoTo sprWeiter3
                   End If
                
                strSQL = strSQL & vbTab & vbTab & "@str" & tdf.Fields(i).Name & ", " & vbCrLf
           
           'Undefiniert - Anhalten
           Case Else
                Stop
           
           End Select
           
sprWeiter3:
           
    Next i
    
    
'Das letzte Komma entfernen
strSQL = Left(strSQL, Len(strSQL) - 4)
    
'Schließende Klammer einfügen
strSQL = strSQL & ")" & vbCrLf & vbCrLf
    
    
'Ende bestimmen
strSQL = strSQL & "SET @int" & strID & " = SCOPE_IDENTITY()" & vbCrLf & vbCrLf
strSQL = strSQL & "SELECT @int" & strID & " AS " & strID & vbCrLf & vbCrLf & "RETURN"
strFunktionsaufruf = strFunktionsaufruf & " TempVars(""Benutzer_ID"").Value)"
    
    
'Tabelle wieder löschen
Call TabelleLoeschen(neuerName)
    
Set fso = CreateObject("Scripting.FileSystemObject")
Set tsUpdatestring = fso.CreateTextFile(strSpeicherpfad, True, True)
    
tsUpdatestring.Write strSQL
tsUpdatestring.Close
    
Set fso = Nothing
Set tsUpdatestring = Nothing
    
Debug.Print strFunktionsaufruf
    

    
Stop
    
    
Exit Sub
   
    
sprFehler:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, Ausgabe im Direktfenster
Debug.Print "Verbinden der Tabelle " & neuerName & " fehlgeschlagen!"


End Sub









Sub Tabelle_Feldlänge(ODBCName As String, neuerName As String)
On Error GoTo sprFehler


Dim i As Integer

Dim db As DAO.Database
Dim tdf As DAO.TableDef
Dim strConnect As String



'Jetzt den Connection-String zusammensetzen
strConnect = Funktion_Connection_String("ODBC", "", "")

    
If ExistiertTabelle(neuerName) = True Then
   Call TabelleLoeschen(neuerName)
   End If

    
Set db = CurrentDb
Set tdf = db.CreateTableDef(neuerName)
    
    With tdf
        .Connect = strConnect
        .SourceTableName = ODBCName
        .Attributes = dbAttachSavePWD
        End With
    
db.TableDefs.Append tdf
    


For i = 0 To tdf.Fields.count - 1
    
    Select Case tdf.Fields(i).type
           
           Case Is = 1, 4, 5, 8, 9, 11
           
           'String
           Case Is = 10, 12
                                
                If InStr(1, tdf.Fields(i).Name, "angelegt_durch") > 0 Then
                   If tdf.Fields(i).Size <> 100 Then
                      Debug.Print tdf.Fields(i).Name & " " & tdf.Fields(i).Size
                      End If
                   End If
                   
                If InStr(1, tdf.Fields(i).Name, "geändert_durch") > 0 Then
                   If tdf.Fields(i).Size <> 100 Then
                      Debug.Print tdf.Fields(i).Name & " " & tdf.Fields(i).Size
                      End If
                   End If
           
           'Undefiniert - Anhalten
           Case Else
                Stop
           
           End Select
           
           
    Next i
    
    
   
'Tabelle wieder löschen
Call TabelleLoeschen(neuerName)
    
    
    
Exit Sub
   
    
sprFehler:
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug, Ausgabe im Direktfenster
Debug.Print "Verbinden der Tabelle " & neuerName & " fehlgeschlagen!"


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Finanzübersichten_aller_Freizeiten
' Autor          : Stefan
' Datum          : 20.09.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Finanzübersichten_aller_Freizeiten()

Dim rst As DAO.Recordset


On Error GoTo sprFehler



Set rst = SPRecordset("Prod_Aufruf_Freizeiten", 1, 2)


With rst
     .MoveFirst
    
     Do Until .EOF
        If Berichterstellung(71, 2, 0, .Fields("FZ_ID").Value, "Finanzübersicht FZ Nr. " & .Fields("FZ_ID").Value, "Finanzübersicht", "") = False Then GoTo sprFehler
        If Berichterstellung(13, 2, 0, .Fields("FZ_ID").Value, "Teilnehmerliste Bezahldaten FZ Nr. " & .Fields("FZ_ID").Value, "Teilnehmerliste mit Bezahldaten", "Pers_Nachname, Pers_Vorname") = False Then Exit Sub
        .MoveNext
        Loop
     End With



Set rst = Nothing



On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Entwicklung_Modul", "Finanzübersichten_aller_Freizeiten", 0, Err.Description)
End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Finanzübersichten_aller_Freizeiten_Excel
' Autor          : Stefan
' Datum          : 24.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Finanzübersichten_aller_Freizeiten_Excel()

Dim i As Integer
Dim rst As DAO.Recordset
Dim rst1 As DAO.Recordset

Dim xlApp As Object
Dim xlWB As Object
Dim intExcelzähler As Integer

Dim xlApp1 As Object
Dim xlWB1 As Object
Dim intExcelzähler1 As Integer


intExcelzähler = 2
intExcelzähler1 = 2


On Error GoTo sprFehler


Set xlApp = CreateObject("Excel.Application")
xlApp.Workbooks.Add
Set xlWB = xlApp.ActiveWorkbook

Set xlApp1 = CreateObject("Excel.Application")
xlApp1.Workbooks.Add
Set xlWB1 = xlApp.ActiveWorkbook


Set rst = SPRecordset("Prod_Aufruf_Freizeiten", 1, 2)


With rst
     .MoveFirst
     
     Do Until .EOF
        If SPRecordsource("Prod_Aufruf_Freizeit_Finanzen_Eckdaten", "", .Fields("FZ_ID").Value) = "" Then GoTo sprFehler
        If SPRecordsource("Prod_Aufruf_Freizeit_Buchungsliste", "", .Fields("FZ_ID").Value) = "" Then GoTo sprFehler
        
        Set rst1 = CurrentDb.OpenRecordset("ptProd_Aufruf_Freizeit_Finanzen_Eckdaten", dbOpenDynaset)
        
        If Not rst1.EOF Then
           For i = 1 To rst1.Fields.count
               xlApp.Cells(intExcelzähler, i).Value = rst1.Fields(i - 1).Value
               Next i
           
           intExcelzähler = intExcelzähler + 1
           End If
        
        Set rst1 = Nothing
        
        
        Set rst1 = CurrentDb.OpenRecordset("ptProd_Aufruf_Freizeit_Buchungsliste", dbOpenDynaset)
        
        If Not rst1.EOF Then
           
           rst1.MoveFirst
           
           Do Until rst1.EOF
        
              For i = 1 To rst1.Fields.count
                  xlApp1.Cells(intExcelzähler1, i).Value = CVarNull(rst1.Fields(i - 1).Value)
                  Next i
                        
              intExcelzähler1 = intExcelzähler1 + 1
              
              rst1.MoveNext
              Loop
              
           End If
                       
                       
        Set rst1 = Nothing
        
        Debug.Print "FZ mit ID "; .Fields("FZ_ID").Value
        
        .MoveNext
        Loop
     End With



xlApp.visible = True
xlApp1.visible = True

xlApp.ActiveWorkbook.SaveAs TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & "Freizeitfinanzen Übersicht alle Freizeiten.xlsx"
xlApp1.ActiveWorkbook.SaveAs TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & "Freizeitfinanzen Übersicht Buchungen.xlsx"

Set rst = Nothing


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Entwicklung_Modul", "Finanzübersichten_aller_Freizeiten_Excel", 0, Err.Description)

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Umsätze_ergänzen
' Autor          : Stefan
' Datum          : 30.11.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Umsätze_ergänzen()

Dim intKontostand As Double

Dim rst As DAO.Recordset
Dim rFK As DAO.Recordset


On Error GoTo sprFehler


'Die Liste mit den Finanzkonten erstellen
If SPRecordsource("Prod_Aufruf_Umsätze", "_FK", 0, 0, 5) = "" Then GoTo sprFehler


Set rFK = CurrentDb.OpenRecordset("ptProd_Aufruf_Umsätze_FK", dbOpenDynaset)


If rFK.EOF Then
   Stop
   End If


rFK.MoveFirst


Do Until rFK.EOF
   
   If SPRecordsource("Prod_Aufruf_Umsätze", "_Temp", 0, 0, 6, Null, Null, Null, rFK.Fields("Ums_Kontonummer").Value) = "" Then GoTo sprFehler
   
   Set rst = CurrentDb.OpenRecordset("ptProd_Aufruf_Umsätze_Temp", dbOpenDynaset)
     
   With rst
      
        If .EOF Then GoTo sprEnde

        .MoveFirst
        
        'Startwert übernehmen
        intKontostand = .Fields("Ums_Kontostand_Vorher_Betrag").Value
        
        
        Do Until .EOF
           
'           Debug.Print .fields("Ums_ID").Value & vbTab & .fields("Ums_Kontostand_Vorher_Betrag").Value & vbTab & .fields("Ums_Betrag").Value & vbTab & _
'                       .fields("Ums_Kontostand_Nachher_Betrag").Value & vbTab & .fields("Ums_Kontostand_laufend").Value
           
           
'           'Debug-Stop - muss entfernt werden
'           If .fields("Ums_ID").Value = 1666 Then
'              Stop
'              End If
           
           
           'Es gibt einen Kontostand nachher
           If .Fields("Ums_Kontostand_Nachher_Betrag").Value > 0 And _
              (.Fields("Ums_Kontostand_laufend").Value = 0 Or (IsNull(.Fields("Ums_Kontostand_laufend").Value) = True)) Then
              
'              Debug.Print "Kontostand vorher (berechnet):" & vbTab & .fields("Ums_Kontostand_Nachher_Betrag").Value - .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand vorher (laufend):" & vbTab & intKontostand
'              Debug.Print "Betrag:" & vbTab & vbTab & .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand nachher:" & vbTab & vbTab & .fields("Ums_Kontostand_Nachher_Betrag").Value
              
              
              If .Fields("Ums_Kontostand_Nachher_Betrag").Value <> intKontostand + .Fields("Ums_Betrag").Value Then
                 Debug.Print "Fehler in Umsatz ID " & .Fields("Ums_ID").Value
                 Stop
                 End If
              
              'Code zuletzt geändert am: 31.01.2020
              If SPAktionsabfrage("Prod_Update_Umsatz", 1, .Fields("Ums_ID").Value, , , , , , , , , , , , , , , , , , , _
                                  .Fields("Ums_Kontostand_Nachher_Betrag").Value, SQLDatum(.Fields("Ums_Kontostand_Nachher_Datum").Value), , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprWeiter
                             
              intKontostand = .Fields("Ums_Kontostand_Nachher_Betrag").Value
              GoTo sprWeiter
              End If
              
              
           'Sonderform: es gibt einen Kontostand nachher und der ist 0
           If .Fields("Ums_Kontostand_Nachher_Betrag").Value = 0 And _
              intKontostand + .Fields("Ums_Betrag").Value = 0 And _
              (.Fields("Ums_Kontostand_laufend").Value = 0 Or (IsNull(.Fields("Ums_Kontostand_laufend").Value) = True)) Then
              
'              Debug.Print "Kontostand vorher (berechnet):" & vbTab & .fields("Ums_Kontostand_Nachher_Betrag").Value - .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand vorher (laufend):" & vbTab & intKontostand
'              Debug.Print "Betrag:" & vbTab & vbTab & .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand nachher:" & vbTab & vbTab & .fields("Ums_Kontostand_Nachher_Betrag").Value
              
              If .Fields("Ums_Kontostand_Nachher_Betrag").Value <> intKontostand + .Fields("Ums_Betrag").Value Then
                 Debug.Print "Fehler in Umsatz ID " & .Fields("Ums_ID").Value
                 Stop
                 End If
              
              'Code zuletzt geändert am: 31.01.2020
              If SPAktionsabfrage("Prod_Update_Umsatz", 1, .Fields("Ums_ID").Value, , , , , , , , , , , , , , , , , , , _
                                  .Fields("Ums_Kontostand_Nachher_Betrag").Value, SQLDatum(.Fields("Ums_Kontostand_Nachher_Datum").Value), , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprWeiter
                             
              intKontostand = .Fields("Ums_Kontostand_Nachher_Betrag").Value
              GoTo sprWeiter
              End If
              
              
              
              
           'Es gibt einen Kontostand vorher
           If .Fields("Ums_Kontostand_Vorher_Betrag").Value > 0 And _
              (.Fields("Ums_Kontostand_laufend").Value = 0 Or (IsNull(.Fields("Ums_Kontostand_laufend").Value) = True)) Then
              
'              Debug.Print "Kontostand vorher:" & vbTab & vbTab & vbTab & vbTab & .fields("Ums_Kontostand_Vorher_Betrag").Value
'              Debug.Print "Kontostand vorher (laufend):" & vbTab & intKontostand
'              Debug.Print "Betrag:" & vbTab & vbTab & vbTab & vbTab & vbTab & vbTab & vbTab & .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand nachher (berechnet):" & vbTab & .fields("Ums_Kontostand_Vorher_Betrag").Value + .fields("Ums_Betrag").Value
              
              If .Fields("Ums_Kontostand_Vorher_Betrag").Value <> intKontostand Then
                 Debug.Print "Fehler in Umsatz ID " & .Fields("Ums_ID").Value
                 Stop
                 End If
              
              'Code zuletzt geändert am: 31.01.2020
              If SPAktionsabfrage("Prod_Update_Umsatz", 1, .Fields("Ums_ID").Value, , , , , , , , , , , , , , , , , , , _
                                  .Fields("Ums_Kontostand_Vorher_Betrag").Value + .Fields("Ums_Betrag").Value, SQLDatum(.Fields("Ums_Kontostand_Vorher_Datum").Value), , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprWeiter
                             
              intKontostand = .Fields("Ums_Kontostand_Vorher_Betrag").Value + .Fields("Ums_Betrag").Value
              GoTo sprWeiter
              End If
              
            
            
           'Es gibt nur einen Zwischenstand
           If .Fields("Ums_Kontostand_laufend").Value = 0 Or (IsNull(.Fields("Ums_Kontostand_laufend").Value) = True) Then
                            
'              Debug.Print "Kontostand vorher (laufend):" & vbTab & intKontostand
'              Debug.Print "Betrag:" & vbTab & vbTab & vbTab & vbTab & vbTab & vbTab & vbTab & .fields("Ums_Betrag").Value
'              Debug.Print "Kontostand nachher (berechnet):" & vbTab & intKontostand + .fields("Ums_Betrag").Value
                            
                            
              'Code zuletzt geändert am: 31.01.2020
              If SPAktionsabfrage("Prod_Update_Umsatz", 1, .Fields("Ums_ID").Value, , , , , , , , , , , , , , , , , , , _
                                  intKontostand + .Fields("Ums_Betrag").Value, SQLDatum(.Fields("Ums_Kontostand_Vorher_Datum").Value), , TempVars("Benutzer_ID").Value) = 0 Then GoTo sprWeiter
                             
              intKontostand = intKontostand + .Fields("Ums_Betrag").Value
              GoTo sprWeiter
              End If
            
            
           'Falls schon ein laufender Kontostand eingetragen ist, dann Werte einfach übernehmen
           If .Fields("Ums_Kontostand_Nachher_Betrag").Value > 0 Then
              intKontostand = .Fields("Ums_Kontostand_Nachher_Betrag").Value
              GoTo sprWeiter
              End If
           
           If .Fields("Ums_Kontostand_Vorher_Betrag").Value > 0 Then
              intKontostand = .Fields("Ums_Kontostand_Vorher_Betrag").Value + .Fields("Ums_Betrag").Value
              GoTo sprWeiter
              End If
              
           If .Fields("Ums_Kontostand_laufend").Value > 0 Then
              intKontostand = .Fields("Ums_Kontostand_laufend").Value
              GoTo sprWeiter
              End If
           
           
           Stop
  
sprWeiter:
        
           .MoveNext
           Loop
        End With

   Set rst = Nothing
   rFK.MoveNext
   Loop


sprEnde:


Set rst = Nothing
Set rFK = Nothing


On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Entwicklung_Modul", "Umsätze_ergänzen", 0, Err.Description)

End Sub




Sub TN_in_MA_anderer_FZ_umtragen()

Const intFZ_ID_Quelle As Integer = 59
Const intFZ_ID_Ziel As Integer = 57
Dim intPersFZ_ID As Integer

Dim rstQuelle As DAO.Recordset


On Error GoTo sprFehler


'Die Datenquelle für die Teilnehmer der Quellfreizeit erstellen
If SPRecordsource("Prod_Aufruf_Freizeit_Teilnehmer", "_" & CStr(intFZ_ID_Quelle), intFZ_ID_Quelle) = "" Then GoTo sprFehler

'Die Datenquelle für die Mitarbeiter der Zielfreizeit erstellen
If SPRecordsource("Prod_Aufruf_Freizeit_Mitarbeiter", "_" & CStr(intFZ_ID_Ziel), intFZ_ID_Ziel) = "" Then GoTo sprFehler


'Jetzt den Recordset mit den Teilnehmerdaten laden
Set rstQuelle = CurrentDb.OpenRecordset("SELECT * FROM ptProd_Aufruf_Freizeit_Teilnehmer" & "_" & CStr(intFZ_ID_Quelle) & " WHERE StorniertOderAbgesagt=0 AND PersFZ_Warteliste=0", dbOpenDynaset)


With rstQuelle
     
     If .EOF Then GoTo sprFehler
     .MoveFirst
     
     Do Until .EOF
        
        intPersFZ_ID = 0
        
        If DCount("PersFZ_ID", "ptProd_Aufruf_Freizeit_Mitarbeiter" & "_" & CStr(intFZ_ID_Ziel), "Pers_ID=" & .Fields("Pers_ID").Value) = 0 Then
           
           
           'Da offensichtlich noch keine Verknüpfung besteht - diese jetzt erstellen - zuletzt geändert am: 14.10.2020
           intPersFZ_ID = SPAktionsabfrage("Prod_Insert_PersFZ", 1, .Fields("Pers_ID").Value, intFZ_ID_Ziel, 300, _
                                           0, 0, 0, 0, 0, , 0, 0, , , , 0, , 0, 0, , Format(Date, "YYYYMMDD"), Format(Time, "HH:MM:SS"), , , , 0, , _
                                            0, , , 0, , , , 0, , , , , , , , , , 0, TempVars("Benutzer_ID").Value, 0)
           
             
           'Prüfen, ob die Anmeldung korrekt eingetragen wurde
           If intPersFZ_ID = 0 Then GoTo sprFehler

           '(((Logfile-Eintrag bzgl. des Datenimports erstellen und Erfolgsmeldung ausgeben einfügen)))
           If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Freizeitanmeldung automatisch erzeugt", 0, _
                               "Umschreibung TN Quellfreizeit " & intFZ_ID_Quelle & " zu MA Zielfreizeit " & intFZ_ID_Ziel, TempVars("Benutzer_ID").Value, 1) = 0 Then
              Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 2, True, False)
              End If
           
           
           End If
        
        .MoveNext
        Loop
     
     .Close
     End With


Set rstQuelle = Nothing



On Error GoTo 0
Exit Sub



sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Entwicklung_Modul", "TN_in_MA_anderer_FZ_umtragen", 0, Err.Description)

End Sub



Public Sub TabelleLoeschen(tblName As String)

'Bewusst ohne Fehlermeldung: Tabelle ist evtl. nicht vorhanden
On Error Resume Next

CurrentDb.TableDefs.Delete tblName

End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : String_zu_Textdatei
' Autor           : Stefan
' Datum           : 31.10.2019
' Letzte Änderung : 31.10.2019
' Beschreibung    : Schreibt einen String in eine Textdatei
'------------------------------------------------------------------------------------------
'
Sub String_zu_Textdatei(strEingabe As String)

On Error GoTo sprFehler

Dim fso As FileSystemObject
Dim tsAusgabe As TextStream



Set fso = CreateObject("Scripting.FileSystemObject")
Set tsAusgabe = fso.OpenTextFile(Environ("USERPROFILE") & "\Desktop\Ausgabe.txt", ForWriting, True, TristateTrue)


tsAusgabe.Write strEingabe
tsAusgabe.Close



Set tsAusgabe = Nothing
Set fso = Nothing





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Entwicklung_Modul", "String_zu_Textdatei", 0, Err.Description)


End Sub







Function ExistiertTabelle(strTableName As String) As Boolean
On Error GoTo sprFehler


If DCount("*", "MSysObjects", "Name='" & strTableName & "'") > 0 Then
   ExistiertTabelle = True
   Else
   ExistiertTabelle = False
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
ExistiertTabelle = False
Call Fehler("Entwicklung_Modul", "ExistiertTabelle")

End Function



Sub Vornamen_in_Zentraldatei()
On Error GoTo sprFehler


Dim rst As DAO.Recordset


Set rst = CurrentDb.OpenRecordset("Import_Vornamen", dbOpenDynaset)


With rst
     .MoveFirst
     
     Do Until .EOF
         
        If SPAktionsabfrage("Prod_Insert_Vorname", 1, .Fields("Vorname").Value, .Fields("Geschlecht").Value) = 0 Then
           Stop
           End If
         
        .MoveNext
        Loop
     
     End With




Set rst = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Vornamen_in_Zentraldatei")

End Sub








Sub Modul_Entwicklung_löschen()


Dim vbCom As Object


Set vbCom = Application.VBE.ActiveVBProject.VBComponents

vbCom.Remove VBComponent:=vbCom.Item("Entwicklung_Modul")


End Sub


Sub Modul_Berichtsvorlagen_löschen()
On Error GoTo sprFehler


Dim oBericht As Report


For Each oBericht In Access.Application.Reports
    DoCmd.DeleteObject acReport, oBericht.Name
    Next oBericht

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Modul_Berichtsvorlagen_löschen")

End Sub




Sub VER_bei_PLZ_ergänzen()
On Error GoTo sprFehler


Dim rst As DAO.Recordset


'Set rst = CurrentDb.OpenRecordset("SELECT * FROM PLZVorwahl WHERE VER_ID IS NULL AND PLZ_Kreis_Schlüssel IS NOT NULL", dbOpenDynaset)

Set rst = CurrentDb.OpenRecordset("SELECT * FROM PLZVorwahl WHERE VER_ID IS NULL AND PLZ_Bezirk_Schlüssel IS NOT NULL", dbOpenDynaset)



With rst
     .MoveFirst
     
     Do Until .EOF
        
        Debug.Print .Fields(0).Value
        
        If DCount("VER_ID", "PLZVorwahl", "VER_ID IS NOT NULL AND PLZ_Bezirk_Schlüssel='" & .Fields("PLZ_Bezirk_Schlüssel").Value & "'") > 0 Then
           .Edit
           .Fields("VER_ID").Value = DLookup("VER_ID", "PLZVorwahl", "VER_ID IS NOT NULL AND PLZ_Bezirk_Schlüssel='" & .Fields("PLZ_Bezirk_Schlüssel").Value & "'")
           .Update
           End If
        
        .MoveNext
        
        Loop
        
     End With



Set rst = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "VER_bei_PLZ_ergänzen")

End Sub








Sub Adressen_ergänzen()

On Error GoTo sprFehler

Dim rst As DAO.Recordset


Set rst = SPRecordset("Prod_Aufruf_Adressen", 1, 1)


With rst
     
     If .EOF Then Stop
     
     .MoveFirst

     Do Until .EOF
        If SPAktionsabfrage("Prod_Update_Adresse", 1, .Fields("Adr_ID").Value, , , , , CNullString(.Fields("Adr_PLZ").Value), , , _
                            , , , , , , , , , , , , .Fields("Adr_geändert_durch").Value, 1) = 0 Then GoTo sprWeiter
        
sprWeiter:
        .MoveNext
        Loop
     
     .Close
     End With



Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Entwicklung_Modul", "Adressen_ergänzen", 0, Err.Description)


End Sub





'------------------------------------------------------------------------------------------
' Prozedur        : Gemeindemitarbeiter_umschreiben
' Autor           : Stefan
' Datum           : 07.10.2020
' Letzte Änderung : 07.10.2020
' Beschreibung    : Schreibt die Gemeindemitarbeit in das neue variable Format um
'------------------------------------------------------------------------------------------
'
Sub Gemeindemitarbeiter_umschreiben()


On Error GoTo sprFehler

Dim intPGMA_Art As LongPtr



Dim rst As DAO.Recordset


Set rst = SPRecordset("Prod_Aufruf_PersGmd_umschreiben", 1, 1)


With rst
     
     If .EOF Then Stop
     
     .MoveFirst

     Do Until .EOF
        Debug.Print "Bearbeite PersGmd_ID " & .Fields("PersGmd_ID").Value & " // Gmd_ID: " & .Fields("Gmd_ID").Value & " // Pers_ID: " & .Fields("Pers_ID").Value
        
        'Die Variable für die Art der Mitarbeit definieren
        If .Fields("PersGmd_Hauptamtlicher").Value = 0 Then
           intPGMA_Art = 10
           Else
           intPGMA_Art = 20
           End If
        
        
        
        
        If .Fields("PersGmd_Kinderarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10100, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        If .Fields("PersGmd_Jungschararbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10200, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        If .Fields("PersGmd_Teenagerarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10300, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        If .Fields("PersGmd_Jugendarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10400, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        If .Fields("PersGmd_KJE").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10500, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Gemeindeunterricht").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10600, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Pfadfinderarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        10700, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        
        
        If .Fields("PersGmd_Frauenarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        20100, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Männerarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        20200, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Seniorenarbeit").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        20300, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        
        
        If .Fields("PersGmd_Pastor").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30100, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Diakon").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30200, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Gemeindeleiter").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30300, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Ältester").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30400, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Vorstandsmitglied").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30500, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Mitarbeiterpflege").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30600, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
        
        If .Fields("PersGmd_Seelsorge").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        30700, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
        
        
        If .Fields("PersGmd_Kassierer").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40100, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
        If .Fields("PersGmd_Hausmeister").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40200, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
        If .Fields("PersGmd_Technik").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40300, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
        If .Fields("PersGmd_Webmaster").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40400, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
           
        If .Fields("PersGmd_Gemeindebrief").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40500, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
           
        If .Fields("PersGmd_Sonntagsbrief").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        40600, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
           
           
           
        If .Fields("PersGmd_Musik").Value = -1 Then
           If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                        50100, Null, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
           End If
           
           
           
        If Leer(.Fields("PersGmd_Sonstige_Aufgabe").Value) = False Then
           
           If Len(.Fields("PersGmd_Sonstige_Aufgabe").Value) > 5 Then
              If PGMA_prüfen_und_schreiben(.Fields("PersGmd_ID").Value, .Fields("Gmd_ID").Value, intPGMA_Art, _
                                           99999, .Fields("PersGmd_Sonstige_Aufgabe").Value, .Fields("PersGmd_inaktuell").Value) = 0 Then Stop
              End If
           End If
           
        
        
        .MoveNext
        Loop
     
     .Close
     End With



Set rst = Nothing



    


On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Entwicklung_Modul", "Gemeindemitarbeiter_umschreiben", 0, Err.Description)


End Sub



Function PGMA_prüfen_und_schreiben(intPersGmd_ID As LongPtr, intGmd_ID As LongPtr, intPGMA_Art As LongPtr, intPGMA_Funktion As LongPtr, _
                                   strPGMA_Funktion_Freitext As Variant, intInaktuell As Integer) As LongPtr


On Error GoTo sprFehler


Dim intPGMA_ID As LongPtr



'Zuerst prüfen, ob ggf. schon ein identischer Satz vorliegt
intPGMA_ID = SPLookup("PGMA_ID", "PersGmd_Mitarbeiter", "PersGmd_ID=" & intPersGmd_ID & " AND PGMA_Funktion=" & intPGMA_Funktion)

If intPGMA_ID > 0 Then
   Stop
   GoTo sprEnde
   End If
        
        
        
intPGMA_ID = SPAktionsabfrage("Prod_Insert_PersGmd_Mitarbeiter", 1, intPersGmd_ID, intPGMA_Art, intPGMA_Funktion, strPGMA_Funktion_Freitext, Null, Null, _
                              intInaktuell, TempVars("Benutzer_ID").Value, 1)
        
        
        
sprEnde:

PGMA_prüfen_und_schreiben = intPGMA_ID


    


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Entwicklung_Modul", "PGMA_prüfen_und_schreiben", 0, Err.Description)


End Function






'------------------------------------------------------------------------------------------
' Prozedur        : Alle_Module_in_Textdateien_exportieren
' Autor           : Stefan
' Datum           : 23.12.2019
' Letzte Änderung : 23.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Private Sub Alle_Module_in_Textdateien_exportieren()


Dim myProject As VBProject
Dim myComponent As VBComponent
Dim strFile() As String
Dim strOrdner As String
Dim strProj As String
Dim strMSG As String


' Ordner auswählen
strOrdner = "C:\Munus\Entwicklung\VBA"

' Alle Projekte durchlaufen
For Each myProject In VBE.VBProjects
    
    ' Nur ungeschützte berücksichtigen
    If myProject.Protection = vbext_pp_none Then
  
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
On Error Resume Next
  
      If myProject.VBComponents.count > 1 Then
    
    
        ' Alle Module durchlaufen
        strProj = ""
    
        For Each myComponent In myProject.VBComponents
        
            With myComponent
                 strProj = strProj & .Name & vbCr
        
                 ' Modul-Typ ermitteln und mit richtiger Endung exportieren
                 Select Case .type
            
                        Case Is = vbext_ct_StdModule
                             .Export strOrdner & "\" & .Name & ".bas"
               
                        Case Is = vbext_ct_ClassModule
                             .Export strOrdner & "\" & .Name & ".cls"
                        
                        Case Is = vbext_ct_MSForm
                             .Export strOrdner & "\" & .Name & ".frm"
                        
                        Case Is = vbext_ct_Document
                             .Export strOrdner & "\" & .Name & ".cls"
                        
                        Case Else
                             Stop
                        
                        End Select
               
                 End With

            Next myComponent
    
    
        strMSG = strMSG & strOrdner & ":" & vbCrLf & strProj & vbCrLf
        End If

      End If
    
    Next myProject



Call Erfolgsmeldung(2, "Es wurden alle Module exportiert.", 0, True, False)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Schriftarten_auflisten
' Beschreibung   : Listet alle Schriftarten auf, die in Formularen und Berichten verwendet
'                  werden, mit Anzahl und Beispielobjekt. Schriftarten, die nicht zu den
'                  Standardschriften von Windows und Office gehören, werden markiert.
'                  Aufruf im Direktfenster:  Schriftarten_auflisten
'---------------------------------------------------------------------------------------
'
Public Sub Schriftarten_auflisten()
On Error GoTo sprFehler


Const STANDARD As String = "|Arial|Arial Black|Arial Narrow|Bahnschrift|Calibri|Calibri Light|Cambria|Candara|" & _
                           "Comic Sans MS|Consolas|Constantia|Corbel|Courier New|Franklin Gothic Medium|Gabriola|" & _
                           "Georgia|Impact|Lucida Console|Lucida Sans Unicode|Microsoft Sans Serif|MS Sans Serif|" & _
                           "Palatino Linotype|Segoe Print|Segoe Script|Segoe UI|Segoe UI Light|Segoe UI Semibold|" & _
                           "Segoe UI Symbol|Sylfaen|Symbol|Tahoma|Times New Roman|Trebuchet MS|Verdana|Webdings|" & _
                           "Wingdings|Wingdings 2|Wingdings 3|"
Const MITGELIEFERT As String = "|Libre Barcode 39|"

Dim dic As Object
Dim obj As AccessObject
Dim strSchrift As Variant
Dim strHinweis As String

Set dic = CreateObject("Scripting.Dictionary")

For Each obj In CurrentProject.AllForms
    If Not obj.IsLoaded Then
       DoCmd.OpenForm obj.Name, acDesign, , , , acHidden
       Call Schriftarten_sammeln(Forms(obj.Name).Controls, "Formular " & obj.Name, dic)
       DoCmd.Close acForm, obj.Name, acSaveNo
       End If
Next obj

For Each obj In CurrentProject.AllReports
    If Not obj.IsLoaded Then
       DoCmd.OpenReport obj.Name, acViewDesign, , , acHidden
       Call Schriftarten_sammeln(Reports(obj.Name).Controls, "Bericht " & obj.Name, dic)
       DoCmd.Close acReport, obj.Name, acSaveNo
       End If
Next obj

Debug.Print "Schriftart"; Tab(32); "Anzahl"; Tab(42); "Hinweis / Beispiel"
For Each strSchrift In dic.Keys
    If InStr(1, STANDARD, "|" & strSchrift & "|", vbTextCompare) > 0 Then
       strHinweis = ""
       ElseIf InStr(1, MITGELIEFERT, "|" & strSchrift & "|", vbTextCompare) > 0 Then
       strHinweis = "mitgeliefert (docs/schriften) - "
       Else
       strHinweis = "NICHT STANDARD - "
       End If
    Debug.Print strSchrift; Tab(32); dic(strSchrift)(0); Tab(42); strHinweis & dic(strSchrift)(1)
Next strSchrift

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Entwicklung_Modul", "Schriftarten_auflisten")

End Sub


'Schriftarten der Steuerelemente zählen; Steuerelemente ohne Schrift werden übersprungen
Private Sub Schriftarten_sammeln(ctls As Controls, ByVal strObjekt As String, dic As Object)

Dim ctl As Control
Dim strSchrift As String

For Each ctl In ctls
    strSchrift = ""
'Bewusst ohne Fehlermeldung: Entwicklerwerkzeug
    On Error Resume Next
    strSchrift = ctl.FontName
    On Error GoTo 0
    If strSchrift <> "" Then
       If dic.Exists(strSchrift) Then
          dic(strSchrift) = Array(dic(strSchrift)(0) + 1, dic(strSchrift)(1))
          Else
          dic.Add strSchrift, Array(1, strObjekt & " / " & ctl.Name)
          End If
       End If
Next ctl

End Sub
