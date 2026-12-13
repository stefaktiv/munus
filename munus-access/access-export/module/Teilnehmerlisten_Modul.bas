Option Compare Database
Option Explicit


'------------------------------------------------------------------------------------------
' Prozedur        : Listen_an_FZ_Leiter_via_Email
' Autor           : Stefan
' Datum           : 08.05.2015
' Letzte Änderung : 16.04.2020
' Beschreibung    : Verschickt Teilnehmer-, Mitarbeiter oder sonstige Listen an den Freizeitleiter
'------------------------------------------------------------------------------------------
'
Sub Listen_an_FZ_Leiter_via_Email(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, intFZ_ID As Long)

On Error GoTo sprFehler

Dim bMailAnzeigen As Boolean
Dim bMailSenden As Boolean

Dim rst As DAO.Recordset
Dim rst_Mail As DAO.Recordset




'Entsprechend der Ausgabeart Versandmodus einstellen
Select Case intAusgabeart

       'Standardausgabe als PDF
       Case 5 To 8
            bMailAnzeigen = False
            bMailSenden = True
  
       Case Is = 9
            bMailAnzeigen = True
            bMailSenden = False
         
       Case Else
            GoTo sprFehler
         
       End Select




'Den Recordset mit den Freizeitleitern öffnen
Set rst = SPRecordset("Prod_Aufruf_Freizeitleiter", 1, intFZ_ID, 1)


'Alle Freizeitleiter durchlaufen
With rst
     
     If .EOF Then GoTo sprFehler
     
     .MoveFirst

     Do Until .EOF
         
        Set rst_Mail = SPRecordset("Prod_Aufruf_Mailtext", 1, .Fields("PersFZ_ID").Value, intBericht, "", "", "", "", "", TempVars("Benutzer_ID").Value)
         
        'Prüfen, ob ein Empfänger vorhanden ist - falls nicht, aussteigen
        If IsNull(rst_Mail.Fields("Empfänger").Value) = True Then GoTo sprWeiter
        
        'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, weiter mit dem nächsten Freizeitleiter
        If IsNull(rst_Mail.Fields("Mailtext").Value) Then
           Call Erfolgsmeldung(intErfolgsmeldung, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
           GoTo sprWeiter
           End If


        'Jetzt die E-Mail direkt verschicken - zuletzt geändert am: 04.03.2020
        If Funktion_Mailversand(rst_Mail.Fields("Empfänger").Value, rst_Mail.Fields("EmpfängerCC").Value, vbNullString, rst_Mail.Fields("Betreff").Value, _
                                rst_Mail.Fields("Mailtext").Value, bMailAnzeigen, bMailSenden, intErfolgsmeldung, rst_Mail.Fields("Bestätigungsart").Value, 1, False, False) = False Then
                                Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Emailversand!", 2, True, False, vbExclamation, "Fehler beim E-Mailversand")
                                End If

sprWeiter:
        
        Set rst_Mail = Nothing
         
        .MoveNext
        Loop
        
     End With




Erase strEmailanhang
Set rst = Nothing

On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Erase strEmailanhang
Set rst = Nothing
      
Call Fehler("Teilnehmerlisten_Modul", "Listen_an_FZ_Leiter_via_Email", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Teilnehmerliste_Gruppe_via_Email
' Autor          : Stefan
' Datum          : 24.04.2015
' Beschreibung   : Verschickt eine Teilnehmerliste an den jeweiligen Gruppenleiter
'---------------------------------------------------------------------------------------
'

Sub Funktion_Teilnehmerliste_Gruppe_via_Email(intBericht As Integer, intErfolgsmeldung As Integer, intID As Integer, strAnlage As String)


Dim rst As DAO.Recordset



'Mailtext holen
On Error GoTo sprFehler


Set rst = SPRecordset("Prod_Aufruf_Mailtext", 1, intID, intBericht, "", "", "", "", strAnlage, TempVars("Benutzer_ID").Value)


With rst

     'Auf Treffer prüfen
     If .EOF Then GoTo sprFehler

     'Prüfen, ob ein Empfänger vorhanden ist
     If IsNull(.Fields("Empfänger").Value) Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Empfänger hat keine gültige E-Mailadresse", 2, True, False, vbExclamation, "Fehlende E-Mailadresse")
        GoTo sprFehlerOhneMeldung
        End If


     'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Mailtext").Value) Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
        GoTo sprFehlerOhneMeldung
        End If


     'Jetzt das Mail versenden - zuletzt geändert am: 04.03.2020
     If Funktion_Mailversand(.Fields("Empfänger").Value, .Fields("EmpfängerCC").Value, vbNullString, .Fields("Betreff").Value, _
                             .Fields("Mailtext").Value, False, True, intErfolgsmeldung, .Fields("Bestätigungsart").Value) = False Then GoTo sprFehlerOhneMeldung
    
         
     End With
     
    
     

sprFehlerOhneMeldung:



Set rst = Nothing


On Error GoTo 0
Exit Sub



sprFehler:

Set rst = Nothing

Call Fehler("Teilnehmerlisten_Modul", "Funktion_Teilnehmerliste_Gruppe_via_Email", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : TLA_Zeitraum
' Autor          : Stefan
' Datum          : 08.05.2015
' Beschreibung   : Funktion um ein Teilnehmerlisten Freizeitleiter eines bestimmten Zeitraums zu verschicken
'---------------------------------------------------------------------------------------
'
Public Function TLA_Zeitraum(dBeginn As String, dEnde As String) As Boolean

Dim rst As DAO.Recordset
Dim strFehlermeldung As String


On Error GoTo sprFehler


'Den Recordset holen
Set rst = SPRecordset("Prod_Aufruf_Freizeiten", 1, 1, dBeginn, dEnde)




With rst
          
     .MoveFirst
          
     Do Until .EOF
         
        
        'Falls keine Teilnehmer angemeldet sind, dann weiter zur nächsten Freizeit
        If .Fields("TN_Anzahl").Value = 0 Then
           strFehlermeldung = strFehlermeldung & "Keine Anmeldungen für Freizeit ID " & .Fields("FZ_ID").Value & " " & _
                                                 "(" & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value & ") vorhanden." & vbCrLf
           GoTo sprWeiter
           End If
         
         
        'Es sind Teilnehmer vorhanden - jetzt die Liste erzeugen
        If Berichterstellung(50, 8, 0, .Fields("FZ_ID").Value, "Infopaket Freizeitlisten", "Informationspaket mit Freizeitlisten", "Pers_Nachname, Pers_Vorname", "") = False Then
           strFehlermeldung = strFehlermeldung & "Fehler beim Erzeugen der Liste für Freizeit ID " & .Fields("FZ_ID").Value & " " & _
                                                 "(" & .Fields("FZ_Titel").Value & " in " & .Fields("FZ_Ort").Value & ")" & vbCrLf
           GoTo sprWeiter
           End If

         
sprWeiter:
         
        .MoveNext
        Loop
     
     End With



'Alle Listen sind durchlaufen, falls Fehler gefunden wurden, jetzt ausgeben
If strFehlermeldung <> "" Then
   Meldung strFehlermeldung, vbInformation, "Ausgelassene Freizeitlisten"
   End If



Set rst = Nothing

TLA_Zeitraum = True
Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Teilnehmerlisten_Modul", "TLA_Zeitraum")
TLA_Zeitraum = False

Set rst = Nothing


End Function