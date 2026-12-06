Option Compare Database
Option Explicit




'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_Newsletter_online
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 16.05.2021
' Beschreibung    : Stellt ein neues Newsletterabo online
'---------------------------------------------------------------------------------------
'
Function Funktion_Newsletter_online() As Boolean

On Error GoTo sprFehler


Dim strParameter As String

Dim rst As DAO.Recordset





'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Newsletter_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Newsletter online zu hinterlegen!", 2, True)
   Exit Function
   End If



strParameter = vbNullString
strParameter = strParameter & "VER_ID=" & TempVars("VER_ID").Value & "&"
strParameter = strParameter & "Aufrufart=2" & "&"
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

      
'Jetzt über die Schnittstelle die vorherigen Newsletter löschen
If Onlineschnittstelle(TempVars("DE_Newsletter_URL").Value, 1, strParameter, "Newsletterabo_eintragen") < 0 Then
   Call Erfolgsmeldung(2, "Fehler! Die vorherigen Newsletterabos konnten online nicht gelöscht werden.", 2, True, False)
   GoTo sprFehler
   End If


'Den Recordset mit den Newslettern holen - zuletzt geändert am: 08.01.2020
Set rst = SPRecordset("Prod_Aufruf_Newsletter", 1, Null, TempVars("VER_ID").Value, 1, 0, 2)

'Jetzt die Durchlaufschleife öffnen, damit jeder Newsletter online eingetragen werden kann
With rst
     If Not .EOF Then .MoveFirst
          
     Do Until .EOF

        strParameter = vbNullString
        strParameter = strParameter & "NL_ID=" & .Fields("NL_ID").Value & "&"
        strParameter = strParameter & "VER_ID=" & TempVars("VER_ID").Value & "&"
        strParameter = strParameter & "NL_Titel=" & URLEncode(CNullString(.Fields("NL_Titel").Value), False, False, False, 1) & "&"
        strParameter = strParameter & "NL_Beschreibung=" & URLEncode(CNullString(.Fields("NL_Beschreibung").Value), False, False, False, 1) & "&"
        strParameter = strParameter & "NL_aktuell=" & CInt(.Fields("NL_aktuell").Value) & "&"
        strParameter = strParameter & "NL_Upload_durch=" & Benutzername & "&"
        strParameter = strParameter & "Aufrufart=1" & "&"
        strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
        
        'Sonderzeichen bereinigen
        strParameter = Replace(strParameter, " ", "%20")

        If Onlineschnittstelle(TempVars("DE_Newsletter_URL").Value, 1, strParameter, "Newsletterabo_eintragen") < 0 Then
           Call Erfolgsmeldung(2, "Newsletter mit ID " & .Fields("NL_ID").Value & " ('" & .Fields("NL_Titel").Value & "') konnte online NICHT eingetragen werden!", 2, True, False)
           End If
                  
            
        .MoveNext
        Loop
     
     .Close
     End With
          


Set rst = Nothing


   
'Funktion erfolgreich ausgeführt
Funktion_Newsletter_online = True
   
   


On Error GoTo 0
Exit Function


sprFehler:

Funktion_Newsletter_online = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing

Call Fehler("Newsletter_Modul", "Funktion_Newsletter_online", 0, Err.Description)



End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Newsletterformular_Hauptmenü
' Autor           : Stefan
' Datum           : 03.11.2020
' Letzte Änderung : 03.11.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Newsletterformular_Hauptmenü(intNewsletterArt As Integer)
On Error GoTo sprFehler



'Jetzt das alte Unterformular einstellen
Select Case intNewsletterArt

       Case 1
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche"
            
       Case 2
            Call Newsletter_Gemeindemitarbeiter_Start(1)
            
       Case 3
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Geburtstagsliste"
            
       Case 4
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche Gmd"
            
       Case 5
            Call Newsletter_Gemeindemitarbeiter_Start(2)
            
       Case 6
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche Postversand"
            
       Case 7
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche Abo"
            
       'Suche nach Mitarbeitern eines Verbands
       Case 8
            Call Newsletter_VER_Hauptmenü_einstellen(intNewsletterArt)
            
       Case Else
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche"
            
       End Select

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Newsletter_Modul", "Newsletterformular_Hauptmenü")

