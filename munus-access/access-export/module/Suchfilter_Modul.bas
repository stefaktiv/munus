Option Compare Database

Option Explicit




'*********************************************************************
'***   A.  Routine zum Zusammensetzen des allgemeinen Suchfilters  ***
'*********************************************************************

Public Sub Funktion_Filter_zusammensetzen()
On Error GoTo sprFehler


Dim i As Integer


'SQL-Commands ergänzen
For i = 1 To 25
    
    'Prüfen, ob die Variable leer ist - falls nicht, dann Suchstring mit der entsprechenden Funktion generieren
    If Leer(varSuchFilter(i, 0)) = False Then
       varSuchFilter(i, 3) = Suchstring(varSuchFilter(i, 0), varSuchFilter(i, 1)) 'Suchinhalt / Datenbankfeld
       End If
    
    Next i



'Filter zusammenstellen
For i = 1 To 25
    
    'Prüfen, ob leer oder ohne Inhalt - falls nicht zutreffend, Filter zusammenstellen
    If IsNull(varSuchFilter(i, 0)) = False And IsEmpty(varSuchFilter(i, 0)) = False And varSuchFilter(i, 0) <> "" Then
       If IsEmpty(varSuchFilter(0, 1)) Then
          varSuchFilter(0, 1) = varSuchFilter(i, 3)
          Else
          varSuchFilter(0, 1) = varSuchFilter(0, 1) & " AND " & varSuchFilter(i, 3)
          End If
                  
       If IsEmpty(varSuchFilter(0, 2)) Then
          varSuchFilter(0, 2) = varSuchFilter(i, 3)
          Else
          varSuchFilter(0, 2) = varSuchFilter(0, 2) & " OR " & varSuchFilter(i, 3)
          End If
                     
       End If
    
    Next i

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Suchfilter_Modul", "Funktion_Filter_zusammensetzen")

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Leer
' Autor          : Stefan
' Datum          : 26.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Leer(Optional varPrüfvariable As Variant) As Boolean

On Error GoTo sprFehler


If IsMissing(varPrüfvariable) Then GoTo sprFehler
If IsNull(varPrüfvariable) Then GoTo sprFehler
If varPrüfvariable = "" Then GoTo sprFehler


Leer = False

Exit Function


sprFehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "leer"
Leer = True

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : LeerOder0
' Autor           : Stefan
' Datum           : 14.02.2020
' Letzte Änderung : 14.02.2020
' Beschreibung    : Prüft, ob ein Inhalt leer oder eine 0 ist
'------------------------------------------------------------------------------------------
'
Public Function LeerOder0(Optional varPrüfvariable As Variant) As Boolean

On Error GoTo sprFehler

If Leer(varPrüfvariable) = True Then GoTo sprFehler
If varPrüfvariable = 0 Then GoTo sprFehler


LeerOder0 = False

Exit Function


sprFehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "leer"
LeerOder0 = True

End Function




'*****************************************************
'***   D.  Routine zur Erzeugung des Suchstrings   ***
'*****************************************************

Public Function Suchstring(varSuchinhalt As Variant, varDatenbankfeld As Variant) As Variant

Dim varDatenbankfeldTemp As Variant
Dim varSuchstringTemp As Variant

On Error GoTo sprFehler


'Die Datenbankvariable übergeben
varDatenbankfeldTemp = varDatenbankfeld


'Prüfen, ob ein Platzhalter verwendet wurde
If InStr(1, varSuchinhalt, "%") <> 0 Or InStr(1, varSuchinhalt, "*") <> 0 Then
         
   'Am Ende steht gleich das Istgleichzeichen (z.B. bei Datentyp Zahl oder Bool)
   If Mid$(varDatenbankfeld, Len(varDatenbankfeld), 1) = "=" Then
      varDatenbankfeldTemp = Mid$(varDatenbankfeld, 1, Len(varDatenbankfeld) - 1) & " LIKE "
      End If
             
   'Das Istgleichzeichen steht an vorletzter Stelle (z.B. bei Datentyp String)
   If Mid$(varDatenbankfeld, Len(varDatenbankfeld) - 1, 1) = "=" Then
      varDatenbankfeldTemp = Mid$(varDatenbankfeld, 1, Len(varDatenbankfeld) - 2) & " LIKE '"
      End If
          
   'Jetzt Sternchen in Prozentzeichen umwandeln
   varSuchinhalt = Replace(varSuchinhalt, "*", "%", 1)
          
   End If
       
       
'Prüfen, ob es sich um einen Wert von Typ Boolean handelt
If varSuchinhalt = -1 Then varSuchinhalt = "True"
   
              
'Jetzt den Suchstring zusammensetzen
varSuchstringTemp = varDatenbankfeldTemp & varSuchinhalt
       

'Soweit es sich um ein Datenbankfeld des Typs String etc. handelt, hinten noch ein Hochkomma einfügen
If Mid$(varDatenbankfeld, Len(varDatenbankfeld), 1) = "'" Then
   varSuchstringTemp = varSuchstringTemp & "'"
   End If




sprWeiter:
Suchstring = varSuchstringTemp



Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Suchfilter_Modul", "Suchstring")
Suchstring = False


End Function