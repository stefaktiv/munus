Option Compare Database
Option Explicit




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Druckmenü
' Autor          : Stefan
' Datum          : 04.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Druckmenü()

On Error GoTo sprFehler

   
'Datengrundlage für die Auswahl erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_36") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_36", 1, 36) = "" Then GoTo sprFehler
   End If


'Jetzt das Druckmenü öffnen
DoCmd.OpenForm "Druckmenü", acNormal, , , acFormEdit, acWindowNormal


'Jetzt noch die kleinste Funktion für das Dropdownfeld setzen
Forms("Druckmenü").PGMA_Funktion.Value = DMin("Kat_Wert", "ptProd_Aufruf_Katalogwerte_36")



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Druckfunktionen", "Aufruf_Druckmenü", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Adressaufkleber_Ausdruck
' Autor          : Stefan
' Datum          : 30.10.2017
' Beschreibung   : Erstellt aus einer Datenquelle Adressaufkleber
'---------------------------------------------------------------------------------------
'
Public Function Adressaufkleber_Ausdruck(strDatenquelle As String, intBericht As Integer) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset


'Rückfrage zur Sicherheit
Select Case Meldung("Achtung - der Druckvorgang kann nach dem Start nur direkt am Drucker gestoppt werden!" & vbCrLf & vbCrLf & _
                   "Sollen die Adressaufkleber jetzt auf dem Etikettendrucker ausgedruckt werden?", vbQuestion + vbYesNo, _
                   "Sicherheitsfrage vor Druckstart")
       Case vbNo
            Adressaufkleber_Ausdruck = True
            Exit Function
            
       End Select



Set rst = CurrentDb.OpenRecordset(strDatenquelle, dbOpenDynaset)


With rst
     
     If .EOF Then GoTo sprEnde
     
     .MoveFirst
          
     Select Case intBericht
     
            Case Is = 102
            
                 Do Until .EOF
                   If Berichterstellung(intBericht, 1, 0, .Fields("Gmd_ID").Value, "Adressaufkleber " & .Fields("Gmd_Name").Value & " in " & .Fields("Gmd_Ort").Value, "Adressaufkleber", "") = False Then GoTo sprEnde
                   .MoveNext
                   Loop
            
            
            Case Is = 303
             
                 Do Until .EOF
                   If Berichterstellung(intBericht, 1, 0, .Fields("Pers_ID").Value, "Adressaufkleber von " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, "Adressaufkleber", "") = False Then GoTo sprEnde
                   .MoveNext
                   Loop
                   
            End Select
    
     .Close
     
     End With




sprEnde:
Set rst = Nothing

Adressaufkleber_Ausdruck = True


On Error GoTo 0
Exit Function

sprFehler:


Adressaufkleber_Ausdruck = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
   
Call Fehler("Druckfunktionen", "Adressaufkleber_Ausdruck", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Briefkuvert_Ausdruck
' Autor          : Stefan
' Datum          : 30.10.2017
' Beschreibung   : Erstellt aus einer Datenquelle Briefkuverts
'---------------------------------------------------------------------------------------
'
Public Function Briefkuvert_Ausdruck(strDatenquelle As String) As Boolean

On Error GoTo sprFehler

Dim rst As DAO.Recordset


'Rückfrage zur Sicherheit
Select Case Meldung("Achtung - der Druckvorgang kann nach dem Start nur direkt am Drucker gestoppt werden!" & vbCrLf & vbCrLf & _
                   "Sollen die Briefkuverts jetzt auf dem Standarddrucker ausgedruckt werden?", vbQuestion + vbYesNo, _
                   "Sicherheitsfrage vor Druckstart")
       Case vbNo
            Briefkuvert_Ausdruck = True
            Exit Function
            
       End Select



Set rst = CurrentDb.OpenRecordset(strDatenquelle, dbOpenDynaset)


With rst
     
     If .EOF Then GoTo sprEnde
     
     .MoveFirst
          
     Do Until .EOF
        If Berichterstellung(305, 1, 0, .Fields("Pers_ID").Value, "Adresskuvert von " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, "Adresskuvert", "") = False Then GoTo sprEnde
        .MoveNext
        Loop
     
     End With



sprEnde:
Set rst = Nothing

Briefkuvert_Ausdruck = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Briefkuvert_Ausdruck = False
   
Call Fehler("Druckfunktionen", "Briefkuvert_Ausdruck", 0, Err.Description)


End Function