End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Newsletter_Emailversand_Einzeln
' Autor          : Stefan
' Datum          : 28.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Funktion_Newsletter_Emailversand_Einzeln()

Dim rst As DAO.Recordset
Dim oApp As Object
Dim oMail As Object
Dim oAccount As Object
Dim cdoConfig As Object
Dim cdoMessage As Object

Dim strEmailBodyTextTemp As String
Dim strEmailVER As String
Dim bOutlookInstalliert As Boolean
Dim i As Integer

Const olMailItem As Long = 0

Dim intZähler As Integer




On Error GoTo sprFehler



'Emailadresse holen
strEmailVER = TempVars("DE_VER_Email").Value

intZähler = 0




'Die Datenbasis anhand der Vorgabe auswählen
Select Case intNewsletterArt
     
       Case 1
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter]")
                 
       Case 2
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Gmd_MA]")
                 
       Case 3
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Aufruf_Geburtstagsliste]")
                 
       Case 5
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Aktualisierung]")
            
       Case 8, 9
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_VER_MA]")
            
       Case Else
            Call Erfolgsmeldung(2, "Fehler beim Emailversand - keine Newsletterart übergeben!", 3, True)
            Exit Sub
       
       End Select
     
     
     
'Prüfen, ob Outlook installiert ist
bOutlookInstalliert = DLookup("Office_Outlook", "Officeversionen", "Office_ID=1")

'Wenn Outlook installiert ist, Anwendung öffnen
If bOutlookInstalliert = True Then
   
   Set oApp = Outlook_öffnen
   Else
      
   If TempVars("Benutzer_Emailversand_über_DB").Value = 0 Or _
      TempVars("DE_Emailversand_DB").Value = 0 Then
      Call Erfolgsmeldung(1, "Outlook ist nicht installiert und über die Datenbank kann auch kein direkter E-Mailversand erfolgen!", 2, True, False, vbExclamation, "Outlook nicht vorhanden")
      Exit Sub
      
      'Direkten Versand über CDO vorbereiten
      Else
                 
      Set cdoConfig = CreateObject("CDO.Configuration")
                  
      With cdoConfig.Fields
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpserver") = TempVars("DE_Emailversand_smtpserver").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpserverport") = TempVars("DE_Emailversand_smtpserverport").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpauthenticate") = TempVars("DE_Emailversand_smtpauthenticate").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendusing") = TempVars("DE_Emailversand_sendusing").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpusessl") = TempVars("DE_Emailversand_smtpusessl").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpconnectiontimeout") = TempVars("DE_Emailversand_smtpconnectiontimeout").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpaccountname") = TempVars("DE_Emailversand_smtpaccountname").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendemailaddress") = TempVars("DE_Emailversand_sendemailaddress").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpuserreplyemailaddress") = TempVars("DE_Emailversand_smtpuserreplyemailaddress").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendusername") = TempVars("DE_Emailversand_sendusername").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendpassword") = TempVars("DE_Emailversand_sendpassword").Value
           .Update
           End With
      End If
   End If


     
     
     
     
