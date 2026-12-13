Option Compare Database
Option Explicit



'------------------------------------------------------------------------------------------
' Prozedur        : Katalogwerte_online_stellen
' Autor           : Stefan
' Datum           : 16.05.2019
' Letzte Änderung : 05.11.2019
' Beschreibung    : Stellt die Katalogwerte online zur Verfügung
'------------------------------------------------------------------------------------------
'
Public Sub Katalogwerte_online_stellen()

On Error GoTo sprFehler

Dim intAnzahl As Integer
Dim strParameter As String
Dim rst As DAO.Recordset




'Sicherheitsfrage vor dem Start
Select Case Meldung("Sollen wirklich alle Katalogwerte in die Onlinekomponente übertragen werden?" & vbCrLf & vbCrLf & _
                   "Hinweis: Die vorherigen Werte werden damit überschrieben. Dies kann zu Fehlfunktionen führen, wenn nicht mehr vorhandene Katalogwerte noch für gespeicherte Freizeiten / Anmeldungen benötigt werden!", vbQuestion + vbYesNo, "Sicherheitsfrage vor Durchführung")
                   
       Case vbNo
            Exit Sub
            
       End Select



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Sub
   End If



'Zuerst die alten Katalogwerte löschen
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

      
'Jetzt über die Schnittstelle durchführen - Rückmeldung bei Fehler geben
If Onlineschnittstelle("katalogwerte_delete.php", 1, strParameter, "Katalogwerte") < 0 Then
   Call Erfolgsmeldung(2, "Fehler Löschen der Katalogwerte: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
   GoTo sprFehler
   Else
   Call Erfolgsmeldung(2, "Die alten Katalogwerte wurde erfolgreich aus der Onlinedatenbank gelöscht!", 0, True, False)
   End If




'Alle Katalogwerte laden
Set rst = SPRecordset("Prod_Aufruf_Katalogwerte", 1, 3, Null)

With rst

     If .EOF Then GoTo sprFehler
               
     .MoveFirst
               
     Do Until .EOF
        
        'Parameter zusammenstellen
        strParameter = vbNullString
        strParameter = strParameter & "VER_ID=" & TempVars("VER_ID").Value & "&"
        strParameter = strParameter & "Kat_ID=" & .Fields("Kat_ID").Value & "&"
        strParameter = strParameter & "Kat_Schluessel=" & .Fields("Kat_Schlüssel").Value & "&"
        strParameter = strParameter & "Kat_Wert=" & .Fields("Kat_Wert").Value & "&"
        strParameter = strParameter & "Kat_Kuerzel=" & URLEncode(CNullString(.Fields("Kat_Kürzel").Value), False, False, False, 1) & "&"
        strParameter = strParameter & "Kat_Klartext=" & URLEncode(CNullString(.Fields("Kat_Klartext").Value), False, False, False, 1) & "&"
        strParameter = strParameter & "Kat_nicht_loeschbar=" & CIntNull(.Fields("Kat_nicht_löschbar").Value) & "&"
        strParameter = strParameter & "Kat_inaktuell=" & CIntNull(.Fields("Kat_inaktuell").Value) & "&"
        strParameter = strParameter & "Benutzer_ID=" & TempVars("Benutzer_ID").Value & "&"
                  
        'Zeitangabe hinzufügen, um den Internetcache zu umgehen
        strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

        'Leerzeichen bereinigen
        strParameter = Replace(strParameter, " ", "%20")

        
        'Jetzt über die Schnittstelle durchführen - Rückmeldung bei Fehler geben
        If Onlineschnittstelle("katalogwerte_insert.php", 1, strParameter, "Katalogwerte") < 0 Then
           Call Erfolgsmeldung(2, "Fehler beim Onlinestellen der Katalogwerte: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
           GoTo sprFehler
           Else
           intAnzahl = intAnzahl + 1
           End If
                  
        .MoveNext
        Loop
        
          
     .Close

     End With


Set rst = Nothing


If intAnzahl > 0 Then
   Call Erfolgsmeldung(2, "Es wurden " & intAnzahl & " Katalogwerte erfolgreich in die Onlinedatenbank eingetragen!", 0, True, False)
   End If



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Katalogwerte_Modul", "Katalogwerte_online_stellen", 0, Err.Description)


End Sub