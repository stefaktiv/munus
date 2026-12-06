Option Compare Database






'---------------------------------------------------------------------------------------
' Prozedur        : Outlook_Kontakte_Geschlecht_ergänzen
' Autor           : Stefan
' Datum           : 23.03.2023
' Letzte Änderung : 23.03.2023
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Sub Outlook_Kontakte_Geschlecht_ergänzen()

On Error GoTo sprFehler


Dim rst As ADODB.Recordset

Dim strWhere As String
Dim strSuchstring As String

Dim intLänge As Integer
Dim i As Integer


On Error GoTo sprFehler


Dim strDateiname As String
Dim intErfolgsmeldung As Integer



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


   
Call Fehler("Excelimport_Geschlecht", "Outlook_Kontakte_Geschlecht_ergänzen", 0, Err.Description)


End Sub