With rst

     'Warnung ausgeben, falls keine Datensätze gefunden wurden
     If .EOF Then
        Meldung "Fehler: Keine Datensätze ausgewählt!", vbExclamation
        Exit Sub
        End If
          
          
     .MoveFirst
          
     Do Until .EOF
        
        If isEmail(.Fields("Email_Adresse").Value) = False Then GoTo sprWeiter
        
        'Variablen leeren
        strEmailBodyTextTemp = ""
                
        'Jetzt die Anrede bestimmen
        If strAnredeInhalt = "Liebe / Lieber" Then
           
           Select Case .Fields("Pers_Geschlecht")
                  
                  Case Is = 10
                            strEmailBodyTextTemp = "<b>" & "Lieber " & .Fields("Pers_Vorname") & "," & "</b><br><br>"
                            
                  Case Is = 20
                            strEmailBodyTextTemp = "<b>" & "Liebe " & .Fields("Pers_Vorname") & "," & "</b><br><br>"
                            
                  Case Else
                       strEmailBodyTextTemp = "<b>" & "Liebe(r) " & .Fields("Pers_Vorname") & "," & "</b><br><br>"
                       
                  End Select
           
           Else
           
           'Anrede des Emails in den Text einfügen
           strEmailBodyTextTemp = "<b>" & strAnredeInhalt & " " & .Fields("Pers_Vorname") & "," & "</b><br><br>"
           
           End If
           
           
        'Den Font auf Arial ändern
        strEmailBodyTextTemp = "<html>" & vbCrLf & _
                               "<style type='text/css'>" & vbCrLf & _
                                      "body { background-color:#FFFFFF; margin-left:10px; }" & vbCrLf & _
                                      "p,li,td  { font-size:80%; line-height:100%; font-family:Arial,sans-serif; }" & vbCrLf & _
                               "</style>" & vbCrLf & _
                               "</head><BODY><p>" & vbCrLf & strEmailBodyTextTemp


        'Jetzt den eigentlichen Text einfügen
        strEmailBodyTextTemp = strEmailBodyTextTemp & strEmailBodyText & "<br><br><br>"
        
        'Für Geburtstagsemails jetzt den Geburtstag eintragen
        If intNewsletterArt = 3 Then
           strEmailBodyTextTemp = Replace(strEmailBodyTextTemp, "#", .Fields("Alter in Jahren").Value)
           
           If SPAktionsabfrage("Prod_Insert_Emailversand", 1, .Fields("Email_ID").Value, strBetreffzeileInhalt, 302, TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
      
           End If

        
        'Änderungen für Aktualisierungsemails
        If intNewsletterArt = 5 Then
           
           Erase strEmailanhang
           
           'Versand anstoßen
           If Berichterstellung(130, 5, 0, .Fields("PersGmd_ID").Value, "Übersicht Gemeindemitarbeit " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value, _
                                "Übersicht Gemeindemitarbeit", "", .Fields("Gmd_Name").Value, .Fields("Gmd_Ort").Value) = False Then
              Debug.Print "Fehler beim Erzeugen des Übersichtsblatt von " & .Fields("Pers_Vorname").Value, .Fields("Pers_Nachname").Value
              End If
              
           intZähler = intZähler + 1
              
           GoTo sprWeiter
           
           End If
           
           
           
        'Jetzt die Verabschiedung einfügen, wenn eine Verabschiedungsformel ausgewählt wurde
        If strVerabschiedungInhalt <> "" Then
        
           strEmailBodyTextTemp = strEmailBodyTextTemp & strVerabschiedungInhalt & "<br><br><br>"
        
           'Jetzt den Namen des Absenders einfügen
           strEmailBodyTextTemp = strEmailBodyTextTemp & Benutzername & "<br>"
           strEmailBodyTextTemp = strEmailBodyTextTemp & TempVars("Benutzer_Funktion").Value
           End If
        
        'HTML-Code am Ende des E-Mails einfügen
        strEmailBodyTextTemp = strEmailBodyTextTemp & "</p><body></html>"
                
                
        If bOutlookInstalliert = True Then
                
           'Jetzt ein neues Email erstellen
           Set oMail = oApp.CreateItem(olMailItem)
                
           'Jetzt das richtige Konto zum Emailversand einstellen
           For Each oAccount In oApp.Session.Accounts
    
               'Code zuletzt geändert am: 18.04.2020
               If oAccount.DisplayName = strEmailVER Then
                  Set oMail.SendUsingAccount = oAccount
                  GoTo sprAccountBestimmt
                  End If
       
               Next oAccount
    
    
           'Das Verbands-Emailaccount ist nicht eingerichtet - Fehlermeldung ausgeben
           Debug.Print "Emailaccount " & strEmailVER & " offensichtlich nicht eingerichtet!"
    
    
'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:
        
       
           'Mail zusammenstellen und verschicken
           oMail.Subject = strBetreffzeileInhalt
           oMail.HTMLBody = strEmailBodyTextTemp  'Text einfügen
           oMail.To = .Fields("Email_Adresse").Value    'Empfänger einfügen
             
           'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
           For i = 1 To UBound(strEmailanhang)
               If strEmailanhang(i) <> vbNullString Then
                  If Dir(strEmailanhang(i)) <> vbNullString Then
                     oMail.Attachments.Add strEmailanhang(i)
                     End If
                  End If
               Next i
            
           '
           If Testlauf_Mail(oMail) = True Then oMail.send
        
           Set oMail = Nothing
        
           'Erfolgsmeldung im Direktbereich ausgeben
           Debug.Print "Email an folgenden Empfänger gesendet: " & .Fields("Email_Adresse").Value
           intZähler = intZähler + 1
           
           
           'Outlook ist nicht installiert
           Else
           
           Set cdoMessage = CreateObject("CDO.Message")
           
           Set cdoMessage.Configuration = cdoConfig
           cdoMessage.Subject = strBetreffzeileInhalt
           cdoMessage.From = TempVars("DE_Emailversand_sendemailaddress").Value
           cdoMessage.To = .Fields("Email_Adresse").Value
           cdoMessage.HTMLBody = strEmailBodyTextTemp
           cdoMessage.BCC = TempVars("DE_Emailversand_Kopie_BCC_an").Value
                     
           'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
           For i = 1 To UBound(strEmailanhang)
               If strEmailanhang(i) <> vbNullString Then
                  If Dir(strEmailanhang(i)) <> vbNullString Then
                     cdoMessage.AddAttachment (strEmailanhang(i))
                     End If
                  End If
               Next i
               
           'Dann versenden
           If Testlauf_Mail(cdoMessage) = True Then cdoMessage.send
           DoEvents
           
           intZähler = intZähler + 1
           
           Set cdoMessage = Nothing
           
           End If
           
        
sprWeiter:
        
        .MoveNext
       
        Loop
     
     .Close
     
     End With
     
     
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurde(n) " & intZähler & " Email(s) erfolgreich versandt!", 0, True, False)
    
     
Set rst = Nothing
Set cdoConfig = Nothing


'Variablen zurücksetzen
Erase strEmailanhang
strBetreffzeileInhalt = ""
strAnredeInhalt = ""
strEmailBodyText = ""
strEmailBodyTextTemp = ""




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Newsletter_Modul", "Funktion_Newsletter_Emailversand_Einzeln", 0, Err.Description)



End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Newsletter_Emailversand_BCC
' Autor          : Stefan
' Datum          : 28.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Funktion_Newsletter_Emailversand_BCC()

On Error GoTo sprFehler

Dim rst As DAO.Recordset
Dim strEmailVER As String

Dim oApp As Object
Dim oMail As Object
Dim oAccount As Object
Dim cdoConfig As Object
Dim cdoMessage As Object

Dim strEmailadresseEmpfänger As String
Dim strEmailBodyTextTemp As String
Dim bOutlookInstalliert As Boolean
Dim i As Integer

Const olMailItem As Long = 0

Dim intZähler As Integer
Dim intÜberprüfungszähler As Integer

strEmailadresseEmpfänger = ""

intZähler = 0
intÜberprüfungszähler = 0

'Emailadresse holen
strEmailVER = TempVars("DE_VER_Email").Value


'Prüfen, ob Outlook installiert ist
bOutlookInstalliert = DLookup("Office_Outlook", "Officeversionen", "Office_ID=1")

'Wenn Outlook installiert ist, Anwendung öffnen
If bOutlookInstalliert = 1 Then
   
   Set oApp = Outlook_öffnen
   Else
      
   If TempVars("Benutzer_Emailversand_über_DB").Value = 0 Or _
      TempVars("DE_Emailversand_DB").Value = 0 Then
      Call Erfolgsmeldung(1, "Outlook ist nicht installiert und über die Datenbank kann auch kein direkter E-Mailversand erfolgen!", 2, True, False, vbExclamation, "Outlook nicht vorhanden")
      Exit Sub
      
      'Direkten Versand über CDO vorbereiten
      Else
                 
      Set cdoConfig = CreateObject("CDO.Configuration")
      Set cdoMessage = CreateObject("CDO.Message")
                  
      With cdoConfig.Fields
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpserver") = TempVars("DE_Emailversand_smtpserver").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpserverport") = TempVars("DE_Emailversand_smtpserverport").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpauthenticate") = TempVars("DE_Emailversand_smtpauthenticate").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendusing") = TempVars("DE_Emailversand_sendusing").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpusessl") = TempVars("DE_Emailversand_smtpusessl").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpconnectiontimeout") = TempVars("DE_Emailversand_smtpconnectiontimeout").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpaccountname") = TempVars("DE_Emailversand_smtpaccountname").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendemailaddress") = TempVars("DE_Emailversand_sendemailaddress").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/smtpuserreplyemailaddress") = TempVars("DE_Emailversand_smtpuserreplyemailaddress").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendusername") = TempVars("DE_Emailversand_sendusername").Value
           .Item("http://schemas.microsoft.com/cdo/configuration/sendpassword") = TempVars("DE_Emailversand_sendpassword").Value
           .Update
           End With
      End If
   End If




'*** Jetzt den Emailtext zusammenstellen ***

'Variablen leeren
strEmailBodyTextTemp = ""
        
'Jetzt die Anrede bestimmen - Wert übernehmen
If strAnredeInhalt <> "" Then
   strEmailBodyTextTemp = strAnredeInhalt & "<br><br>"
   Else
   strEmailBodyTextTemp = "Hallo," & "<br><br><br>"
   End If
   
 
'Den Font auf Calibri ändern
strEmailBodyTextTemp = "<span style='font-family:" & Chr$(34) & "Calibri" & Chr$(34) & "," & Chr$(34) & _
                       "sans-serif" & Chr$(34) & "; mso-ascii-theme-font:minor-latin;mso-hansi-theme-font:minor-latin'>" & _
                       strEmailBodyTextTemp


'Jetzt den eigentlichen Text einfügen
strEmailBodyTextTemp = strEmailBodyTextTemp & strEmailBodyText & "<br><br><br>"

'Jetzt die Verabschiedung einfügen, falls eine Verabschiedungsformel ausgewählt wurde
If strVerabschiedungInhalt <> "" Then
  
   strEmailBodyTextTemp = strEmailBodyTextTemp & strVerabschiedungInhalt & "<br><br><br>"

   'Jetzt den Namen des Absenders einfügen
   strEmailBodyTextTemp = strEmailBodyTextTemp & Benutzername & "<br>"
   strEmailBodyTextTemp = strEmailBodyTextTemp & TempVars("Benutzer_Funktion").Value
   
   End If


'HTML-Code am Ende des E-Mails einfügen
strEmailBodyTextTemp = strEmailBodyTextTemp & "</p><body></html>"


'Die Datenbasis anhand der Vorgabe auswählen
Select Case intNewsletterArt
     
       Case 1
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter]")
                 
       Case 2
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Gmd_MA]")
                 
       Case 3
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Aufruf_Geburtstagsliste]")
                 
       Case 4
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Gmd]")
                                  
       Case 5
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Gmd_MA]")
           
       Case 7
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_Abo]")
            
       Case 8, 9
            Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Suche_Newsletter_VER_MA]")
            
       Case Else
            Call Erfolgsmeldung(2, "Fehler beim Emailversand - keine Newsletterart übergeben!", 3, True)
            Exit Sub
     
       End Select



'Wenn Outlook installiert ist, eine neue E-Mail erstellen
If bOutlookInstalliert = 1 Then

   'Jetzt ein neues Email erstellen
   Set oMail = oApp.CreateItem(olMailItem)


   'Jetzt das richtige Konto zum Emailversand einstellen
   For Each oAccount In oApp.Session.Accounts
    
       'Code zuletzt geändert am: 18.04.2020
       If oAccount.DisplayName = strEmailVER Then
          Set oMail.SendUsingAccount = oAccount
          GoTo sprAccountBestimmt
          End If
       
       Next oAccount
   
    
    'Das Verbands-Emailaccount ist nicht eingerichtet - Fehlermeldung ausgeben
    Debug.Print "Emailaccount " & strEmailVER & " offensichtlich nicht eingerichtet!"
    
    
'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:


   Else
   Set cdoMessage = CreateObject("CDO.Message")
   Set cdoMessage.Configuration = cdoConfig
   End If

        
        
With rst
        
     'Warnung ausgeben, falls keine Datensätze gefunden wurden
     If .EOF Then
        Meldung "Fehler: Keine Datensätze ausgewählt!", vbExclamation
        Exit Sub
        End If
          
     
     .MoveFirst
          
     Do Until .EOF
        
        'Prüfen, ob die Emailadresse stimmt - sonst weiter zum nächsten Datensatz
        If InStr((.Fields("Email_Adresse").Value), "@") = 0 Then
           Debug.Print "Fehler in Emailadresse: " & .Fields("Email_Adresse").Value
           GoTo sprWeiter
           End If
        If InStr((.Fields("Email_Adresse").Value), ".") = 0 Then
           Debug.Print "Fehler in Emailadresse: " & .Fields("Email_Adresse").Value
           GoTo sprWeiter
           End If
        If InStr((.Fields("Email_Adresse").Value), ",") <> 0 Then
           Debug.Print "Fehler in Emailadresse: " & .Fields("Email_Adresse").Value
           GoTo sprWeiter
           End If
        
        
        'Die Emailempfänger eintragen
        If bOutlookInstalliert = 1 Then

           If intÜberprüfungszähler < 500 Then
              oMail.BCC = oMail.BCC & "; " & .Fields("Email_Adresse").Value
              intÜberprüfungszähler = intÜberprüfungszähler + 1
              Else
              oMail.BCC = oMail.BCC & "; " & .Fields("Email_Adresse").Value
              oMail.Resolve
              intÜberprüfungszähler = 0
              End If
              
           Else
           
           cdoMessage.BCC = cdoMessage.BCC & "; " & .Fields("Email_Adresse").Value
           
           End If
        



        
sprWeiter:
        
        'Zähler um eines hochsetzen
        intZähler = intZähler + 1
        
        .MoveNext
        
        Loop
     
     .Close
     
     End With
     



'Mail zusammenstellen und verschicken
If bOutlookInstalliert = 1 Then

   oMail.Subject = strBetreffzeileInhalt
   oMail.HTMLBody = strEmailBodyTextTemp  'Text einfügen
   oMail.To = strEmailVER    'Empfänger einfügen
     

   'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
   For i = 1 To UBound(strEmailanhang)
       If strEmailanhang(i) <> vbNullString Then
          If Dir(strEmailanhang(i)) <> vbNullString Then
             oMail.Attachments.Add strEmailanhang(i)
             End If
          End If
       Next i


   'Prüfen, ob das Email direkt versandt werden soll
   If bEmailSofortVersenden = True Then
      If Testlauf_Mail(oMail) = True Then oMail.send
   
      'Erfolgsmeldung ausgeben
      Call Erfolgsmeldung(1, "Die Email wurde erfolgreich an " & intZähler & " Empfänger (als BCC) versandt!", 0, True, False, vbInformation, "Newsletter erfolgreich verschickt!")
 
      Else
      Call Mail_anzeigen(oMail)
      End If

   Set oMail = Nothing
   Set rst = Nothing

   Else
   
   With cdoMessage
        .Subject = strBetreffzeileInhalt
        .From = TempVars("DE_Emailversand_sendemailaddress").Value
        .HTMLBody = strEmailBodyTextTemp
        .BCC = .BCC & "; " & TempVars("DE_Emailversand_Kopie_BCC_an").Value
                     
        'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
        For i = 1 To UBound(strEmailanhang)
            If strEmailanhang(i) <> vbNullString Then
               If Dir(strEmailanhang(i)) <> vbNullString Then
                  .AddAttachment (strEmailanhang(i))
                  End If
               End If
            Next i
               
        'Dann versenden (im Testlauf an die Testdomain)
        If Testlauf_Mail(cdoMessage) = True Then .send
        End With
   
   Set cdoMessage = Nothing
   Set cdoConfig = Nothing
   
   End If





'Variablen zurücksetzen
Erase strEmailanhang
strBetreffzeileInhalt = ""
strAnredeInhalt = ""
strVerabschiedungInhalt = ""
strEmailBodyText = ""
strEmailBodyTextTemp = ""


On Error GoTo 0
Exit Sub


sprFehler:

Set oMail = Nothing
Set rst = Nothing

Call Fehler("Newsletter_Modul", "Funktion_Newsletter_Emailversand_BCC", 0, "")


End Sub