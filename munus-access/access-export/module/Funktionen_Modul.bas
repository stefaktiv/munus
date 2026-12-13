
Option Compare Database
Option Explicit


'Funktion um kurze Wartezeiten einzubauen
Public Declare PtrSafe Sub Sleep Lib "kernel32" (ByVal dwMilliseconds As LongPtr)


'Code zuletzt geändert am: 18.12.2019 - jeweils PtrSafe ergänzt
Public Declare PtrSafe Sub Beep Lib "kernel32.dll" (Optional ByVal dwFreq As LongPtr = 440, Optional ByVal dwDuration As LongPtr = 240)

Public Declare PtrSafe Function ShellExecute Lib "shell32.dll" Alias "ShellExecuteA" _
       (ByVal hWnd As LongPtr, ByVal lpOperation As String, ByVal lpFile As String, ByVal lpParameters As String, ByVal lpDirectory As String, ByVal nShowCmd As LongPtr) As LongPtr


'Bringt die Access-Anwendung in den Vordergrund - Code zuletzt geändert am: 09.11.2020 (durch: Stefan) - Anpassung 64 bit
Public Declare PtrSafe Function SetForegroundWindow Lib "user32" (ByVal hWnd As LongPtr) As LongPtr


'Variablen und Funktion zur Feststellung der Bildschirmauflösung - zuletzt geändert am: 18.12.2019
Private Const SM_CXSCREEN As LongPtr = 0
Private Const SM_CYSCREEN As LongPtr = 1
Private Declare PtrSafe Function GetSystemMetrics Lib "user32" (ByVal nIndex As LongPtr) As LongPtr


'Einstellungen um den Schließen-Button der Anwendung zu deaktivieren - zuletzt geändert am: 18.12.2019
Private Declare PtrSafe Function GetSystemMenu Lib "user32" (ByVal hWnd As LongPtr, ByVal bRevert As LongPtr) As LongPtr
Private Declare PtrSafe Function EnableMenuItem Lib "user32" (ByVal hMenu As LongPtr, ByVal wIDEnableItem As LongPtr, ByVal wEnable As LongPtr) As LongPtr
Const MF_GRAYED = &H1&
Const MF_BYCOMMAND = &H0&
Const SC_CLOSE = &HF060&


'Ruft die Systemzeit ab --> wird für Millisekunden benötigt - zuletzt geändert am: 18.12.2019
Private Declare PtrSafe Sub GetSystemTime Lib "kernel32" (lpSystemTime As SYSTEMTIME)
 
Private Type SYSTEMTIME
        wYear As Integer
        wMonth As Integer
        wDayOfWeek As Integer
        wDay As Integer
        wHour As Integer
        wMinute As Integer
        wSecond As Integer
        wMilliseconds As Integer
        End Type


Public Const OFN_ALLOWMULTISELECT = &H200
Public Const OFN_FILEMUSTEXIST = &H1000


Private Type OPENFILENAME
             lStructSize As Long
             hwndOwner As Long
             hInstance As Long
             lpstrFilter As String
             lpstrCustomFilter As String
             nMaxCustFilter As Long
             nFilterIndex As Long
             lpstrFile As String
             nMaxFile As Long
             lpstrFileTitle As String
             nMaxFileTitle As Long
             lpstrInitialDir As String
             lpstrTitle As String
             flags As Long
             nFileOffset As Integer
             nFileExtension As Integer
             lpstrDefExt As String
             lCustData As Long
             lpfnHook As Long
             lpTemplateName As Long
             End Type

     

'Allgemeine Variablen
Public strTreffertext(1 To 2) As String 'Variable für den Aufruf des Formulars "Person Mehrfachtreffer"
Public strAnmeldedaten(40) As String
Public strEmailanhang(10) As String 'Dateipfad der Dateien, die als Anhang mit einem Email verschickt werden soll


Public varSuchFilter(25, 3) As Variant
Public varHauptmenüHerkunftsseite As Variant

Public intSuchtreffer As Integer
Public intSuchtrefferAlternativ As Integer
Public intDatensatzverknüpfungen As Integer

Public bNewsletterAlsBCC As Boolean
Public intNewsletterArt As Integer
       '1 = allgemein, 2 = speziell, 3 = Geburtstag, 4 = Gemeinde, 5 = Aktualisierung, 6 = Postversand (allgemein), 7 = Postversand (Gmd.-Mitarbeiter)


'Rückgabewert für Formulare
Public intFormular_Rückgabewert As Integer


'Variablen für die Erstellung von Briefen & Bestätigungen
Public strBetreffzeileInhalt As String
Public strAnredeInhalt As String
Public strBrieftextInhalt(10) As Variant
Public strEmailBodyText As Variant
Public strAdresszeile(4) As String
Public strVerabschiedungInhalt As String

Public bEmailSofortVersenden As Boolean


'Die dauerhaft geöffnete ADO-Connection
Public cADO As ADODB.Connection



'------------------------------------------------------------------------------------------
' Prozedur        : Sonderzeichen_entfernen
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 20.02.2020
' Beschreibung    : Funktion zum Bereinigen von nicht erlaubten Zeichen in Dateinamen
'------------------------------------------------------------------------------------------
'
Public Function Sonderzeichen_entfernen(strEingabestring As String) As String

Dim strInvalid As String
Dim i&

'Bewusst ohne Fehlermeldung: Textbereinigung
On Error Resume Next


strInvalid = "\/:+*?<>|;" & Chr$(34) & vbTab & ChrW(8194) & Chr$(11) & Chr$(12) & vbCrLf

For i = 1 To Len(strEingabestring)
    If InStr(strInvalid, Mid$(strEingabestring, i, 1)) <> 0 Then
    Mid$(strEingabestring, i, 1) = " "
    End If
    Next i

'Wenn das letzte Zeichen ein Punkt ist, wird es entfernt
If Mid$(strEingabestring, Len(strEingabestring), 1) = "." Then
   Mid$(strEingabestring, Len(strEingabestring), 1) = " "
   End If

'Doppelte Leerzeichen entfernen
strEingabestring = Replace(strEingabestring, "  ", " ")

'Leerzeichen zu Beginn und am Ende entfernen
strEingabestring = Trim(strEingabestring)


Sonderzeichen_entfernen = strEingabestring


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Buchstaben_entfernen
' Autor          : Stefan
' Datum          : 17.10.2017
' Beschreibung   : Funktion zum Bereinigen von Buchstaben, falls nur Zahlen erlaubt sind
'---------------------------------------------------------------------------------------
'Bsp: Text = Funktion_Buchstaben_entfernen(Eingabetext)
'
Public Function Funktion_Buchstaben_entfernen(strEingabetext As String, intBearbeitungsmodus As Integer) As String
On Error GoTo sprFehler


Dim strAusgabetext As String
Dim strInvalid
Dim i&

strAusgabetext = ""


'1 = Platzhalter behalten
'2 = Platzhalter NICHT behalten
'3 = Sogar Kommas werden entfernt
Select Case intBearbeitungsmodus

       Case Is = 1
            strInvalid = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZöüäßÖÜÄ\/:+?<>|;. " & Chr$(34) & vbTab & ChrW(8194) & Chr$(11) & Chr$(12) & vbCrLf
            
       Case Is = 2
            strInvalid = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZöüäßÖÜÄ\/:+%*?<>|;. " & Chr$(34) & vbTab & ChrW(8194) & Chr$(11) & Chr$(12) & vbCrLf
       
       Case Is = 3
            strInvalid = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZöüäßÖÜÄ\/:+%*?<>|;,. " & Chr$(34) & vbTab & ChrW(8194) & Chr$(11) & Chr$(12) & vbCrLf
            
       End Select
       


For i = 1 To Len(strEingabetext)
    
    If InStr(strInvalid, Mid$(strEingabetext, i, 1)) = 0 Then
       strAusgabetext = strAusgabetext & Mid$(strEingabetext, i, 1)
       End If
    
    Next i

strEingabetext = strAusgabetext

Funktion_Buchstaben_entfernen = strAusgabetext

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Funktion_Buchstaben_entfernen")

End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Outlook_öffnen
' Autor           : Stefan
' Datum           : 17.10.2016
' Letzte Änderung : 20.01.2020
' Beschreibung    : Öffnet Outlook bzw. holt eine bereits geöffnete Referenz
'---------------------------------------------------------------------------------------
'

Property Get Outlook_öffnen() As Object 'ALT: Outlook.Application
    
Static oOutlook As Object 'ALT: Outlook.Application
    
'Bewusst ohne Fehlermeldung: GetObject schlägt fehl, wenn Outlook nicht läuft; dann CreateObject
On Error Resume Next


'oOutlook kann drei Zustände annehmen:
'Nothing: Funktion bisher nicht verwendet -> (Outlook eventuell manuelle geöffnet)
'Object: Outlook wurde geschlossen -> (zwischenzeitliche manuelle Öffnung möglich)
'Application: Outlook geöffnet und Referenz gültig

'Prüfen, ob Outlook geöffnet ist - falls ja, Referenz auf geöffnetes Outlook setzen
If TypeName(oOutlook) <> "Application" Then
   Set oOutlook = GetObject(, "Outlook.Application")
   End If
    
    
'Falls es zu einem Fehler gekommen ist, dann muss Outlook noch geöffnet werden
If Err.Number Then
        
   'Die Fehlernummer zeigt, das Outlook nicht geöffnet ist - dann jetzt öffnen
   If Err.Number = 429 Then
      
      Set oOutlook = CreateObject("Outlook.Application")   'ALT: New Outlook.Application

      'Ordner Posteingang anzeigen - olFolderInbox = 6
      oOutlook.Session.GetDefaultFolder(6).Display
            
      'Fenster maximieren - olMaximized = 0
      oOutlook.ActiveExplorer.WindowState = 0
            
      Else
            
      'Sonstige Fehler verarbeiten
      If Err = 0 Then Stop: Resume
      End If
    End If
    


Err.Clear

Set Outlook_öffnen = oOutlook


End Property



'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Mailversand
' Autor           : Stefan
' Datum           : 02.04.2015 (neu beschriftet)
' Letzte Änderung : 04.03.2020
' Beschreibung    : Funktion um eine E-Mail zu versenden
'------------------------------------------------------------------------------------------
'
Function Funktion_Mailversand(strEmpfänger As String, _
                              strEmpfängerCC As String, _
                              strEmpfängerBCC As String, _
                              strBetreff As String, _
                              strMailinhalt As String, _
                              bMailAnzeigen As Boolean, _
                              bMailSenden As Boolean, _
                              intErfolgsmeldung As Integer, _
                              strKategorie As String, _
                              Optional intImportance As Integer = 1, _
                              Optional bAnhangvariableLöschen As Boolean = True, _
                              Optional bRückfrageBeiFehlendemAnhang As Boolean = True) As Boolean



Dim oApp As Object 'Outlook.Application
Dim oMail As Object ' Outlook.MailItem
Dim oAccount As Object 'Outlook.Account

Dim i As Integer
Dim cdoConfig As Object
Dim cdoMessage As Object


On Error GoTo sprFehler


'Noch einmal prüfen, ob eine Emailadresse vorhanden ist
If strEmpfänger = "" And strEmpfängerCC = "" And strEmpfängerBCC = "" Then
   If bMailAnzeigen = False Or bMailSenden = True Then
      Call Erfolgsmeldung(2, "Fehler! Keine Emailadresse vorhanden!", 2, True, False)
      GoTo sprAusstieg
      End If
   End If



'Prüfen, ob Outlook installiert ist
If DLookup("Office_Outlook", "Officeversionen", "Office_ID=1") = 1 Then
   
   'Outlook öffnen
   Set oApp = Outlook_öffnen
    
   'Prüfen, ob Outlook korrekt geholt werden konnte
   If oApp Is Nothing Then
      Call Erfolgsmeldung(2, "Die Anwendung Outlook konnte nicht erfolgreich initialisiert werden!", 3, True, False)
      GoTo sprAusstieg
      End If
    
    
   'Jetzt ein neues Email erstellen
   Set oMail = oApp.CreateItem(0) ' 0 = olMailItem
  
   For Each oAccount In oApp.Session.Accounts

       'Code zuletzt geändert am: 18.04.2020
       If oAccount.DisplayName = TempVars("DE_VER_Email").Value Then
          Set oMail.SendUsingAccount = oAccount
          GoTo sprAccountBestimmt
          End If

       Next oAccount
    
    
    
   'Das Verbands-Emailaccount ist nicht eingerichtet - Fehlermeldung ausgeben
   Call Erfolgsmeldung(2, "Emailaccount " & TempVars("DE_VER_Email").Value & " offensichtlich nicht eingerichtet!", 0, False)
    
    
   'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:


   'Accountobjekt zurücksetzen
   Set oAccount = Nothing


   'Mail zusammenstellen und verschicken
   With oMail
        .Subject = strBetreff
        .HTMLBody = strMailinhalt           'Text einfügen
        .To = strEmpfänger                  'Empfänger einfügen
        .Importance = intImportance
     
        'CC-Empfänger bei Bedarf einfügen
        If strEmpfängerCC <> "" Then .CC = strEmpfängerCC
     
        'BCC-Empfänger bei Bedarf einfügen
        If strEmpfängerBCC <> "" Then .BCC = strEmpfängerBCC
          
          
        'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
        For i = 1 To UBound(strEmailanhang)
            If strEmailanhang(i) <> vbNullString Then
               If Dir(strEmailanhang(i)) <> vbNullString Then
                  .Attachments.Add strEmailanhang(i)
                  Else
                  If bRückfrageBeiFehlendemAnhang = True Then
                     Select Case Meldung("Die Datei '" & strEmailanhang(i) & "' sollte als Anlage in die E-Mail eingefügt werden, " & _
                                        "wurde jedoch nicht gefunden. Soll der Versand abgebrochen werden?", vbYesNo + vbExclamation, _
                                        "Benötigte Datei für Anlage nicht gefunden")
                            Case vbYes
                                 GoTo sprAusstieg
                            End Select
                     End If
                  End If
               End If
            Next i
    
       'Kategorie eintragen, falls übergeben
       .Categories = strKategorie
    
       'Im Testlauf: an die Testdomain senden statt anzeigen (Testlauf_Mail)
       If Testlauf_aktiv() = True Then
          If (bMailAnzeigen = True Or bMailSenden = True) And Testlauf_Mail(oMail) = True Then .send
          Else
       
          'Nachricht anzeigen
          If bMailAnzeigen = True Then
             .Display
             End If
       
          'Nachricht senden
          If bMailSenden = True Then
             .send
             End If
          End If
     
        End With


   'Erfolgsmeldung ausgeben
   If intErfolgsmeldung <> 0 Then Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde eine Email erfolgreich an folgende(n) Empfänger gesendet: " & strEmpfänger, , , , vbInformation, "E-Mail erfolgreich versandt!")


sprAusstieg:

   'Operation erfolgreich durchgeführt
   Funktion_Mailversand = True

   
   'Outlook ist nicht installiert
   Else
   
   
   
   'Prüfen, ob über die Datenbank E-Mails verschickt werden können
   If TempVars("Benutzer_Emailversand_über_DB").Value = -1 And _
      TempVars("DE_Emailversand_DB").Value = -1 Then
      
      
      'Direkten Versand über CDO vorbereiten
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
      
      With cdoMessage
           Set .Configuration = cdoConfig
           .Subject = strBetreff
           .From = TempVars("DE_Emailversand_sendemailaddress").Value
           .To = strEmpfänger
           .HTMLBody = strMailinhalt
                      
           'CC-Empfänger bei Bedarf einfügen
           If strEmpfängerCC <> "" Then .CC = strEmpfängerCC
     
           'BCC-Empfänger bei Bedarf einfügen
           If strEmpfängerBCC <> "" Then
              .BCC = strEmpfängerBCC & TempVars("DE_Emailversand_Kopie_BCC_an").Value
              Else
              .BCC = .BCC & TempVars("DE_Emailversand_Kopie_BCC_an").Value
              End If
           
           'Jetzt die Anhänge einfügen - falls nicht vorhanden ggf. warnen oder überspringen
           For i = 1 To UBound(strEmailanhang)
               If strEmailanhang(i) <> vbNullString Then
                  If Dir(strEmailanhang(i)) <> vbNullString Then
                     .AddAttachment (strEmailanhang(i))
                     Else
                     If bRückfrageBeiFehlendemAnhang = True Then
                        Select Case Meldung("Die Datei '" & strEmailanhang(i) & "' sollte als Anlage in die E-Mail eingefügt werden, " & _
                                           "wurde jedoch nicht gefunden. Soll der Versand abgebrochen werden?", vbYesNo + vbExclamation, _
                                           "Benötigte Datei für Anlage nicht gefunden")
                               Case vbYes
                                    GoTo sprAusstieg
                               End Select
                        End If
                     End If
                  End If
               Next i
               
          'Dann versenden (im Testlauf an die Testdomain)
          If Testlauf_Mail(cdoMessage) = True Then .send
          End With

      
      'Erfolgsmeldung ausgeben
      If intErfolgsmeldung <> 0 Then Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde eine Email erfolgreich an folgende(n) Empfänger gesendet: " & strEmpfänger, , , , vbInformation, "E-Mail erfolgreich versandt!")
      
      
      'Operation erfolgreich durchgeführt
      Funktion_Mailversand = True
      
            
      Else
      
      
      Call Erfolgsmeldung(intErfolgsmeldung, "Outlook ist nicht installiert und der Benutzer nicht zum Direktversandt berechtigt!", 2, True, False, vbExclamation, "Fehlermeldung")
      
      Funktion_Mailversand = True

      
      End If
      
   
    
   End If





Set oMail = Nothing
Set oApp = Nothing
Set oAccount = Nothing

Set cdoConfig = Nothing
Set cdoMessage = Nothing

'Ggf. Anhangvariable löschen (Standardeinstellung)
If bAnhangvariableLöschen = True Then
   Erase strEmailanhang
   End If




On Error GoTo 0
Exit Function


sprFehler:

Funktion_Mailversand = False

Set oMail = Nothing
Set oApp = Nothing
Set oAccount = Nothing
Erase strEmailanhang

Call Fehler("Funktionen_Modul", "Funktion_Mailversand", 0, Err.Description)

Exit Function

End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Ordnerauswahl
' Autor           : Stefan
' Datum           : 09.04.2015
' Letzte Änderung : 09.04.2015
' Beschreibung    : Funktion zur Auswahl eines Ordners
'---------------------------------------------------------------------------------------
'
Public Function Ordnerauswahl(strStartverzeichnis As String) As String

On Error GoTo sprFehler


Dim fDialog As Office.FileDialog


'Im Testlauf: Ordner Testlauf\Dateien (siehe Testlauf_Datei)
If Testlauf_aktiv() = True Then
   Ordnerauswahl = Testlauf_Datei("", True)
   Exit Function
   End If

Set fDialog = Application.FileDialog(msoFileDialogFolderPicker)


With fDialog
     
     .AllowMultiSelect = False
     .Title = "Bitte wählen Sie den gewünschten Ordner aus:"
     .InitialView = msoFileDialogViewDetails
     
     If strStartverzeichnis <> vbNullString Then
        .InitialFileName = strStartverzeichnis
        Else
        .InitialFileName = Application.CurrentProject.Path
        End If
     
    If .Show = True Then
       
       If IsNull(.SelectedItems(1)) = True Or .SelectedItems(1) = vbNullString Then
          Ordnerauswahl = vbNullString
          
          Else
          
          'Ggf. Slash ergänzen
          If Mid(.SelectedItems(1), Len(.SelectedItems(1)), 1) = "\" Then
             Ordnerauswahl = CStr(.SelectedItems(1))
             Else
             Ordnerauswahl = CStr(.SelectedItems(1)) & "\"
             End If
             
          End If
       
       End If
    
     End With



On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Funktionen_Modul", "Ordnerauswahl", 0, Err.Description)
End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Dateiauswahl
' Autor           : Stefan
' Datum           : 01.04.2021
' Letzte Änderung : 01.04.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Dateiauswahl(strStartverzeichnis As String, strTitel As String, strFilter As String) As String

Dim fDialog As Office.FileDialog
Dim varDateiauswahl As Variant

On Error GoTo sprFehler


'Wenn das Startverzeichnis leer ist, dann das Datenbankverzeichnis übernehmen
If Leer(strStartverzeichnis) = True Then
   strStartverzeichnis = Application.CurrentProject.Path
   End If


'Die Dateiauswahl öffnen (im Testlauf: Testdatei, siehe Testlauf_Datei)
If Testlauf_aktiv() = True Then
   varDateiauswahl = Testlauf_Datei(strFilter)
   Else
Set fDialog = Application.FileDialog(msoFileDialogFilePicker)


With fDialog
     
     .AllowMultiSelect = False
     .Title = strTitel
     .InitialView = msoFileDialogViewDetails
     .InitialFileName = strStartverzeichnis & "\" & strFilter
     
    If .Show = True Then
       
       If IsNull(.SelectedItems(1)) = True Or .SelectedItems(1) = vbNullString Then
          varDateiauswahl = vbNullString
          Else
          
          varDateiauswahl = CStr(.SelectedItems(1))
          End If
       
       End If
    
     End With
   End If


'Prüfen, ob eine Datei ausgewählt wurde
If varDateiauswahl = vbNullString Or IsNull(varDateiauswahl) = True Then
   Call Erfolgsmeldung(2, "Keine gültige Datei ausgewählt!", 2, True, False)
   Exit Function
   End If


'Jetzt die ausgewählte Datei übernehmen
Dateiauswahl = CStr(varDateiauswahl)


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "Dateiauswahl", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Vorlage_Emailversand_Einzeln
' Autor          : Stefan
' Datum          : 28.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Funktion_Vorlage_Emailversand_Einzeln(strEmailvorlage As String, bEmailSofortVersenden As Boolean) As Boolean


Dim rst As DAO.Recordset
Dim oApp As Object
Dim oMail As Object
Dim oAccount As Object

Dim strEmailBodyTextTemp As String
Dim strEmailVER As String

Dim intZähler As Integer



On Error GoTo sprFehler


'Emailadresse holen
strEmailVER = TempVars("DE_VER_Email").Value

intZähler = 0

 
Set oApp = Outlook_öffnen

     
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
            Call Erfolgsmeldung(2, "Fehler beim Emailversand - keine Newsletterart übergeben!", 3, True, False)
            Exit Function
     
       End Select
     
     
With rst
          
     'Warnung ausgeben, falls keine Datensätze gefunden wurden
     If .EOF Then
        Call Erfolgsmeldung(2, "Fehler: Keine Datensätze ausgewählt!", 3, True, False)
        Exit Function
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
        
        
        
        'Jetzt ein neues Email anhand der Vorlage erstellen
        Set oMail = oApp.CreateItemFromTemplate(strEmailvorlage)
                
        'Jetzt das richtige Konto zum Emailversand einstellen
        For Each oAccount In oApp.Session.Accounts
    
            'Code zuletzt geändert am: 18.04.2020
            If oAccount.DisplayName = strEmailVER Then
               Set oMail.SendUsingAccount = oAccount
               GoTo sprAccountBestimmt
               End If
       
            Next oAccount
    
    
'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:
        
       
        'Mail zusammenstellen und verschicken
        oMail.To = .Fields("Email_Adresse").Value    'Empfänger einfügen
             
             
        'Jetzt die Anrede im E-Mailtext ergänzen
        Select Case .Fields("Pers_Geschlecht")

               Case Is = 10
                         oMail.HTMLBody = Replace(oMail.HTMLBody, "###Anrede###", "Lieber")
                  
               Case Is = 20
                         oMail.HTMLBody = Replace(oMail.HTMLBody, "###Anrede###", "Liebe")
               
               Case Else
                    oMail.HTMLBody = Replace(oMail.HTMLBody, "###Anrede###", "Liebe(r)")

               End Select
        
        'Jetzt den Namen im E-Mailtext ergänzen
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Pers_Vorname###", .Fields("Pers_Vorname").Value)
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Vorname###", .Fields("Pers_Vorname").Value)
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Pers_Nachname###", .Fields("Pers_Nachname").Value)
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Nachname###", .Fields("Pers_Nachname").Value)
        
        'Jetzt die E-Mailadresse im E-Mailtext ergänzen
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Email_Adresse###", .Fields("Email_Adresse").Value)
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###E-Mailadresse###", .Fields("Email_Adresse").Value)
        oMail.HTMLBody = Replace(oMail.HTMLBody, "###Email###", .Fields("Email_Adresse").Value)
             
        'E-Mail sofort verschicken oder anzeigen
        If bEmailSofortVersenden = True Then
           If Testlauf_Mail(oMail) = True Then oMail.send
           Else
           Call Mail_anzeigen(oMail)
           End If
        
        Set oMail = Nothing
        
        'Erfolgsmeldung im Direktbereich ausgeben
        'Debug.Print "Email an folgenden Empfänger gesendet: " & .fields("Email_Adresse").Value
        intZähler = intZähler + 1
        
sprWeiter:
        
        
        .MoveNext
        Loop
     
     .Close
     
     End With
     
     
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurde(n) " & intZähler & " Email(s) erfolgreich versandt!", 0, True, False)
     
     
Set rst = Nothing


'Variablen zurücksetzen
strEmailanhang(1) = ""
strEmailanhang(2) = ""
strBetreffzeileInhalt = ""
strAnredeInhalt = ""
strEmailBodyText = ""
strEmailBodyTextTemp = ""



Funktion_Vorlage_Emailversand_Einzeln = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Funktionen_Modul", "Funktion_Vorlage_Emailversand_Einzeln", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Vorlage_Emailversand_BCC
' Autor           : Stefan
' Datum           : ?
' Letzte Änderung : 20.01.2020
' Beschreibung    : Funktion zum Versand von Newslettern mit Vorlage & BCC
'------------------------------------------------------------------------------------------
'
Function Funktion_Vorlage_Emailversand_BCC(strEmailvorlage As String, bEmailSofortVersenden As Boolean) As Boolean

On Error GoTo sprFehler

Dim strEmailVER As String

Dim rst As DAO.Recordset
Dim oApp As Object
Dim oMail As Object
Dim oAccount As Object

Dim strEmailadresseEmpfänger As String
Dim strEmailBodyTextTemp As String

Dim intZähler As Integer
Dim intÜberprüfungszähler As Integer

strEmailadresseEmpfänger = ""


intZähler = 0
intÜberprüfungszähler = 0

'Emailadresse holen
strEmailVER = TempVars("DE_VER_Email").Value

'Outlook öffnen
Set oApp = Outlook_öffnen



'Jetzt ein neues Email anhand der Vorlage erstellen
Set oMail = oApp.CreateItemFromTemplate(strEmailvorlage)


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
            
       Case Else
            Funktion_Vorlage_Emailversand_BCC = False
            
       End Select
        
        
        
With rst
        
     'Warnung ausgeben, falls keine Datensätze gefunden wurden
     If .EOF Then
        Meldung "Fehler: Keine Datensätze ausgewählt!", vbExclamation
        GoTo sprFehler
        End If
          
          
        
          
          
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
        
        'Die Emailempfänger eintragen - jeweils bei 500 die Empfänger überprüfen, damit die Textzeile nicht zu lang wird
        If intÜberprüfungszähler < 500 Then
           oMail.BCC = oMail.BCC & "; " & .Fields("Email_Adresse").Value
           intÜberprüfungszähler = intÜberprüfungszähler + 1
           
           Else
           
           oMail.BCC = oMail.BCC & "; " & .Fields("Email_Adresse").Value
           oMail.Resolve
           intÜberprüfungszähler = 0
           End If
        



        
sprWeiter:
        
        'Zähler um eines hochsetzen
        intZähler = intZähler + 1
        
        .MoveNext
        
        Loop
     
     .Close
     
     End With
     






'E-Mail zusammenstellen und verschicken
oMail.To = strEmailVER    'Den Verband selbst als Empfänger des BCC-E-Mails einfügen
     
     
     
'Prüfen, ob das Email direkt versandt werden soll
If bEmailSofortVersenden = True Then
   If Testlauf_Mail(oMail) = True Then oMail.send
   
   'Erfolgsmeldung ausgeben
   Meldung "Das Email wurde erfolgreich an " & intZähler & " Empfänger (als BCC) versandt!", vbInformation
 
   Else
   
   Call Mail_anzeigen(oMail)
   
   End If




Set oMail = Nothing
Set rst = Nothing

'Variablen zurücksetzen
strEmailanhang(1) = ""
strEmailanhang(2) = ""
strBetreffzeileInhalt = ""
strAnredeInhalt = ""
strEmailBodyText = ""
strEmailBodyTextTemp = ""


'Funktion erfolgreich durchgeführt
Funktion_Vorlage_Emailversand_BCC = True


Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Funktionen_Modul", "Funktion_Vorlage_Emailversand_BCC")
   End If
Set oMail = Nothing
Set rst = Nothing

Funktion_Vorlage_Emailversand_BCC = False


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Kontakt_eintragen
' Autor           : Stefan
' Datum           : ?
' Letzte Änderung : 20.01.2020
' Beschreibung    : Funktion zum Eintragen eines Kontakts in Outlook
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Kontakt_eintragen(intPers_ID As Integer, strVornameTemp As String, strNachnameTemp As String, _
                                           bVersand As Boolean, intErfolgsmeldung As Integer) As Boolean

Dim strEmailtextTemp As String

Dim oApp As Object
Dim oAccount As Object
Dim oContact As Object
Dim oMail As Object
Dim rst As DAO.Recordset


Const olContactItem = 2


On Error GoTo sprFehler


'Prüfen, ob Outlook installiert ist - falls nicht, aussteigen
If DLookup("Office_Outlook", "Officeversionen", "Office_ID=1") = 0 Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Offensichtlich ist Outlook nicht installiert. Daher kann auch kein Kontakt erstellt werden!", 1, True, False, vbExclamation, "Outlook ist nicht installiert")
   Funktion_Kontakt_eintragen = True
   Exit Function
   End If


'Rückfragen, ob wirklich ein Kontakt erstellt werden soll
If intErfolgsmeldung > 0 Then
   Select Case Meldung("Wollen Sie wirklich einen neuen Kontakt für " & strVornameTemp & " " & strNachnameTemp & " erstellen?", vbQuestion + vbYesNo, "Outlook-Kontakt erstellen")

          Case vbNo
               Funktion_Kontakt_eintragen = False
               Exit Function
            
          End Select
   End If


'Beginn des Emailtextes zusammenstellen
strEmailtextTemp = "Hallo," & vbCrLf & vbCrLf & "hier sind die Kontaktdaten von "
                   

'Outlook öffnen / holen
Set oApp = Outlook_öffnen

Set oContact = oApp.CreateItem(olContactItem)


Set rst = SPRecordset("Prod_Bericht_Person_Listen", 1, intPers_ID, 300)


'Recordset öffnen und Person aus der Übersicht holen
With rst
     
     If Not IsNull(.Fields("Pers_Nachname").Value) Then
        oContact.LastName = .Fields("Pers_Nachname").Value
        End If
        
     If Not IsNull(.Fields("Pers_Vorname").Value) Then
        oContact.FirstName = .Fields("Pers_Vorname").Value
        strEmailtextTemp = strEmailtextTemp & oContact.FirstName & " " & oContact.LastName & ":" & vbCrLf & vbCrLf
        strEmailtextTemp = strEmailtextTemp & oContact.FirstName & " " & oContact.LastName & vbCrLf
        End If
        
     'Das Geburtsdatum nur bei einer lokalen Speicherung eintragen
     If bVersand = False And Not IsNull(.Fields("Pers_Geburtsdatum").Value) Then
        oContact.Birthday = .Fields("Pers_Geburtsdatum").Value
        End If
     
     If Not IsNull(.Fields("Adr_Straße").Value) Then
        oContact.HomeAddressStreet = .Fields("Adr_Straße").Value & " " & .Fields("Adr_Nr_von").Value
        strEmailtextTemp = strEmailtextTemp & oContact.HomeAddressStreet & vbCrLf
        End If
        
     If Not IsNull(.Fields("Adr_PLZ").Value) Then
        oContact.HomeAddressPostalCode = .Fields("Adr_PLZ").Value
        strEmailtextTemp = strEmailtextTemp & oContact.HomeAddressPostalCode & " "
        End If
        
     If Not IsNull(.Fields("Adr_Ort").Value) Then
        oContact.HomeAddressCity = .Fields("Adr_Ort").Value
        strEmailtextTemp = strEmailtextTemp & oContact.HomeAddressCity & vbCrLf
        End If
        
     If Not IsNull(.Fields("Adr_Land").Value) Then
        oContact.HomeAddressCountry = .Fields("Adr_Land").Value
        If oContact.HomeAddressCountry <> "Deutschland" Then
           strEmailtextTemp = strEmailtextTemp & oContact.HomeAddressCountry & vbCrLf & vbCrLf
           Else
           strEmailtextTemp = strEmailtextTemp & vbCrLf
           End If
        End If
        
     If Not IsNull(.Fields("Email_Adresse").Value) Then
        oContact.Email1Address = .Fields("Email_Adresse").Value
        strEmailtextTemp = strEmailtextTemp & "E-Mailadresse: " & oContact.Email1Address & vbCrLf & vbCrLf
        End If
        
     If Not IsNull(.Fields("Tel_Rufnummer").Value) Then
        oContact.HomeTelephoneNumber = "(" & .Fields("Tel_Vorwahl").Value & ") " & .Fields("Tel_Rufnummer").Value
        strEmailtextTemp = strEmailtextTemp & "Telefon: " & oContact.HomeTelephoneNumber & vbCrLf
        End If
     
     If Not IsNull(.Fields("Handy_Rufnummer").Value) Then
        oContact.MobileTelephoneNumber = "(" & .Fields("Handy_Vorwahl").Value & ") " & .Fields("Handy_Rufnummer").Value
        strEmailtextTemp = strEmailtextTemp & "Handy: " & oContact.MobileTelephoneNumber & vbCrLf
        End If
      
     'Informationen über den Eintrag schreiben
     oContact.body = "Eintrag aus Munus exportiert." & vbCrLf & "Erstellt am " & Format(Date, "dd.mm.yyyy") & " um " & _
                     Format(Time, "hh:mm") & " Uhr durch " & Benutzername
          
     'Emailtext komplettieren
     strEmailtextTemp = strEmailtextTemp & vbCrLf & vbCrLf & "Viele Grüße" & vbCrLf & vbCrLf & _
                        Benutzername & vbCrLf & _
                        TempVars("Benutzer_Funktion").Value
          
          
          
     'Falls der Kontakt als E-Mailanhang verschickt werden soll, dann jetzt eine E-Mail erstellen
     If bVersand = True Then

        'Jetzt ein neues Email erstellen - 0 = olMailItem
        Set oMail = oApp.CreateItem(0)


        'Jetzt das richtige Konto zum Emailversand einstellen
        On Error Resume Next   'Mailkonto: je nach Outlook-Version nicht abfragbar
        For Each oAccount In oApp.Session.Accounts
            
            'Code zuletzt geändert am: 18.04.2020
            If oAccount.DisplayName = TempVars("DE_VER_Email").Value Then
               Set oMail.SendUsingAccount = oAccount
               GoTo sprAccountBestimmt
               End If
       
            Next oAccount
    
    
        'Das Verbands-Emailaccount ist nicht eingerichtet - Fehlermeldung ausgeben
        Debug.Print "Emailaccount " & TempVars("DE_VER_Email").Value & " offensichtlich nicht eingerichtet!"
    
    
        'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:
On Error GoTo sprFehler


        'Accountobjekt zurücksetzen
        Set oAccount = Nothing
        
        'Kontaktdaten zwischenspeichern
        oContact.Save

        'Mail zusammenstellen und verschicken
        oMail.Subject = "Kontaktdaten von " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value
        oMail.Attachments.Add oContact
        oMail.body = strEmailtextTemp
        Call Mail_anzeigen(oMail)             'Nachricht anzeigen
     
        Set oApp = Nothing
        Set oMail = Nothing
          
          
        'Den unnötig gewordenen Kontakt wieder löschen
        oContact.Delete
          
        Else
          
        'Neuen Kontakt anzeigen und speichern
        oContact.Display
        oContact.Save
          
        Call Erfolgsmeldung(4, "Die Person wurde erfolgreich als Outlook-Kontakt eingetragen!", 0, True, False, vbInformation, "Outlook-Kontakt eingetragen")
          
        End If

     
     .Close
     End With


Funktion_Kontakt_eintragen = True

Set rst = Nothing
Set oApp = Nothing
Set oContact = Nothing

Exit Function





sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Funktion_Kontakt_eintragen")

Funktion_Kontakt_eintragen = False

Set rst = Nothing
Set oApp = Nothing
Set oContact = Nothing

Exit Function


End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_Fahrtkostenabrechnung_erstellen
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 07.10.2021
' Beschreibung    : Funktion, um mit Winword eine Fahrtkostenabrechnung zu erstellen
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Fahrtkostenabrechnung_erstellen(intPers_ID As Integer, bWordSchließen As Boolean) As Boolean

Dim rst As DAO.Recordset
Dim strTemp As String
Dim strSpeicherpfadWord As String
Dim WordObj As Object
Dim WordDoc As Object

Const wdSaveChanges As Long = -1

'Variablen leeren
strSpeicherpfadWord = ""
strTemp = ""


On Error GoTo sprFehler


'Prüfen, ob die Word Vorlage vorhanden ist
If Dir$(Application.CurrentProject.Path & "\" & "Verband Fahrtkostenabrechnung.dotx") = "" Then
   Meldung "Folgende Word-Dokumentvorlage wird benötigt, wurde unter dem Pfad aber nicht gefunden:" & vbCrLf & vbCrLf & _
          Application.CurrentProject.Path & "\" & "Verband Fahrtkostenabrechnung.dotx"
   Exit Function
   End If


'Jetzt Winword öffnen
Set WordObj = CreateObject("Word.Application.15")
WordObj.visible = True
WordObj.Documents.Add Template:=Application.CurrentProject.Path & "\" & "Verband Fahrtkostenabrechnung.dotx", _
                      NewTemplate:=False

Set WordDoc = WordObj.ActiveDocument


'Den Recordset mit Daten füllen
Set rst = SPRecordset("Prod_Aufruf_Person_Übersicht", 1, intPers_ID)


'Adresse und Brieftext eintragen
With rst
          
     
     'Namen eintragen
     If Not IsNull(.Fields("Pers_Vorname").Value) And Not IsNull(.Fields("Pers_Nachname").Value) Then
        WordDoc.FormFields("Name").result = .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value
        
        'Gleich noch den Speicherpfad festlegen
        strSpeicherpfadWord = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd") & " Fahrtkostenabrechnung " & .Fields("Pers_Nachname").Value & _
                                                                                 " " & .Fields("Pers_Vorname").Value & ".docx"
        End If
     
     'Anschrift eintragen
     If Not IsNull(.Fields("Adr_Straße").Value) And Not IsNull(.Fields("Adr_Ort").Value) Then
        strTemp = ""
        If Not IsNull(.Fields("Adr_Straße").Value) Then strTemp = strTemp & .Fields("Adr_Straße").Value & " "
        If Not IsNull(.Fields("Adr_Nr_von").Value) Then strTemp = strTemp & .Fields("Adr_Nr_von").Value
        If Not IsNull(.Fields("Adr_Buchstabe").Value) Then
           strTemp = strTemp & .Fields("Adr_Buchstabe").Value & ", "
           Else
           strTemp = strTemp & ", "
           End If
        If Not IsNull(.Fields("Adr_PLZ").Value) Then strTemp = strTemp & .Fields("Adr_PLZ").Value & " "
        If Not IsNull(.Fields("Adr_Ort").Value) Then strTemp = strTemp & .Fields("Adr_Ort").Value
        End If
      
     WordDoc.FormFields("Anschrift").result = strTemp
     strTemp = ""

     'Bank eintragen
     If Not IsNull(.Fields("Kto_Bank").Value) Then
        WordDoc.FormFields("Bank").result = .Fields("Kto_Bank").Value
        End If

     'Kontonummer bzw. IBAN eintragen
     If Not IsNull(.Fields("Kto_IBAN").Value) Then
        WordDoc.FormFields("IBAN").result = .Fields("Kto_IBAN").Value
        End If

     'Ort vor Unterschrift eintragen
     If Not IsNull(.Fields("Adr_Ort").Value) Then
        WordDoc.FormFields("Ort").result = .Fields("Adr_Ort").Value
        End If

     'Datum eintragen
     WordDoc.FormFields("Datum_Unterschrift").result = Format(Date, "dd.mm.yyyy")
     
     .Close
     
     End With


'Jetzt das Wordformular abspeichern
WordObj.ActiveDocument.SaveAs strSpeicherpfadWord

'Erfolgsmeldung ausgeben
Meldung "Die Fahrtkostenabrechnung wurde erfolgreich erstellt und unter" & vbCrLf & vbCrLf & _
       strSpeicherpfadWord & vbCrLf & vbCrLf & "gespeichert." & vbCrLf & vbCrLf & _
       "Angaben über den Fahrtgrund und die Fahrtkilometer müssen ggf. noch per Hand eingetragen werden.", vbInformation


'Schließen, falls gewünscht
If bWordSchließen = True Then
   WordObj.ActiveDocument.Close wdSaveChanges
   WordObj.Quit
   End If
   
   
Set rst = Nothing
Set WordObj = Nothing
Set WordDoc = Nothing

Funktion_Fahrtkostenabrechnung_erstellen = True


On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing
Set WordObj = Nothing
Set WordDoc = Nothing

Funktion_Fahrtkostenabrechnung_erstellen = False


Call Fehler("Funktionen_Modul", "Funktion_Fahrtkostenabrechnung_erstellen", 0, Err.Description)


End Function



'*****************************************************************
'***   u)  Funktion, um zu prüfen, ob ein Verzeichnis besteht  ***
'*****************************************************************

Public Function Funktion_DirExists(Path As String) As Boolean
  
'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next
    
Funktion_DirExists = CBool(GetAttr(Path) And vbDirectory)
  
On Error GoTo 0

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Bibeltexte_einlesen
' Beschreibung   : Liest Bibeltexte aus einer Textdatei ein (Aufruf über das Menüband).
'                  Format: Tabulator-getrennt, erste Zeile = Spaltenüberschriften,
'                  7 Spalten  Datum, Wochentag, Sonntag, Vers, Text, Vers2, Text2
'                  oder 3 Spalten  Datum, Vers, Text.
'                  Kodierung UTF-8 (mit BOM) oder Windows-1252. Ein vorhandener Text für
'                  dasselbe Datum wird ersetzt. Ungültige Zeilen werden übersprungen.
'                  Für Tage ohne eigenen Text gelten die Standardtexte des Jahres 2000.
'---------------------------------------------------------------------------------------
'
Public Sub Bibeltexte_einlesen()

Dim fDialog As Office.FileDialog
Dim strDatei As String
Dim strInhalt As String
Dim varZeilen As Variant
Dim varSpalten As Variant
Dim strFeld(6) As String
Dim lngZeile As Long
Dim lngEingelesen As Long
Dim lngÜbersprungen As Long
Dim i As Integer

On Error GoTo sprFehler

Set fDialog = Application.FileDialog(msoFileDialogFilePicker)
With fDialog
     .AllowMultiSelect = False
     .Title = "Datei mit Bibeltexten auswählen"
     .InitialFileName = Application.CurrentProject.Path & "\"
     .Filters.Clear
     .Filters.Add "Textdateien", "*.txt;*.tsv;*.csv"
     If .Show = True Then strDatei = CStr(.SelectedItems(1))
     End With

If strDatei = "" Then Exit Sub

If Meldung("Bibeltexte aus" & vbCrLf & strDatei & vbCrLf & "einlesen? Vorhandene Texte für dieselben Tage werden ersetzt.", _
          vbQuestion + vbYesNo, "Bibeltexte einlesen") <> vbYes Then Exit Sub

strInhalt = Textdatei_lesen(strDatei)
varZeilen = Split(Replace(strInhalt, vbCrLf, vbLf), vbLf)

DoCmd.Hourglass True

'Erste Zeile enthält die Spaltenüberschriften
For lngZeile = 1 To UBound(varZeilen)

    If Trim$(varZeilen(lngZeile)) <> "" Then

       varSpalten = Split(varZeilen(lngZeile), vbTab)
       Erase strFeld

       Select Case UBound(varSpalten)
              Case Is >= 6
                   For i = 0 To 6
                       strFeld(i) = Trim$(varSpalten(i))
                   Next i
              Case 2
                   strFeld(0) = Trim$(varSpalten(0))
                   strFeld(3) = Trim$(varSpalten(1))
                   strFeld(4) = Trim$(varSpalten(2))
              Case Else
                   strFeld(0) = ""
              End Select

       If IsDate(strFeld(0)) And strFeld(4) <> "" Then
          If SPAktionsabfrage("Prod_Insert_Bibeltext", 1, Format(CDate(strFeld(0)), "YYYYMMDD"), _
                              SQL_Text(strFeld(1), 15), SQL_Text(strFeld(2), 100), SQL_Text(strFeld(3), 30), _
                              SQL_Text(strFeld(4), 500), SQL_Text(strFeld(5), 30), SQL_Text(strFeld(6), 500)) > 0 Then
             lngEingelesen = lngEingelesen + 1
             Else
             lngÜbersprungen = lngÜbersprungen + 1
             End If
          Else
          lngÜbersprungen = lngÜbersprungen + 1
          End If

       End If

Next lngZeile

DoCmd.Hourglass False

Call Erfolgsmeldung(13, lngEingelesen & " Bibeltexte eingelesen" & _
                    IIf(lngÜbersprungen > 0, ", " & lngÜbersprungen & " Zeilen übersprungen (ungültiges Datum oder kein Text).", "."), _
                    1, True, False, vbInformation, "Bibeltexte einlesen")

On Error GoTo 0
Exit Sub

sprFehler:
DoCmd.Hourglass False
Call Fehler("Funktionen_Modul", "Bibeltexte_einlesen", 0, Err.Description)

End Sub


'Text für die Übergabe an eine gespeicherte Prozedur auf die Feldlänge begrenzen
'(Hochkommas verdoppelt SPAktionsabfrage bereits selbst)
Private Function SQL_Text(ByVal strText As String, ByVal intLänge As Integer) As String
SQL_Text = Left$(strText, intLänge)
End Function


'Textdatei lesen: UTF-8, wenn die Datei mit einer UTF-8-Kennung (BOM) beginnt, sonst Windows-1252
Private Function Textdatei_lesen(ByVal strDatei As String) As String
On Error GoTo sprFehler


Dim st As Object
Dim bytAnfang() As Byte

Set st = CreateObject("ADODB.Stream")
st.Type = 1                 'adTypeBinary
st.Open
st.LoadFromFile strDatei
If st.Size >= 3 Then
   bytAnfang = st.Read(3)
   st.Position = 0
   End If
st.Type = 2                 'adTypeText
If st.Size >= 3 Then
   If bytAnfang(0) = &HEF And bytAnfang(1) = &HBB And bytAnfang(2) = &HBF Then
      st.Charset = "utf-8"
      Else
      st.Charset = "windows-1252"
      End If
   Else
   st.Charset = "windows-1252"
   End If
Textdatei_lesen = st.ReadText
st.Close
If Left$(Textdatei_lesen, 1) = ChrW(65279) Then Textdatei_lesen = Mid$(Textdatei_lesen, 2)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Textdatei_lesen")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Linkaufruf
' Autor          : Stefan
' Datum          : 04.12.2018
' Beschreibung   : Ruft den übergebenen Link mit dem Standardbrowser auf
'---------------------------------------------------------------------------------------
'
Function Linkaufruf(strLink As Variant, Optional intKodierung As Integer = 1) As Boolean

Dim wshshell As Object


On Error GoTo sprFehler


'Leerzeichen entfernen
strLink = URLEncode(CNullString(strLink), False, False, True, intKodierung)


Set wshshell = CreateObject("WScript.Shell")

wshshell.Run strLink


Linkaufruf = True


Exit Function



sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Linkaufruf")
Linkaufruf = False

End Function


'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_ACCDE_erstellen
' Autor           : Stefan
' Datum           :
' Letzte Änderung :
' Beschreibung    : Funktion zum Erzeugen einer ACCDE-Version der Datenbank
'---------------------------------------------------------------------------------------
'
Public Function Funktion_ACCDE_erstellen() As Boolean

Dim oFSO As Object
Dim strQuelle As String
Dim strZiel As String
Dim obj2 As Access.Application


On Error GoTo sprFehler

'Die aktuelle Datenbank speichern und kompilieren
Call SysCmd(504, 16483)

Set oFSO = CreateObject("Scripting.FileSystemObject")


strQuelle = CodeDb.Name & ".tmp"
oFSO.CopyFile CodeDb.Name, strQuelle, True

 
strZiel = VBA.Strings.Replace(strQuelle, ".mdb.tmp", ".mde")
strZiel = VBA.Strings.Replace(strZiel, ".accdb.tmp", ".accde")

'ACCDE erstellen
Set obj2 = GetObject("", "Access.Application")
obj2.SysCmd 603, strQuelle, strZiel
Set obj2 = Nothing

oFSO.DeleteFile strQuelle
Set oFSO = Nothing


Funktion_ACCDE_erstellen = True

Exit Function



sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Funktion_ACCDE_erstellen")
Funktion_ACCDE_erstellen = False

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Benutzername
' Autor          : Stefan
' Datum          : 26.08.2013
' Beschreibung   : Stellen den Benutzernamen des aktuell angemeldeten Benutzers zusammen
'---------------------------------------------------------------------------------------
'
Function Benutzername() As String


Benutzername = TempVars("Benutzer_Vorname").Value & " " & TempVars("Benutzer_Nachname").Value


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Benutzer_Klartext
' Datum          : 29.11.2026
' Beschreibung   : Liefert "Vorname Nachname" zu einer Benutzer-ID. Die Bearbeiterfelder
'                  (*_angelegt_durch, *_geändert_durch, *_online_durch, Benutzer der Logtabellen
'                  usw.) speichern die Benutzer-ID. Die Namen aller Benutzer (auch der inaktiven)
'                  werden einmal geladen und zwischengespeichert; eine unbekannte ID lädt die Liste
'                  einmal neu. Steht im Feld ein Text (z. B. aus der Zentraldatei), wird er
'                  unverändert zurückgegeben; ohne ID oder bei 0 ein leerer Text.
'---------------------------------------------------------------------------------------
'
Public Function Benutzer_Klartext(ByVal varBenutzer_ID As Variant) As String

Static colNamen As Collection
Dim rst As DAO.Recordset
Dim strSchlüssel As String
Dim bNeu As Boolean

On Error GoTo sprFehler


If IsNull(varBenutzer_ID) Or IsEmpty(varBenutzer_ID) Then Exit Function

If Not IsNumeric(varBenutzer_ID) Then
   Benutzer_Klartext = CStr(varBenutzer_ID)
   Exit Function
   End If

If CLng(varBenutzer_ID) <= 0 Then Exit Function

strSchlüssel = CStr(CLng(varBenutzer_ID))


sprLaden:
If colNamen Is Nothing Or bNeu = True Then
   Set colNamen = New Collection
   Set rst = SPRecordset("Prod_Aufruf_Benutzer", 1, Null, 1)
   Do While Not rst.EOF
      colNamen.Add Trim$(Nz(rst.Fields("Benutzer_Vorname").Value, "") & " " & Nz(rst.Fields("Benutzer_Nachname").Value, "")), CStr(rst.Fields("Benutzer_ID").Value)
      rst.MoveNext
      Loop
   rst.Close
   Set rst = Nothing
   End If


'Bewusst ohne Fehlermeldung: eine unbekannte ID ist kein Fehler (z. B. neuer Benutzer, gelöschter Benutzer)
On Error Resume Next
Benutzer_Klartext = colNamen(strSchlüssel)
If Err.Number <> 0 Then
   Err.Clear
   On Error GoTo sprFehler
   If bNeu = False Then
      bNeu = True
      GoTo sprLaden
      End If
   Benutzer_Klartext = "Benutzer " & strSchlüssel
   End If
On Error GoTo sprFehler


Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Benutzer_Klartext")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Benutzerfeld
' Datum          : 29.11.2026
' Beschreibung   : Wahr, wenn ein Feld einen Bearbeiter (Benutzer-ID) enthält
'---------------------------------------------------------------------------------------
'
Public Function Benutzerfeld(ByVal strFeld As String) As Boolean

Benutzerfeld = strFeld Like "*_angelegt_durch" Or strFeld Like "*_geändert_durch" Or _
               strFeld Like "*_online_durch" Or strFeld Like "*_importiert_durch" Or _
               strFeld Like "*_bearbeitet_durch" Or strFeld Like "*_Link_letzte_Abfrage_durch" Or _
               strFeld = "Versand_durch" Or strFeld Like "Log*_Benutzer"

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : BenutzerID
' Autor          : Stefan
' Datum          : 09.06.2017
' Beschreibung   : Gibt die Benutzer_ID zurück
'---------------------------------------------------------------------------------------
'
Function BenutzerID() As Integer

On Error GoTo sprFehler

BenutzerID = TempVars("Benutzer_ID").Value

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "BenutzerID")
BenutzerID = 0

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Tagesdatum
' Autor          : Stefan
' Datum          : 25.09.2013
' Beschreibung   : Gibt das aktuelle Tagesdatum zurück
'---------------------------------------------------------------------------------------
'
Function Tagesdatum() As String

Tagesdatum = Format(Date, "dd.mm.yyyy")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Tagesdatum im SQL-lesbaren Format
' Autor          : Stefan
' Datum          : 25.09.2013
' Beschreibung   : Gibt das aktuelle Tagesdatum zurück
'---------------------------------------------------------------------------------------
'
Function Datum() As String

Datum = Format(Date, "YYYYMMDD")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Filterdatum
' Autor          : Stefan
' Datum          : 28.09.2016
' Beschreibung   : Formatiert das übergebene Datum in das Access-Format für Filter
'---------------------------------------------------------------------------------------
'
Function Filterdatum(dDatum As Date) As String
On Error GoTo sprFehler


If IsDate(dDatum) = False Then
   Exit Function
   End If


Filterdatum = Format(dDatum, "\#yyyy-mm-dd\#")

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Filterdatum")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SQLDatum
' Autor          : Stefan
' Datum          : 25.11.2015
' Beschreibung   : Formatiert ein Datum in SQL-lesbare Form
'---------------------------------------------------------------------------------------
'
Function SQLDatum(dDatum As Variant) As Variant
On Error GoTo sprFehler



If IsDate(dDatum) = False Then
   SQLDatum = Null
   Exit Function
   End If


SQLDatum = Format(dDatum, "YYYYMMDD")

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "SQLDatum")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SQLZeit
' Datum          : 03.12.2026
' Beschreibung   : Gibt eine Uhrzeit als Text "hh:mm" für die Übergabe an den SQL Server
'                  zurück (Parameter vom Typ time); leere oder ungültige Werte ergeben Null.
'                  Ein Datum allein (ohne Uhrzeit) ergibt 00:00.
'---------------------------------------------------------------------------------------
'
Function SQLZeit(dZeit As Variant) As Variant
On Error GoTo sprFehler


If IsDate(dZeit) = False Then
   SQLZeit = Null
   Exit Function
   End If


SQLZeit = Format(CDate(dZeit), "hh:nn")

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "SQLZeit")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : CBolJaNein
' Autor          : Stefan
' Datum          : 07.01.2015
' Beschreibung   : Erzeugt aus einem Boolschen Wert ein "Ja" oder "Nein"
'---------------------------------------------------------------------------------------
'
Function CBolJaNein(varPrüfinhalt As Variant) As String

'Bewusst ohne Fehlermeldung: Umwandlung, ungültiger Wert ergibt Standardwert
On Error Resume Next

If varPrüfinhalt = True Then
   CBolJaNein = "Ja"
   Else
   CBolJaNein = "Nein"
   End If


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : CIntNull
' Autor          : Stefan Bauer
' Datum          : 29.09.2013
' Beschreibung   : Prüft den Inhalt und konvertiert ihn bei Nullwert zu 0
'---------------------------------------------------------------------------------------
'
Function CIntNull(varPrüfinhalt As Variant) As Long

'Bewusst ohne Fehlermeldung: Umwandlung, ungültiger Wert ergibt 0
On Error Resume Next

If IsNull(varPrüfinhalt) = True Or IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = vbNullString Then
   CIntNull = 0
   Else
   CIntNull = CLng(varPrüfinhalt)
   End If

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : CIntOderNull
' Autor          : Stefan
' Datum          : 08.03.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function CIntOderNull(varPrüfinhalt As Variant) As Variant

'Bewusst ohne Fehlermeldung: Umwandlung, ungültiger Wert ergibt Null
On Error Resume Next

'Bei Leerwerten eine Null übergeben
If IsNull(varPrüfinhalt) = True Or IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = vbNullString Then
   CIntOderNull = Null
   Exit Function
   End If
   
   
'Sonst den Integer-Wert zurückgeben
CIntOderNull = CLng(varPrüfinhalt)
   

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : CVarNull
' Autor          : Stefan
' Datum          : 07.04.2015
' Beschreibung   : Prüft den Inhalt - konvertiert bei Nullwert zu 0, bei Zahlen zu Numeric
'---------------------------------------------------------------------------------------
'
Function CVarNull(varPrüfinhalt As Variant) As Variant

'Bewusst ohne Fehlermeldung: Umwandlung, ungültiger Wert ergibt Null
On Error Resume Next

'Leerwerte in 0 konvertieren
If IsNull(varPrüfinhalt) = True Or IsEmpty(varPrüfinhalt) = True Then
   CVarNull = 0
   Exit Function
   End If
   
'Zahlenwerte in Zahlen konvertieren
If IsNumeric(varPrüfinhalt) = True Then
   CVarNull = CInt(varPrüfinhalt)
   Exit Function
   End If
      
'Datumswerte in Datum konvertieren
If IsDate(varPrüfinhalt) = True Then
   CVarNull = CDate(varPrüfinhalt)
   Exit Function
   End If
      
'Die restlichen Werte in String konvertieren
CVarNull = CStr(varPrüfinhalt)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : CNull
' Autor          : Stefan Bauer
' Datum          : 15.11.2013
' Beschreibung   : Prüft den Inhalt und konvertiert ihn bei leeren Inhalten zu Null
'---------------------------------------------------------------------------------------
'
Function CNull(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Then
   CNull = Null
   Else
   CNull = varPrüfinhalt
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNull")

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : CNull_gedreht
' Autor          : Stefan
' Datum          : 28.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function CNull_gedreht(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = -1 Then
   CNull_gedreht = Null
   Else
   CNull_gedreht = varPrüfinhalt
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNull_gedreht")

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : CNullInt
' Autor          : Stefan Bauer
' Datum          : 07.12.2013
' Beschreibung   : Prüft den Inhalt - leere Inhalte werden zu Null konvertiert
'                  Alle anderen Inhalte werden zu Zahlen konvertiert
'---------------------------------------------------------------------------------------
'
Function CNullInt(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   CNullInt = Null
   Else
   CNullInt = CInt(varPrüfinhalt)
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNullInt")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : CNullLong
' Autor          : Stefan Bauer
' Datum          : 11.04.2018
' Beschreibung   : Prüft den Inhalt - leere Inhalte werden zu Null konvertiert
'                  Alle anderen Inhalte werden zu Zahlen konvertiert
'---------------------------------------------------------------------------------------
'
Function CNullLong(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   CNullLong = Null
   Else
   CNullLong = CLng(varPrüfinhalt)
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNullLong")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : CNullDbl
' Autor          : Stefan
' Datum          : 07.09.2017
' Beschreibung   : Prüft den Inhalt - leere Inhalte werden zu Null konvertiert
'                  Alle anderen Inhalte werden zu Zahlen (Double) konvertiert
'---------------------------------------------------------------------------------------
'
Function CNullDbl(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or IsNull(varPrüfinhalt) = True Then
   CNullDbl = Null
   Else
   CNullDbl = CDbl(varPrüfinhalt)
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNullDbl")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : CNullBool
' Autor          : Stefan
' Datum          : 08.02.2015
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function CNullBool(varPrüfinhalt As Variant) As Boolean
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   CNullBool = False
   Else
   CNullBool = True
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
CNullBool = False
Call Fehler("Funktionen_Modul", "CNullBool")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : CNullString
' Autor          : Stefan Bauer
' Datum          : 24.11.2014
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function CNullString(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or IsNull(varPrüfinhalt) = True Then
   CNullString = vbNullString
   Else
   CNullString = CStr(varPrüfinhalt)
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CNullString")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : OhneSternchen
' Autor          : Stefan Bauer
' Datum          : 08.11.2014
' Beschreibung   : Löscht Sternchen aus Suchbegriffen
'---------------------------------------------------------------------------------------
'
Function OhneSternchen(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   Exit Function
   Else
   varPrüfinhalt = Replace(CStr(varPrüfinhalt), "*", "")
   varPrüfinhalt = Replace(CStr(varPrüfinhalt), "%", "")
   OhneSternchen = varPrüfinhalt
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "OhneSternchen")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : ProzentStattSternchen
' Autor          : Stefan
' Datum          : 04.04.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function ProzentStattSternchen(varPrüfinhalt As Variant) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = "" Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   Exit Function
   Else
   varPrüfinhalt = Replace(CStr(varPrüfinhalt), "*", "%")
   varPrüfinhalt = Replace(CStr(varPrüfinhalt), "%%", "%")
   ProzentStattSternchen = varPrüfinhalt
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "ProzentStattSternchen")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : SQLSuchstring
' Autor          : Stefan
' Datum          : 18.02.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function SQLSuchstring(varPrüfinhalt As Variant, Optional bMitAnführungsstrichen As Boolean = True) As Variant
On Error GoTo sprFehler


If IsEmpty(varPrüfinhalt) = True Or varPrüfinhalt = vbNullString Or varPrüfinhalt = 0 Or IsNull(varPrüfinhalt) = True Then
   Exit Function
   Else
   
   Select Case VarType(varPrüfinhalt)
          
          'Eine Zahl wurde übergeben
          Case Is = 2
               varPrüfinhalt = varPrüfinhalt
          
          'Ein String wurde übergeben
          Case Is = 8
               varPrüfinhalt = Replace(CStr(varPrüfinhalt), "*", "%")
               varPrüfinhalt = "%" & varPrüfinhalt & "%"
               varPrüfinhalt = Replace(CStr(varPrüfinhalt), "%%", "%")
               If bMitAnführungsstrichen = True Then varPrüfinhalt = "'" & varPrüfinhalt & "'"
               SQLSuchstring = varPrüfinhalt
          
          End Select
          
   

   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "SQLSuchstring")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : NurZahlen
' Autor          : Stefan Bauer
' Datum          : 21.10.2014
' Beschreibung   : Verhindert die Eingabe von Buchstaben und Sonderzeichen
'---------------------------------------------------------------------------------------
'
Function NurZahlen(intKeyCode As Integer) As Integer
On Error GoTo sprFehler


Select Case intKeyCode
       
       Case 8, 9, 13, 16 To 18, 35 To 40, 45, 46, 48 To 57, 91, 96 To 105, 112 To 123, 190
            NurZahlen = intKeyCode
       
       Case Else
            NurZahlen = 0
       
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "NurZahlen")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : isloaded
' Autor          : Stefan
' Datum          : 16.02.2015
' Beschreibung   : Prüft, ob ein Formular geladen ist
'---------------------------------------------------------------------------------------
'
Function isloaded(ByVal strFormName As String) As Boolean

Const conObjStateClosed = 0
Const conDesignView = 0

If SysCmd(acSysCmdGetObjectState, acForm, strFormName) <> conObjStateClosed Then
   If Forms(strFormName).CurrentView <> conDesignView Then
      isloaded = True
      End If
   End If
   

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : isEmail
' Autor          : Stefan
' Datum          : 01.05.2015
' Beschreibung   : Prüft, ob der Eingabewert eine gültige E-Mailadresse ist
'---------------------------------------------------------------------------------------
'
Function isEmail(strEmail_Adresse As Variant) As Boolean

        
On Error GoTo sprFehler
        
        
If IsNull(strEmail_Adresse) = True Then GoTo sprKeineEmailadresse
   
If strEmail_Adresse = vbNullString Then GoTo sprKeineEmailadresse
        
If InStr(strEmail_Adresse, "@") = 0 Then GoTo sprKeineEmailadresse
        
If InStr(strEmail_Adresse, ".") = 0 Then GoTo sprKeineEmailadresse
        
If InStr(strEmail_Adresse, ",") <> 0 Then GoTo sprKeineEmailadresse



isEmail = True
Exit Function


sprKeineEmailadresse:
isEmail = False


On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Funktionen_Modul", "isEmail", 0, Err.Description)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Formular_existiert
' Autor          : Stefan
' Datum          : 16.02.2015
' Beschreibung   : Prüft, ob ein Formular existiert
'---------------------------------------------------------------------------------------
'
Function Formular_existiert(strFormular As String) As Boolean

'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next
DoCmd.SelectObject acForm, strFormular, True

If Err <> 0 Then
   Formular_existiert = False
   Else
   Formular_existiert = True
   End If


End Function






'---------------------------------------------------------------------------------------
' Prozedur       : Feld_existiert
' Autor          : Stefan
' Datum          : 16.02.2015
' Beschreibung   : Prüft, ob ein Feld in einem Formular existiert
'---------------------------------------------------------------------------------------
'
Function Feld_existiert(strFormular As String, strFeld As String) As Boolean

Dim frm As Form
Dim ctl As control

Set frm = Application.Forms(strFormular)

'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next

Set ctl = frm.Controls(strFeld)

If Err.Number <> 0 Then
   Feld_existiert = False
   Else
   Feld_existiert = True
   End If


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Tabelle_existiert
' Autor          : Stefan
' Datum          : 24.05.2016
' Beschreibung   : Prüft, ob eine Tabelle vorhanden ist
'---------------------------------------------------------------------------------------
'
Function Tabelle_existiert(strTabelle As String) As Boolean

On Error GoTo sprFehler
    
Dim tdf As DAO.TableDef


Set tdf = CurrentDb.TableDefs(strTabelle)
Set tdf = Nothing

Tabelle_existiert = True

Exit Function


sprFehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "nicht vorhanden"
Tabelle_existiert = False
Set tdf = Nothing

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Abfrage_existiert
' Autor          : Stefan
' Datum          : 24.05.2016
' Beschreibung   : Prüft, ob eine Abfrage schon existiert
'---------------------------------------------------------------------------------------
'
Function Abfrage_existiert(strAbfrage As String) As Boolean

On Error GoTo sprFehler
    
Dim qdf As DAO.QueryDef


Set qdf = CurrentDb.QueryDefs(strAbfrage)
Set qdf = Nothing

Abfrage_existiert = True

Exit Function


sprFehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "nicht vorhanden"
Abfrage_existiert = False
Set qdf = Nothing
Err.Clear

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Abfragefeld_existiert
' Autor          : Stefan
' Datum          : 06.04.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Abfragefeld_existiert(strAbfrage As String, strFeld As String) As Boolean

Dim db As DAO.Database
Dim qd As DAO.QueryDef
Dim fd As DAO.Field
    
'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next


Set db = CurrentDb
Set qd = db.QueryDefs(strAbfrage)
    
For Each fd In qd.Fields
    If fd.Name = strFeld Then Abfragefeld_existiert = True
    Next


End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Excelexport
' Autor           : Stefan
' Datum           : 27.11.2014
' Letzte Änderung : 16.01.2020
' Beschreibung    : Erstellt aus einer bestehenden DAO-Abfrage eine Exceldatei
'------------------------------------------------------------------------------------------
'
Function Excelexport(strAbfragename, strDateiname As String, intErfolgsmeldung As Integer, Optional bAutofit As Boolean = False) As Boolean

On Error GoTo sprFehler

Dim oExcel As Object
Dim oWorkbook As Object
Dim oWorksheet As Object
 
 


'Erst einmal prüfen, ob die Datei schon besteht - falls ja, dann löschen
If Dir$(strDateiname) <> "" Then
   On Error GoTo sprDateiNichtLöschbar
   Kill strDateiname
   On Error GoTo sprFehler
   End If


'Jetzt exportieren
DoCmd.TransferSpreadsheet acExport, acSpreadsheetTypeExcel12Xml, strAbfragename, strDateiname, True, ""


'Ggf. noch Autofit und weitere Formatierungen durchführen
If bAutofit = True Then
   Set oExcel = CreateObject("Excel.Application")
   oExcel.Workbooks.Open strDateiname
   Set oWorkbook = oExcel.ActiveWorkbook
   Set oWorksheet = oWorkbook.ActiveSheet
  
   oWorksheet.Cells.EntireColumn.HorizontalAlignment = xlLeft
   oExcel.ActiveWindow.SplitColumn = 0
   oExcel.ActiveWindow.SplitRow = 1
   oExcel.ActiveWindow.FreezePanes = True
   oWorksheet.Rows("1:1").Font.Bold = True
   oWorksheet.Cells.EntireColumn.AutoFit
   oWorksheet.Cells.EntireRow.AutoFit
   oWorksheet.Range("A1").Select
   
   oWorkbook.Close savechanges:=True
   oExcel.Quit
   
   End If
 
 
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Ausgabe unter " & strDateiname & " gespeichert", 0, True, False, , , strDateiname)
 
Set oWorksheet = Nothing
Set oWorkbook = Nothing
Set oExcel = Nothing
 

Excelexport = True

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprDateiNichtLöschbar:

Set oWorksheet = Nothing
Set oWorkbook = Nothing
Set oExcel = Nothing

Call Erfolgsmeldung(2, "Die Datei '" & strDateiname & "' ist bereits vorhanden und kann nicht gelöscht werden. " & _
                       "Ggf. ist die Datei noch geöffnet?", 2, True, False)


Exit Function


sprFehler:

Excelexport = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "Excelexport", 0, Err.Description)



Set oWorksheet = Nothing
Set oWorkbook = Nothing
Set oExcel = Nothing



End Function



'------------------------------------------------------------------------------------------
' Prozedur        : XML_Export
' Autor           : Stefan
' Datum           : 10.06.2021
' Letzte Änderung : 10.06.2021
' Beschreibung    : Erstellt aus einer bestehenden DAO-Abfrage eine XML-datei
'------------------------------------------------------------------------------------------
'
Function XML_Export(strAbfragename, strDateiname As String, intErfolgsmeldung As Integer) As Boolean

On Error GoTo sprFehler
  
Dim strSQL As String
Dim qd As DAO.QueryDef



'Erst einmal prüfen, ob die Datei schon besteht - falls ja, dann löschen
If Dir$(strDateiname) <> "" Then
   On Error GoTo sprDateiNichtLöschbar
   Kill strDateiname
   On Error GoTo sprFehler
   End If


strSQL = "SELECT * FROM " & strAbfragename

Set qd = CurrentDb.CreateQueryDef(strAbfragename & "_Ausgabe", strSQL)

Application.ExportXML acExportQuery, strAbfragename & "_Ausgabe", strDateiname

DoCmd.DeleteObject acQuery, strAbfragename & "_Ausgabe"

 
'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Ausgabe unter " & strDateiname & " gespeichert", 0, True, False, , , strDateiname)
 
XML_Export = True

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprDateiNichtLöschbar:

Call Erfolgsmeldung(2, "Die Datei '" & strDateiname & "' ist bereits vorhanden und kann nicht gelöscht werden. " & _
                       "Ggf. ist die Datei noch geöffnet?", 2, True, False)


Exit Function


sprFehler:

XML_Export = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "XML_Export", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : RGB_Wert
' Autor          : Stefan Bauer
' Datum          : 11.10.2013
' Beschreibung   : Funktion um den Zahlenwert eines RGB-Wertes herauszufinden
'---------------------------------------------------------------------------------------
'
Function RGB_Wert(intRot As Long, intGrün As Long, intBlau As Long) As Long

On Error GoTo sprFehler

intGrün = 256 * intGrün
intBlau = 65536 * intBlau

RGB_Wert = intRot + intGrün + intBlau


Exit Function

sprFehler:
'Bewusst ohne Fehlermeldung: ungültige Farbangabe ergibt 0
RGB_Wert = 0

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Erfolgsmeldung
' Autor          : Stefan Bauer
' Datum          : 08.11.2014
' Beschreibung   : Gibt die Erfolgsmeldung in vordefinierten Tickerfenstern aus
'---------------------------------------------------------------------------------------
'
Sub Erfolgsmeldung(intErfolgsmeldung As Integer, strAusgabetext As String, _
                   Optional intWarnhinweis As Integer = 0, Optional bHinweiston As Boolean = True, _
                   Optional XXX_löschen_XXX As Boolean = False, _
                   Optional intMsgboxSymbol As Integer = 64, Optional strMsgboxHeader As String = vbNullString, _
                   Optional strSpeicherpfad As String)


Dim strAusgabetextFormatiert As String


On Error GoTo sprFehler

'Im Testlauf die Statusmeldungen mitschreiben (Meldefenster schreibt Meldung selbst mit)
If Testlauf_aktiv() = True And intErfolgsmeldung >= 2 Then Call Testlauf_Hinweis(strAusgabetext)



'Je nach Ausgabeziel Tickertext ausgeben
Select Case intErfolgsmeldung
       
       Case Is = -2
            Exit Sub
       
       Case Is = 0
            Exit Sub
       
       Case Is = 1, -1
            Meldung strAusgabetext, intMsgboxSymbol, strMsgboxHeader
       
       Case Else
            If isloaded("Hauptmenü") = True Then
               
               strAusgabetextFormatiert = Zeilenumbruch(strAusgabetext, 75)
                              
               Forms("Hauptmenü").Hinweistext.Caption = strAusgabetextFormatiert
               Forms("Hauptmenü").Ticker_sichtbar.Value = True
               
               If intWarnhinweis = -2 Then
                  On Error Resume Next
                  Forms("Hauptmenü").Ticker_sichtbar.Value = False
                  On Error GoTo sprFehler
                  End If
               
               If intWarnhinweis = -1 Then
                  If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
                  Forms("Hauptmenü").Ticker_Image.Value = "Info"
                  End If
               
               If intWarnhinweis = 0 Then
                  If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
                  Forms("Hauptmenü").Ticker_Image.Value = "AcceptInvitation"
                  End If
               
               If intWarnhinweis = 1 Then
                  If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
                  Forms("Hauptmenü").Ticker_Image.Value = "Info"
                  End If
               
               If intWarnhinweis = 2 Then
                  If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value <> 3 Then Call Play("a", 600)
                  Forms("Hauptmenü").Ticker_Image.Value = "ArrangeByImportance"
                  End If
               
               If intWarnhinweis = 3 Then
                  If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value <> 3 Then Call Play("azaz", 200)
                  Forms("Hauptmenü").Ticker_Image.Value = "AnimationTriggerAddMenu"
                  End If
               
               If intWarnhinweis <> -2 Then
                  Call Tickerverlauf_eintragen(Format(Date, "dd.mm.yyyy"), Format(Time, "HH:MM"), strAusgabetext, intWarnhinweis, CStr(intErfolgsmeldung), strSpeicherpfad)
                  End If
               
               On Error Resume Next
               gobjRibbon.Invalidate
               On Error GoTo sprFehler
               
               Else
               Exit Sub
               End If
                      
       End Select





On Error GoTo 0

Exit Sub


sprFehler:

Call Fehler("Funktionen_Modul", "Erfolgsmeldung", 0, Err.Description & vbCrLf & "intErfolgsmeldung: " & intErfolgsmeldung)

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Tickertext
' Autor          : Stefan Bauer
' Datum          : 14.11.2013
' Beschreibung   : Stellt den Tickertext für ein bestimmtes Formular ein
'---------------------------------------------------------------------------------------
'
Sub Tickertext(varAusgabefenster As Variant, strHinweistext As String, intWarnhinweis As Integer, _
               bHinweiston As Boolean, bFortschreibung As Boolean)


'Bewusst ohne Fehlermeldung: Hinweistext in der Oberfläche
On Error Resume Next


'Bei leerem Text auf unsichtbar schalten
If strHinweistext = vbNullString Then intWarnhinweis = -1


'Doppelte Zeilenumbrüche löschen
strHinweistext = Replace(strHinweistext, vbCrLf & vbCrLf, vbCrLf)


'Text einfügen - entweder fortschreiben oder überschreibend
If bFortschreibung = True Then
   varAusgabefenster.Caption = strHinweistext & vbCrLf & varAusgabefenster.Caption
   Else
   varAusgabefenster.Caption = strHinweistext
   End If


'Neutrale Textfarbe oder Warnhinweis
Select Case intWarnhinweis

       Case Is = -1
            varAusgabefenster.visible = True
            varAusgabefenster.ForeColor = 6050636 'Schriftfarbe dunkler Text
            varAusgabefenster.BackStyle = 0
            varAusgabefenster.BackColor = 16777215 'Hintergrund weiß
            varAusgabefenster.BorderColor = 16777215
            If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")

       Case Is = 0
            varAusgabefenster.visible = True
            varAusgabefenster.ForeColor = 6050636 'Schriftfarbe dunkler Text
            varAusgabefenster.BackStyle = 0
            varAusgabefenster.BackColor = 16777215 'Hintergrund weiß
            varAusgabefenster.BorderColor = 6050636
            If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
            
       Case Is = 1
            varAusgabefenster.visible = True
            varAusgabefenster.ForeColor = 255 'Schriftfarbe rot
            varAusgabefenster.BackStyle = 1
            varAusgabefenster.BackColor = 65535 'Hintergrund gelb
            varAusgabefenster.BorderColor = 255
            If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value <> 3 Then Call Play("a")
            
       Case Is = 2
            varAusgabefenster.visible = True
            varAusgabefenster.ForeColor = 255 'Schriftfarbe rot
            varAusgabefenster.BackStyle = 0
            varAusgabefenster.BackColor = 16777215 'Hintergrund weiß
            varAusgabefenster.BorderColor = 6050636
            If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value <> 3 Then Call Play("a", 600)
       
       Case Is = 3
            varAusgabefenster.visible = True
            varAusgabefenster.ForeColor = 16777215 'Schriftfarbe weiß
            varAusgabefenster.BackStyle = 1
            varAusgabefenster.BackColor = 255 'Hintergrund rot
            varAusgabefenster.BorderColor = 6050636
            If bHinweiston = True And TempVars("Benutzer_Hinweiston").Value <> 3 Then Call Play("azaz", 200)

              
       End Select
       
  

End Sub









'---------------------------------------------------------------------------------------
' Prozedur       : Tickerverlauf_eintragen
' Autor          : Stefan
' Datum          : 29.09.2015
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Tickerverlauf_eintragen(dDatum As Date, dUhrzeit As Date, strTickertext As String, intWarnhinweis As Integer, _
                            Optional strUrsprungsmenü As String = "", Optional strSpeicherpfad As String)

Dim strSQLTemp As String


On Error GoTo sprFehler


strTickertext = Replace(strTickertext, "'", """")


strSQLTemp = "INSERT INTO Tickerverlauf " & _
             "(Ticker_Datum, Ticker_Uhrzeit, Ticker_Text, Ticker_Warnhinweis, Ticker_Ursprungsmenü, Ticker_Dateiaufruf) " & _
             "VALUES ('" & dDatum & "', '" & dUhrzeit & "', '" & strTickertext & "', " & _
             intWarnhinweis & ", '" & strUrsprungsmenü & "', '" & strSpeicherpfad & "')"

CurrentDb.Execute strSQLTemp, dbSeeChanges + dbFailOnError




On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Funktionen_Modul", "Tickerverlauf_eintragen", 0, Err.Description)
End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : URLEncode
' Autor          : Stefan Bauer
' Datum          : 17.01.2014
' Beschreibung   : Prüft den Eingabetext und formatiert ihn passend im URL-Format um
'---------------------------------------------------------------------------------------
'
Public Function URLEncode(ByVal varEingabe As Variant, _
                          Optional bLeer_als_Plus As Boolean = False, _
                          Optional bOhneUmlaute As Boolean = False, _
                          Optional bLinkParameterIgnorieren As Boolean = False, _
                          Optional intKodierung As Integer = 1) As String
On Error GoTo sprFehler

Dim strEingabe As String

'Leere Datenbankfelder (Null) als leeren Text behandeln
strEingabe = Nz(varEingabe, "")



Dim intLänge_Eingabe As Long
Dim intZähler As Long
Dim intASC_Code As Integer
Dim strBuchstabe As String
Dim strLeer As String


intLänge_Eingabe = Len(strEingabe)


If intLänge_Eingabe > 0 Then

   ReDim strAusgabe(intLänge_Eingabe) As String
   
   
   If bLeer_als_Plus Then strLeer = "+" Else strLeer = "%20"
      
      For intZähler = 1 To intLänge_Eingabe
          
          strBuchstabe = Mid$(strEingabe, intZähler, 1)
          intASC_Code = Asc(strBuchstabe)
          
          
          Select Case intASC_Code
                 
                 
                 'Sonderbehandlung für Umlaute
                 Case 196, 214, 220, 223, 228, 246, 252
                      
                      If bOhneUmlaute = True Then
                         strAusgabe(intZähler) = strBuchstabe
                         Else
                         strAusgabe(intZähler) = Kodierung(intASC_Code, intKodierung)
                         End If
                      
                      
                 'Normale Buchstaben
                 Case 97 To 122, 65 To 90, 48 To 57, 45, 46, 95, 126
                      strAusgabe(intZähler) = strBuchstabe
                 
                 'Leerzeichen
                 Case 32
                      strAusgabe(intZähler) = strLeer
                 
                 '#-Zeichen
                 Case 35
                      strAusgabe(intZähler) = strBuchstabe
                 
                 'Und-Zeichen, Pluszeichen, Slash, Doppelpunkt, Istgleich, Fragezeichen
                 Case 38, 43, 47, 58, 61, 63
                      If bLinkParameterIgnorieren = True Then
                      strAusgabe(intZähler) = strBuchstabe
                      Else
                      strAusgabe(intZähler) = "%" & Hex(intASC_Code)
                      End If
                 
                 Case 0 To 15
                      strAusgabe(intZähler) = "%0" & Hex(intASC_Code)
                 
                 Case Else
                      strAusgabe(intZähler) = "%" & Hex(intASC_Code)
                 
                 End Select
          
          Next intZähler
      
      URLEncode = Join(strAusgabe, "")
   
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "URLEncode")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Kodierung
' Autor          : Stefan
' Datum          : 05.05.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Private Function Kodierung(intASC_Code As Integer, intKodierung As Integer) As String
On Error GoTo sprFehler



'ISO-8859-1
If intKodierung = 1 Then
   Kodierung = "%" & Hex(intASC_Code)
   End If



'UTF-8
If intKodierung = 2 Then

   Select Case intASC_Code
           
          Case Is = 196 'Ä
               Kodierung = "%C3%84"
               
          Case Is = 214 'Ö
               Kodierung = "%C3%96"
                
          Case Is = 220 'Ü
               Kodierung = "%C3%9c"
                
          Case Is = 228 'ä
               Kodierung = "%C3%A4"
               
          Case Is = 246 'ö
               Kodierung = "%C3%B6"
          
          Case Is = 252 'ü
               Kodierung = "%C3%BC"
               
          Case Is = 223 'ß
               'Kodierung = "%E1%BA%9E"
               Kodierung = "%C3%9F"
               
          End Select
   
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Kodierung")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : ConvHTML
' Autor          : Stefan
' Datum          : 20.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function ConvHTML(S)
On Error GoTo sprFehler

'
'  Sonderzeichen und Umlaute durch HTML-Codes ersetzen
'
Dim i As Long, Res As String, Ch As String * 1
  ConvHTML = Null
  If Not IsNull(S) Then
    Res = ""
    For i = 1 To Len(S)
      Ch = Mid(S, i, 1)
      Select Case Asc(Ch)
        Case Asc("ä"): Res = Res & "&amp;auml;"
        Case Asc("Ä"): Res = Res & "&amp;Auml;"
        Case Asc("ö"): Res = Res & "&amp;ouml;"
        Case Asc("Ö"): Res = Res & "&amp;Ouml;"
        Case Asc("ü"): Res = Res & "&amp;uuml;"
        Case Asc("Ü"): Res = Res & "&amp;Uuml;"
        Case Asc("ß"): Res = Res & "&amp;szlig;"
        Case Asc("<"): Res = Res & "&amp;lt;"
        Case Asc(">"): Res = Res & "&amp;gt;"
        Case Asc("&"): Res = Res & "&amp;amp;"
        Case Else: Res = Res & Ch
      End Select
    Next i
    ConvHTML = Res
  End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "ConvHTML")

End Function



'---------------------------------------------------------------------------------------
' Prozedur        : Play
' Autor           : Stefan
' Datum           : 13.02.2014
' Letzte Änderung :
' Beschreibung    : Spielt die übergebenen Töne ab
'---------------------------------------------------------------------------------------
'
Public Sub Play(ByVal strTonfolge As String, Optional intDauer As Integer = 240)

Dim i As Integer
Dim t As String
    

On Error GoTo sprFehler

For i = 1 To Len(strTonfolge)
    t = Mid$(strTonfolge, i, 1)
    
    Select Case t
    
           Case "z"
                Call Beep(300, intDauer)
    
           Case "a"
                Call Beep(444, intDauer)
           
           Case "b"
                Call Beep(488, intDauer)
           
           Case "c"
                Call Beep(550, intDauer)
           
           Case "d"
                Call Beep(580, intDauer)
           
           Case "e"
                Call Beep(640, intDauer)
           
           Case "f"
                Call Beep(720, intDauer)
           
           Case "g"
                Call Beep(810, intDauer)
           
           Case "h"
                Call Beep(860, intDauer)
           
           Case "i"
                Call Beep(920, intDauer)
           
           Case " "
                Call Beep(32767, intDauer)
           
           End Select
    Next i


On Error GoTo 0
Exit Sub


sprFehler:

Call Fehler("Funktionen_Modul", "Play", 0, "")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : SPEmail
' Autor          : Stefan
' Datum          : 19.10.2015
' Beschreibung   : Prüft, ob eine E-Mailadresse vorhanden ist
'---------------------------------------------------------------------------------------
'
Function SPEmail(intID As Integer, intAufrufart As Integer) As Variant


Dim rst As DAO.Recordset


On Error GoTo sprFehler


Set rst = SPRecordset("Prod_Dlookup_Email", 1, intID)


Select Case intAufrufart
       
       'Nur die Anzahl zurückgeben
       Case Is = 1
            If IsNull(rst.Fields("Email_Adresse").Value) = False And Len(rst.Fields("Email_Adresse").Value) > 5 Then
               SPEmail = 1
               Else
               SPEmail = 0
               End If
       
       'Die E-Mailadresse zurückgeben
       Case Is = 2
            If IsNull(rst.Fields("Email_Adresse").Value) = False And Len(rst.Fields("Email_Adresse").Value) > 5 Then
               SPEmail = rst.Fields("Email_Adresse").Value
               Else
               SPEmail = ""
               End If
       
       End Select


rst.Close
Set rst = Nothing


On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Funktionen_Modul", "SPEmail", 0, Err.Description)

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Umlaute_entfernen
' Autor          : Stefan Bauer
' Datum          : 18.08.2014
' Beschreibung   : Entfernt alle Umlaute aus einem String und schreibt sie um
'---------------------------------------------------------------------------------------
'
Function Funktion_Umlaute_entfernen(strEingabestring As String) As String

Dim strEingabestring_Temp As String

On Error GoTo sprFehler


strEingabestring_Temp = strEingabestring

strEingabestring_Temp = Replace(strEingabestring_Temp, "Ä", "Ae")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ä", "ae")

strEingabestring_Temp = Replace(strEingabestring_Temp, "Ö", "Oe")
strEingabestring_Temp = Replace(strEingabestring_Temp, "o", "oe")

strEingabestring_Temp = Replace(strEingabestring_Temp, "Ü", "Ue")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ü", "üe")

strEingabestring_Temp = Replace(strEingabestring_Temp, "ß", "ss")

strEingabestring_Temp = Replace(strEingabestring_Temp, "á", "a")
strEingabestring_Temp = Replace(strEingabestring_Temp, "à", "a")
strEingabestring_Temp = Replace(strEingabestring_Temp, "é", "e")
strEingabestring_Temp = Replace(strEingabestring_Temp, "è", "e")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ó", "o")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ò", "o")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ú", "u")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ù", "u")
strEingabestring_Temp = Replace(strEingabestring_Temp, "ñ", "n")


Funktion_Umlaute_entfernen = strEingabestring_Temp


On Error GoTo 0
Exit Function


sprFehler:

Funktion_Umlaute_entfernen = strEingabestring

Call Fehler("Funktionen_Modul", "Funktion_Umlaute_entfernen", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Abfrage_vorhanden
' Autor          : Stefan
' Datum          : 25.01.2015
' Beschreibung   : Prüft, ob eine Abfrage vorhanden ist
'---------------------------------------------------------------------------------------
'
Public Function Abfrage_vorhanden(ByVal strQryName As String) As Boolean

On Error GoTo Fehler

Dim qry As DAO.QueryDef

Set qry = CurrentDb.QueryDefs(strQryName)
Set qry = Nothing

Abfrage_vorhanden = True

Exit Function

Fehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "nicht vorhanden"
End Function





'-----------------------------------------------------------------------------------------------------
' Prozedur       : Officeversionen
' Autor          : Stefan
' Datum          : 10.08.2015
' Beschreibung   : Prüft, welche Office-Produkte installiert sind und setzt die entsprechenden Merker
'-----------------------------------------------------------------------------------------------------
'
Sub Officeversionen()

Dim strSQLTemp As String

Dim intOutlook As Integer
Dim intAccess As Integer
Dim intWinword As Integer
Dim intExcel As Integer

Dim myWS As Object
Dim strRegKey As String
Dim strKey As String


'Bewusst ohne Fehlermeldung: Suche nach installierten Office-Programmen in der Registrierung
On Error Resume Next

Set myWS = CreateObject("WScript.Shell")



'1. Installationspfad für Outlook prüfen
strKey = "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\OUTLOOK.EXE\"

strRegKey = myWS.RegRead(strKey)
  
'Prüfen, ob Outlook der Standardmailclient ist
If strRegKey = vbNullString Then
   intOutlook = 0
   
   Else
   
   strKey = "HKEY_LOCAL_MACHINE\SOFTWARE\Clients\Mail\"
   
   strRegKey = myWS.RegRead(strKey)
   
   If strRegKey = "Microsoft Outlook" Then
      intOutlook = 1
      Else
      intOutlook = 2
      End If
   
   End If



'2. Installationspfad für Access prüfen
strRegKey = vbNullString
strKey = "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\MSACCESS.EXE\"

strRegKey = myWS.RegRead(strKey)

If strRegKey = vbNullString Then
   intAccess = 0
   Else
   intAccess = 1
   End If


'3. Installationspfad für Winword prüfen
strRegKey = vbNullString
strKey = "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\Winword.exe\"

strRegKey = myWS.RegRead(strKey)

If strRegKey = vbNullString Then
   intWinword = 0
   Else
   intWinword = 1
   End If


'4. Installationspfad für Excel prüfen
strRegKey = vbNullString
strKey = "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\EXCEL.EXE\"

strRegKey = myWS.RegRead(strKey)

If strRegKey = vbNullString Then
   intExcel = 0
   Else
   intExcel = 1
   End If




'Hinweistext als gelesen markieren
strSQLTemp = "UPDATE Officeversionen SET Office_Outlook=" & intOutlook & ", " & _
             "Office_Access=" & intAccess & ", " & _
             "Office_Winword=" & intWinword & ", " & _
             "Office_Excel=" & intExcel
CurrentDb.Execute strSQLTemp, dbSeeChanges + dbFailOnError


Set myWS = Nothing


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Datenbankpfad
' Autor          : Stefan
' Datum          : 04.09.2015
' Beschreibung   : Gibt den Datenbankpfad mit Slash zurück
'---------------------------------------------------------------------------------------
'
Public Function Datenbankpfad() As String
On Error GoTo sprFehler


Dim strTemp As String
    
strTemp = CurrentProject.Path

If Right(strTemp, 1) <> "\" Then strTemp = strTemp & "\"
    
Datenbankpfad = strTemp

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Datenbankpfad")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Mit_Tab_füllen
' Autor          : Stefan
' Datum          : 01.07.2016
' Beschreibung   : Füllt bis zu einer definierten Länge mit Tabs auf
'---------------------------------------------------------------------------------------
'
Public Function Mit_Tab_füllen(intLänge, intZiellänge) As String
On Error GoTo sprFehler


Dim intFülllänge As Integer
Dim intAnzahlTab As Integer
Dim i As Integer

Dim strTab As String

intFülllänge = intZiellänge - intLänge

If intFülllänge Mod 4 = 0 Then
   intAnzahlTab = intFülllänge / 4
   Else
   intAnzahlTab = (intFülllänge + (intFülllänge Mod 4)) / 4
   End If


For i = 1 To intAnzahlTab
    strTab = strTab & vbTab
    Next i


Mit_Tab_füllen = strTab

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Mit_Tab_füllen")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Prüfung_Jahr
' Autor          : Stefan
' Datum          : 01.08.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Prüfung_Jahr(varJahr As Variant, Optional bLeerwertIgnorieren As Boolean = False, _
                             Optional bZukunft As Boolean = False) As Boolean


On Error GoTo sprFehler

If bLeerwertIgnorieren = True Then
   If IsNull(varJahr) = True Then GoTo sprAusstieg
   If varJahr = vbNullString Then GoTo sprAusstieg
   End If
   

If IsNull(varJahr) = True Then GoTo sprFehler
If varJahr = vbNullString Then GoTo sprFehler
If IsNumeric(varJahr) = False Then GoTo sprFehler
If CInt(varJahr) < 2001 Then GoTo sprFehler

If bZukunft = False Then
   If CInt(varJahr) > CInt(Format(Date, "yyyy")) Then GoTo sprFehler
   Else
   If CInt(varJahr) > CInt(Format(Date, "yyyy")) + 5 Then GoTo sprFehler
   End If



sprAusstieg:

Prüfung_Jahr = True

Exit Function



sprFehler:
'Bewusst ohne Fehlermeldung: eigene Meldung "Jahr nicht plausibel"

Call Erfolgsmeldung(2, "Das eingetragene Jahr ist nicht plausibel!", 2, True, False)

Prüfung_Jahr = False

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Jahr_zu_Datum_von
' Autor          : Stefan
' Datum          : 04.10.2016
' Beschreibung   : Gibt den Beginn eines Jahres zurück - falls leer Jahr 2000
'---------------------------------------------------------------------------------------
'
Public Function Jahr_zu_Datum_von(varJahr As Variant) As String
On Error GoTo sprFehler


If IsNumeric(varJahr) = True Then
   Jahr_zu_Datum_von = CStr(varJahr) & "0101"
   Else
   Jahr_zu_Datum_von = "20000101"
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Jahr_zu_Datum_von")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Jahr_zu_Datum_bis
' Autor          : Stefan
' Datum          : 04.10.2016
' Beschreibung   : Gibt das Ende eines Jahres zurück - falls leer aktuelles Jahr
'---------------------------------------------------------------------------------------
'
Public Function Jahr_zu_Datum_bis(varJahr As Variant) As String
On Error GoTo sprFehler


Dim dEndtag As String


'Falls es sich um das aktuelle Jahr handelt, dann nur bis zum aktuellen Tag gehen
If varJahr = Format(Date, "yyyy") Then
   dEndtag = Format(Date, "mmdd")
   Else
   dEndtag = "1231"
   End If



If IsNumeric(varJahr) = True Then
   Jahr_zu_Datum_bis = CStr(varJahr) & dEndtag
   Else
   Jahr_zu_Datum_bis = CStr(Format(Date, "yyyy")) & dEndtag
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Jahr_zu_Datum_bis")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : AktJahrVon
' Autor          : Stefan
' Datum          : 10.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function AktJahrVon() As String

AktJahrVon = CStr(Format(Date, "yyyy")) & "0101"

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : AktJahrBis
' Autor          : Stefan
' Datum          : 10.10.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function AktJahrBis() As String

AktJahrBis = CStr(Format(Date, "yyyy")) & "1231"

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : ExtractFileName
' Autor          : Stefan
' Datum          : 14.08.2016
' Beschreibung   : Gibt nur den Dateinamen aus dem vollständige Pfad zurück
'---------------------------------------------------------------------------------------
'
Function Dateiname_aus_Pfad(strPfad As String) As String

Dateiname_aus_Pfad = Split(strPfad, "\")(UBound(Split(strPfad, "\")))
 
End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Zahl_In_Worten
' Autor          : Stefan
' Datum          : 04.08.2016
' Beschreibung   : Wandelt eine Zahl in Worte um
'---------------------------------------------------------------------------------------
'
Public Function Zahl_In_Worten(Zahl As Double)
On Error GoTo sprFehler


Dim z As String
Dim W As String
Dim r As Integer
Dim i As Integer

z = Int(Zahl)
  
If z = 0 Then Zahl_In_Worten = "null": Exit Function

  For i = 6 To 0 Step -3
    If Len(z) > i Then
      r = Right(Int(z / (10 ^ i)), 3)
      If r > 99 Then W = FctZif(1, Left(r, 1), W) & "hundert": r = Right(r, 2)
      If r > 19 Then W = FctZif(3, Right(r, 1), W): W = FctZif(4, Left(r, 1), W)
      If i = 0 And Right(z, 3) Like "00*" And r > 0 Then W = W & "und"
      If r < 10 Then W = FctZif(1, r, W)
      If r > 9 And r < 20 Then W = FctZif(2, Right(r, 1), W)
      If i = 6 And Len(z) = 7 And r = 1 Then W = "einemillion"
      If i = 6 And Right(Int(z / 10 ^ i), 3) > 1 Then W = W & "millionen"
      If i = 3 And Right(Int(z / 10 ^ i), 3) > 0 Then W = W & "tausend"
      If i = 0 And r = 1 Then W = W & "s"
    End If
  Next

  Zahl_In_Worten = W

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Zahl_In_Worten")

End Function



Function FctZif(Par As Byte, r As Integer, W As String)
On Error GoTo sprFehler


  W = W & Choose(r, "ein", "zwei", "drei", "vier", "fünf", "sech", "sieb", "acht", "neun")

  Select Case Par
      Case 1, 3
          If r = 6 Then W = W & "s"
          If r = 7 Then W = W & "en"
          If Par = 3 And r > 0 Then W = W & "und"
      Case 2
          W = W & "zehn"
          If r = 1 Then W = Left(W, Len(W) - 7) & "elf"
          If r = 2 Then W = Left(W, Len(W) - 8) & "zwölf"
      Case 4
          If r = 2 Then W = Left(W, Len(W) - 4) & "zwan"
          W = W & "zig"
          If r = 3 Then W = Left(W, Len(W) - 3) & "ßig"
  End Select

  FctZif = W

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "FctZif")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Zeilenumbruch
' Autor          : Stefan
' Datum          : 18.06.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Zeilenumbruch(strEingabetext As String, intZeilenlänge As Integer) As String

Dim strTemp As String

Dim i As Integer
Dim Y As Integer

On Error GoTo sprFehler

'Zwischenrechnung zurücksetzen
Y = 1


For i = 1 To Len(strEingabetext)
    
    If Y >= intZeilenlänge Then
       strTemp = strTemp + Mid(strEingabetext, i, 1)
       strTemp = strTemp + vbCrLf
       Y = 0
       Else
       strTemp = strTemp + Mid(strEingabetext, i, 1)
       End If
    
    Y = Y + 1
    Next i



Zeilenumbruch = strTemp


On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Funktionen_Modul", "Zeilenumbruch", 0, Err.Description)
End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Drucker_vorhanden
' Autor          : Stefan
' Datum          : 30.09.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Drucker_vorhanden(strDruckername As String) As Boolean

On Error GoTo sprFehler

If Application.Printers(strDruckername).DeviceName = strDruckername Then
   Drucker_vorhanden = True
   End If


Exit Function

sprFehler:
'Bewusst ohne Fehlermeldung: Prüffunktion, ein Fehler bedeutet "kein Drucker"
Drucker_vorhanden = False

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : FormatSystemTime
' Autor          : Stefan
' Datum          : 02.12.2016
' Beschreibung   : Ruft die Systemzeit mit Millisekunden ab
'---------------------------------------------------------------------------------------
'
Public Function Systemzeit() As String
On Error GoTo sprFehler


Dim st As SYSTEMTIME
Dim i As Integer


'Standardmäßig wird eine Stunde zur GMT hinzugerechnet
i = 1

' Systemzeit ermitteln
GetSystemTime st
 
' TimeStamp hh:nn:ss:mmm
With st
     
     If Sommerzeit(Format(Date, "dd.mm.yyyy")) = True Then i = 2
        
     Systemzeit = Format(Date, "dd.mm.yyyy") & " " & _
                  Format(.wHour + i, "00") & ":" & Format(.wMinute, "00") & ":" & _
                  Format(.wSecond, "00") & "." & Format(.wMilliseconds, "000")
     End With

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Systemzeit")

End Function


Function Sommerzeit(dPrüfdatum As Date) As Boolean
On Error GoTo sprFehler


Dim i As Integer
Dim bIst_Sommerzeit As Boolean
   

If Month(dPrüfdatum) < 3 Or Month(dPrüfdatum) > 10 Then
   bIst_Sommerzeit = False
   
   ElseIf Month(dPrüfdatum) > 3 And Month(dPrüfdatum) < 10 Then
   bIst_Sommerzeit = True
   
   Else
   
   For i = 31 To 1 Step -1
       If Weekday(CDate(i & "." & Month(dPrüfdatum) & "." & Year(dPrüfdatum)), 1) = 1 Then Exit For
       Next
   
   Select Case Month(dPrüfdatum)
          Case Is = 3
               If Day(dPrüfdatum) >= i Then bIst_Sommerzeit = True
               
          Case Is = 10
               If Day(dPrüfdatum) < i Then bIst_Sommerzeit = True
          
          End Select
   End If

Sommerzeit = bIst_Sommerzeit

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Sommerzeit = False
Call Fehler("Funktionen_Modul", "Sommerzeit")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Datei_Existiert
' Autor          : Stefan
' Datum          : 31.01.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Datei_Existiert(ByVal Pfad As String) As Boolean
 
'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next
 
Datei_Existiert = CreateObject("Scripting.FileSystemObject").FileExists(Pfad)
 
End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Email_aus_Datenquelle
' Autor          : Stefan
' Datum          : 06.04.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Email_aus_Datenquelle(strDatenquelle As String, strFeld As String, Optional strFilter As String = vbNullString)

Dim rst As DAO.Recordset
Dim strEmpfänger As String


On Error GoTo sprFehler



'Zuerst einmal prüfen, ob es die Datenquelle überhaupt gibt
If Abfrage_existiert(strDatenquelle) = False Then
   Call Erfolgsmeldung(2, "Die benötigte Datenquelle ist nicht vorhanden!", 2, True, False)
   Exit Sub
   End If
   
   
'Dann prüfen, ob das gesuchte Feld vorhanden ist
If Abfragefeld_existiert(strDatenquelle, strFeld) = False Then
   Call Erfolgsmeldung(2, "Das benötigte Datenfeld ist nicht vorhanden!", 2, True, False)
   Exit Sub
   End If


'Die Datenquelle öffnen
If strFilter = vbNullString Then
   Set rst = CurrentDb().OpenRecordset("SELECT " & strFeld & " FROM " & strDatenquelle & " GROUP BY " & strFeld)
   Else
   Set rst = CurrentDb().OpenRecordset("SELECT " & strFeld & " FROM " & strDatenquelle & " WHERE " & strFilter & " GROUP BY " & strFeld)
   End If


'Feld durchlaufen
With rst

     If .EOF Then
        Call Erfolgsmeldung(2, "Die Liste enthält offensichtlich keine E-Mailadressen!", 2, True, False)
        GoTo sprAusstieg
        End If
     
     
     .MoveFirst
     
     Do Until .EOF
        strEmpfänger = strEmpfänger & .Fields(strFeld).Value & "; "
        .MoveNext
        Loop
     
     .Close
     
     End With


'Code zuletzt geändert am: 04.03.2020
If Funktion_Mailversand(vbNullString, vbNullString, strEmpfänger, vbNullString, vbNullString, True, False, 2, "", 1, True, False) = False Then GoTo sprAusstieg


sprAusstieg:
Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:

Set rst = Nothing


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Funktionen_Modul", "Email_aus_Datenquelle", 0, Err.Description)



End Sub


Public Function SetEnabledState(blnState As Boolean)

Call CloseButtonState(blnState)
Call ExitMenuState(blnState)

End Function
 
'Disable the Menu Option
Function ExitMenuState(blnExitState As Boolean)

Application.CommandBars("File").Controls("Exit").enabled = blnExitState

End Function
 



'Disable the Close Button Option
'CloseButtonState False
Function CloseButtonState(boolClose As Boolean)
On Error GoTo sprFehler

    
Dim hWnd As LongPtr
Dim wFlags As LongPtr
Dim hMenu As LongPtr
Dim result As LongPtr
       
hWnd = Application.hWndAccessApp
hMenu = GetSystemMenu(hWnd, 0)
    
If Not boolClose Then
   wFlags = MF_BYCOMMAND Or MF_GRAYED
   Else
   wFlags = MF_BYCOMMAND And Not MF_GRAYED
   End If
    
result = EnableMenuItem(hMenu, SC_CLOSE, wFlags)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "CloseButtonState")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Datentabellen_Komplettexport
' Autor          : Stefan
' Datum          : 27.07.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Datentabellen_Komplettexport()

Dim strKennwort As String
Dim strKennwortHash As String
Dim strSpeicherpfad As String

Dim rst As DAO.Recordset
Dim rst_Mail As DAO.Recordset



On Error GoTo sprFehler


'Zur Sicherheit überprüfen, ob der Benutzer die notwendige Berechtigung für diese Aktion besitzt
If TempVars("Benutzer_Berechtigungen_setzen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der aktuell angemeldete Benutzer hat nicht die ausreichende Berechtigung, um diese Funktion durchzuführen!", 2, True, False)
   Exit Sub
   End If



'Zuerst zur Sicherheit noch einmal nachfragen
Select Case Meldung("Die Komplettausgabe aller Daten wird dauerhaft protokolliert. Zudem erfolgt eine Benachrichtigung der anderen aktiven Datenbankbenutzer." & vbCrLf & vbCrLf & _
                   "Soll der Datenexport dennoch erfolgen?", vbYesNo + vbInformation, "Alle Datentabellen der Datenbank exportieren")
                   
       Case vbNo
            Exit Sub
            
       End Select


'Erst einmal das Superuser-Kennwort abfragen
strKennwort = Eingabe("Bitte geben Sie das Superuser-Kennwort ein:", "Superuser-Kennwort erforderlich")

If strKennwort = vbNullString Then
   Call Erfolgsmeldung(2, "Abbruch durch den Benutzer oder leeres Kennwort eingegeben!", 2, True, False)
   Exit Sub
   End If

If Len(strKennwort) < 6 Then
   Call Erfolgsmeldung(2, "Das Kennwort muss mindestens 6 Zeichen lang sein!", 2, True, False)
   Exit Sub
   End If

'Prüfen, ob das Kennwort zum gespeicherten Superuser-Kennwort passt (PBKDF2)
If Not Kennwort_prüfen(strKennwort, TempVars("DE_Superuser_Kennwort").Value) Then
   Call Erfolgsmeldung(2, "Das Kennwort stimmt nicht mit dem Superuser-Kennwort überein!", 2, True, False)
   Exit Sub
   End If


'Noch vor dem Komplettexport müssen erfolgreich alle Benutzer informiert werden
Set rst = SPRecordset("Prod_Aufruf_Benutzer", 1, TempVars("Benutzer_ID"), 3)

With rst
      
     If .EOF Then GoTo sprKeine_Benachrichtigung_1
        
     .MoveFirst

     Do Until .EOF
                  
        Set rst_Mail = SPRecordset("Prod_Aufruf_Mailtext", 1, .Fields("Benutzer_ID").Value, 901, "", "", "", "", "", TempVars("Benutzer_ID").Value)
        
        
        'Prüfen, ob ein Empfänger vorhanden ist - falls nicht, aussteigen
        If IsNull(rst_Mail.Fields("Empfänger").Value) = True Then GoTo sprNächste_Emailadresse
        
        'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, weiter mit dem nächsten Benutzer
        If IsNull(rst_Mail.Fields("Mailtext").Value) Then
           Call Erfolgsmeldung(2, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
           GoTo sprNächste_Emailadresse
           End If


        'Jetzt die E-Mail direkt verschicken - zuletzt geändert am: 11.05.2020
        If Funktion_Mailversand(rst_Mail.Fields("Empfänger").Value, rst_Mail.Fields("EmpfängerCC").Value, vbNullString, rst_Mail.Fields("Betreff").Value, _
                                rst_Mail.Fields("Mailtext").Value, False, True, 2, rst_Mail.Fields("Bestätigungsart").Value, 1, False, False) = False Then
                                Call Erfolgsmeldung(2, "Fehler beim Emailversand!", 2, True, False, vbExclamation, "Fehler beim E-Mailversand")
                                End If


sprNächste_Emailadresse:
       

        Set rst_Mail = Nothing
        
        .MoveNext
        Loop
        
        
sprKeine_Benachrichtigung_1:
        
     .Close
     End With




sprKeine_Benachrichtigung_2:

Set rst = Nothing
Set rst_Mail = Nothing


'Jetzt den Komplettexport starten
Set rst = SPRecordset("Prod_Aufruf_Tabellen", 1, 1, TempVars("Benutzer_Berechtigungen_setzen").Value, "")

'Fehler abfangen
If rst.EOF = True Then GoTo sprFehler


'Alle vorhandenen Tabellen durchlaufen
With rst
     .MoveFirst
      
     Do Until .EOF
        
        Call Erfolgsmeldung(2, "Die Tabelle " & .Fields("Tabelle").Value & " wird für den Export vorbereitet.", 1, False, False)
        DoEvents
        
        If SPRecordsource("Prod_Aufruf_Tabellen", "_" & .Fields("Tabelle").Value, 2, BenutzerID, .Fields("Tabelle").Value) = "" Then GoTo sprWeiter
        
        strSpeicherpfad = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & _
                          "Datenexport Tabelle " & .Fields("Tabelle").Value & ".xlsx"
          
        If Excelexport("ptProd_Aufruf_Tabellen" & "_" & .Fields("Tabelle").Value, strSpeicherpfad, 2, True) = True Then
           Call Erfolgsmeldung(2, "Die Tabelle " & .Fields("Tabelle").Value & " wurde erfolgreich exportiert.", 1, False, False, , , strSpeicherpfad)
           DoEvents
           Else
           Call Erfolgsmeldung(2, "Die Tabelle " & .Fields("Tabelle").Value & " konnte nicht exportiert werden.", 2, False, False)
           DoEvents
           End If
                       
                       
         'Jetzt die Verknüpfung zur Tabelle wieder löschen
         DoCmd.DeleteObject acQuery, "ptProd_Aufruf_Tabellen" & "_" & .Fields("Tabelle").Value
                       
        
sprWeiter:
        
        .MoveNext
        Loop
     End With


Set rst = Nothing


'Jetzt noch die Tabellenbeschreibungen ausgeben
If SPRecordsource("Prod_Aufruf_Tabellen", "_Beschreibung", 3, BenutzerID, "") = "" Then GoTo sprWeiter2

strSpeicherpfad = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & _
                        "Datenexport Tabellenbeschreibung " & ".xlsx"

If Excelexport("ptProd_Aufruf_Tabellen_Beschreibung", strSpeicherpfad, 2, True) = True Then
   Call Erfolgsmeldung(2, "Die Tabellenbeschreibung wurde erfolgreich exportiert.", 1, False, False, , , strSpeicherpfad)
   DoEvents
   Else
   Call Erfolgsmeldung(2, "Die Tabellenbeschreibung konnte nicht exportiert werden.", 2, False, False)
   DoEvents
   End If

'Jetzt die Verknüpfung zur Abfrage wieder löschen
DoCmd.DeleteObject acQuery, "ptProd_Aufruf_Tabellen_Beschreibung"



'Jetzt noch die Spaltenbeschreibung ausgeben
If SPRecordsource("Prod_Aufruf_Tabellen", "_Beschreibung", 4, BenutzerID, "") = "" Then GoTo sprWeiter2

strSpeicherpfad = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & _
                        "Datenexport Spaltenbeschreibung " & ".xlsx"

If Excelexport("ptProd_Aufruf_Tabellen_Beschreibung", strSpeicherpfad, 2, True) = True Then
   Call Erfolgsmeldung(2, "Die Spaltenbeschreibung wurde erfolgreich exportiert.", 1, False, False, , , strSpeicherpfad)
   DoEvents
   Else
   Call Erfolgsmeldung(2, "Die Spaltenbeschreibung konnte nicht exportiert werden.", 2, False, False)
   DoEvents
   End If

'Jetzt die Verknüpfung zur Abfrage wieder löschen
DoCmd.DeleteObject acQuery, "ptProd_Aufruf_Tabellen_Beschreibung"





sprWeiter2:


'Trägt die Komplettausgabe in das Logfile ein
If SPAktionsabfrage("Prod_Insert_LogSys", 1, 4, "Daten Komplettausgabe", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Versionsnr: " & DMax("Versionsnr_Nr", "Versionsnummer")) = 0 Then
   End If



'Zuletzt noch die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Die Datentabellen wurden erfolgreich exportiert", 0, True, False)



On Error GoTo 0
Exit Sub

sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume
   
Set rst = Nothing

Call Fehler("Funktionen_Modul", "Datentabellen_Komplettexport", 0, Err.Description)



End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Entwicklerberechtigung_vergeben
' Autor          : Stefan
' Datum          : 27.07.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Entwicklerberechtigung_vergeben()


Dim strFrage As String
Dim strFrageTitel As String
Dim strKennwort As String
Dim strKennwortHash As String
Dim strErfolgsmeldung As String
Dim intRecht As Integer

Dim rst As DAO.Recordset
Dim rst_Mail As DAO.Recordset



On Error GoTo sprFehler


'Zur Sicherheit überprüfen, ob der Benutzer die notwendige Berechtigung für diese Aktion besitzt
If TempVars("Benutzer_Berechtigungen_setzen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der aktuell angemeldete Benutzer hat nicht die ausreichende Berechtigung, um diese Funktion durchzuführen!", 2, True, False)
   Exit Sub
   End If


'Prüfen, ob die Entwickler-Berechtigung bereits vergeben wurde
If TempVars("Benutzer_Entwickler").Value = 0 Then
   strFrage = "Das Setzen der Berechtigung 'Entwickler' wird dauerhaft protokolliert. Zudem erfolgt eine Benachrichtigung der anderen Entwickler." & vbCrLf & vbCrLf & _
              "Soll das Recht jetzt dennoch vergeben werden?"
   strFrageTitel = "Entwickler-Berechtigung setzen"
   intRecht = -1
   strErfolgsmeldung = "Die Berechtigung 'Entwickler' wurde erfolgreich für den Benutzer gesetzt"
   Else
   strFrage = "Das Entfernen der Berechtigung 'Entwickler' wird dauerhaft protokolliert. Zudem erfolgt eine Benachrichtigung der anderen Entwickler." & vbCrLf & vbCrLf & _
              "Soll das Recht jetzt dennoch entfernt werden?"
   strFrageTitel = "Entwickler-Berechtigung entfernen"
   intRecht = 0
   strErfolgsmeldung = "Die Berechtigung 'Entwickler' wurde erfolgreich für den Benutzer entfernt"
   End If




'Zuerst zur Sicherheit noch einmal nachfragen
Select Case Meldung(strFrage, vbYesNo + vbQuestion, strFrageTitel)
                   
       Case vbNo
            Exit Sub
            
       End Select


'Erst einmal das Superuser-Kennwort abfragen
strKennwort = Eingabe("Bitte geben Sie das Superuser-Kennwort ein:", "Superuser-Kennwort erforderlich")

If strKennwort = vbNullString Then
   Call Erfolgsmeldung(2, "Abbruch durch den Benutzer oder leeres Kennwort eingegeben!", 2, True, False)
   Exit Sub
   End If

If Len(strKennwort) < 6 Then
   Call Erfolgsmeldung(2, "Das Kennwort muss mindestens 6 Zeichen lang sein!", 2, True, False)
   Exit Sub
   End If

'Prüfen, ob das Kennwort zum gespeicherten Superuser-Kennwort passt (PBKDF2)
If Not Kennwort_prüfen(strKennwort, TempVars("DE_Superuser_Kennwort").Value) Then
   Call Erfolgsmeldung(2, "Das Kennwort stimmt nicht mit dem Superuser-Kennwort überein!", 2, True, False)
   Exit Sub
   End If


'Trägt das Setzen der Entwicklerberechtigung in das Logfile ein
If SPAktionsabfrage("Prod_Insert_LogSys", 1, 3, "Notfall Entwicklerberechtigung", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, strFrageTitel) = 0 Then
   End If



'Die anderen Benutzer sollen automatisch darüber informiert werden, dass die Notfallfunktion aktiviert wurde
If TempVars("Benutzer_Entwickler").Value = 0 Then

   Set rst = SPRecordset("Prod_Aufruf_Benutzer", 1, TempVars("Benutzer_ID"), 3)
   
   
   With rst
         
        If .EOF Then GoTo sprKeine_Benachrichtigung_1
           
        .MoveFirst
            
        Do Until .EOF
                  
           Set rst_Mail = SPRecordset("Prod_Aufruf_Mailtext", 1, .Fields("Benutzer_ID").Value, 904, "", "", "", "", "", TempVars("Benutzer_ID").Value)
        
        
           'Prüfen, ob ein Empfänger vorhanden ist - falls nicht, aussteigen
           If IsNull(rst_Mail.Fields("Empfänger").Value) = True Then GoTo sprNächste_Emailadresse
           
           'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, weiter mit dem nächsten Benutzer
           If IsNull(rst_Mail.Fields("Mailtext").Value) Then
              Call Erfolgsmeldung(2, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
              GoTo sprNächste_Emailadresse
              End If


           'Jetzt die E-Mail direkt verschicken - zuletzt geändert am: 11.05.2020
           If Funktion_Mailversand(rst_Mail.Fields("Empfänger").Value, rst_Mail.Fields("EmpfängerCC").Value, vbNullString, rst_Mail.Fields("Betreff").Value, _
                                   rst_Mail.Fields("Mailtext").Value, False, True, 2, rst_Mail.Fields("Bestätigungsart").Value, 1, False, False) = False Then
                                   Call Erfolgsmeldung(2, "Fehler beim Emailversand!", 2, True, False, vbExclamation, "Fehler beim E-Mailversand")
                                   End If


sprNächste_Emailadresse:
       
           Set rst_Mail = Nothing
        
           .MoveNext
           Loop
        
        
sprKeine_Benachrichtigung_1:
        
        .Close
        End With


sprKeine_Benachrichtigung_2:

   Set rst_Mail = Nothing
   Set rst = Nothing
   End If




'Jetzt die Berechtigung selbst setzen - zuletzt geändert am: 17.03.2019
If SPAktionsabfrage("Prod_Update_Benutzer", 1, TempVars("Benutzer_ID").Value, , , , , , , , , , , , , , , , , , , , , , intRecht, , , , , , , , , , , , , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler



'Zuletzt noch die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, strErfolgsmeldung, 0, True, False)



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Funktionen_Modul", "Entwicklerberechtigung_vergeben", 0, Err.Description)



End Sub



'---------------------------------------------------------------------------------------
' Prozedur        : Superuser_Kennwort_setzen
' Autor           : Stefan
' Datum           : 27.07.2017
' Letzte Änderung : 19.04.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Sub Superuser_Kennwort_setzen()
On Error GoTo sprFehler


Dim strNeuesKennwort As String
Dim strKennwortHash As String


'Zur Sicherheit überprüfen, ob der Benutzer die notwendige Berechtigung für diese Aktion besitzt
If TempVars("Benutzer_Berechtigungen_setzen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der aktuell angemeldete Benutzer hat nicht die ausreichende Berechtigung, um diese Funktion durchzuführen!", 2, True, False)
   Exit Sub
   End If



strNeuesKennwort = Eingabe("Bitte geben Sie das neue Superuser-Kennwort ein:", "Superuser-Kennwort ändern")

If strNeuesKennwort = vbNullString Then
   Call Erfolgsmeldung(2, "Abbruch durch den Benutzer oder leeres Kennwort eingegeben!", 2, True, False)
   Exit Sub
   End If

If Len(strNeuesKennwort) < 6 Then
   Call Erfolgsmeldung(2, "Das Kennwort muss mindestens 6 Zeichen lang sein!", 2, True, False)
   Exit Sub
   End If

'Den Speicherwert des Kennworts bestimmen (PBKDF2 mit Zufallssalt)
strKennwortHash = Kennwort_Hash(strNeuesKennwort)

'Jetzt die Datenbankeinstellungen updaten - zuletzt geändert am: 26.07.2021
If SPAktionsabfrage("Prod_Update_Datenbankeinstellungen", 1, TempVars("DE_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , _
                    strKennwortHash, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , _
                    TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(2, "Die Datenbankeinstellungen konnten nicht aktualisiert werden!", 3, True, False)
   Exit Sub
   Else
   TempVars("DE_Superuser_Kennwort").Value = strKennwortHash
   Call Erfolgsmeldung(2, "Das neue Superuser-Kennwort wurde erfolgreich gesetzt!", 0, True, False)
   End If
   

'Trägt die Änderung des Superuser-Kennwortes in das Logfile ein
If SPAktionsabfrage("Prod_Insert_LogSys", 1, 5, "Änderung Superuser-Kennwort", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Versionsnr: " & DMax("Versionsnr_Nr", "Versionsnummer")) = 0 Then
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Superuser_Kennwort_setzen")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_Zufallstext
' Autor           : Stefan
' Datum           :
' Letzte Änderung : 22.11.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Zufallstext(intZufallstextlänge As Long) As String
On Error GoTo sprFehler



Dim strZufallstext As String
Dim intAsc As Integer
Dim i As Integer
    
If intZufallstextlänge <= 0 Then Exit Function

    
strZufallstext = space$(intZufallstextlänge)

Randomize Timer
    
For i = 1 To intZufallstextlänge
    
    Do
    intAsc = Int(75 * Rnd + 48)
    
    Select Case intAsc
           Case 48 To 57, 65 To 90, 97 To 122
           Exit Do
           End Select
    Loop
    
    Mid$(strZufallstext, i, 1) = Chr$(intAsc)
    Next
    

Funktion_Zufallstext = strZufallstext

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Funktion_Zufallstext")

End Function


Public Sub String2Char(strEingabetext As String)
On Error GoTo sprFehler


Dim i As Integer


For i = 1 To Len(strEingabetext)
    Debug.Print Mid$(strEingabetext, i, 1) & " = Chr$(" & Asc(Mid$(strEingabetext, i, 1)) & ")"
    Next i

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "String2Char")

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Manueller_Logsys
' Autor          : Stefan
' Datum          : 07.01.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Manueller_Logsys()


On Error GoTo sprFehler

'Datengrundlage für die Logeinträge erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_8") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_8", 1, 8) = "" Then GoTo sprFehler
   End If


'Jetzt noch das Formular öffnen
DoCmd.OpenForm "Manueller Logsyseintrag", acNormal, , , acFormEdit, acWindowNormal

'Standardwerte setzen
Forms("Manueller Logsyseintrag").LogSys_Art.Value = 6
Forms("Manueller Logsyseintrag").VER_Name.Value = 1



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "Manueller_Logsys", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Bildschirmauflösung_prüfen
' Autor          : Stefan
' Datum          : 24.04.2018
' Beschreibung   : Warnt, wenn die Bildschirmauflösung zu gering ist
'---------------------------------------------------------------------------------------
'
Public Sub Bildschirmauflösung_prüfen()
 
On Error GoTo sprFehler

Dim XRes As LongPtr
Dim YRes As LongPtr

XRes = GetSystemMetrics(SM_CXSCREEN)
YRes = GetSystemMetrics(SM_CYSCREEN)


If XRes < 1152 Or YRes < 900 Then
   Meldung "Achtung - die eingestellte Auflösung des Monitors (" & CStr(XRes) & "x" & CStr(YRes) & ") ist zu klein für manche Datenbankmenüs!" & vbCrLf & vbCrLf & _
          "Ggf. werden nicht alle Buttons / Inhalte korrekt angezeigt!" & vbCrLf & vbCrLf & _
          "Wenn Sie ein Notebook nutzen, kann das Problem ggf. mit einem externen Monitor gelöst werden.", vbExclamation + vbOKOnly, "Auflösung zu gering"
   End If


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "Bildschirmauflösung_prüfen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Updatedatenbank_erneuern
' Autor          : Stefan
' Datum          : 02.07.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Updatedatenbank_erneuern()
On Error GoTo sprFehler


If Update_Start(Application.CurrentProject.Path, "Update", "accdb", 0, 5, False) = True Then
   Call Erfolgsmeldung(2, "Updatedatenbank (accdb) erfolgreich aktualisiert", 0, True, False)
   End If

If Update_Start(Application.CurrentProject.Path, "Update", "accde", 0, 6, False) = True Then
   Call Erfolgsmeldung(2, "Updatedatenbank (accde) erfolgreich aktualisiert", 0, True, False)
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Updatedatenbank_erneuern")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur        : Update_Start
' Autor           : Stefan
' Datum           : 29.05.2018
' Letzte Änderung : 11.10.2021
' Beschreibung    : Zuletzt überarbeitet bzgl. des Downloads des Handbuches
'---------------------------------------------------------------------------------------
'
Function Update_Start(strSpeicherpfad As String, strDateiname As String, strDateiendung As String, intVersion_ID As Integer, _
                      intFE_Typ As Integer, bErfolgsmeldung As Boolean) As Boolean
On Error GoTo sprFehler



Dim rst As New ADODB.Recordset
Dim conn As New ADODB.Connection
Dim adStr As ADODB.stream

Set rst = New ADODB.Recordset


'Den Mauszeiger auf beschäftigt schalten
DoCmd.Hourglass True


'Zuerst die vorletzte Datenbankversion löschen
Select Case intFE_Typ
       
       'Updatedatenbank
       Case Is = 5, 6
            
            'Den Hinweistext leeren
            Call Erfolgsmeldung(2, "", -2, False, False)
            
            'Die letzte Datenbankversion löschen
            If Dir(strSpeicherpfad & "\" & strDateiname & "." & strDateiendung) <> "" Then
               Kill (strSpeicherpfad & "\" & strDateiname & "." & strDateiendung)
               End If
       
       
       'Die Vertragsunterlagen
       Case Is = 11
            
            'Die letzte Version der Vertragsunterlagen löschen
            If Dir(strSpeicherpfad & "\" & strDateiname & "." & strDateiendung) <> "" Then
               Kill (strSpeicherpfad & "\" & strDateiname & "." & strDateiendung)
               End If
       
       
        
        'Das Handbuch
       Case Is = 21
            
            'Die letzte Version der Vertragsunterlagen löschen
            If Dir(strSpeicherpfad & "\" & strDateiname & "." & strDateiendung) <> "" Then
               Kill (strSpeicherpfad & "\" & strDateiname & "." & strDateiendung)
               End If
      
       
       End Select




'Jetzt die direkte Verbindung zum SQL-Server öffnen
With conn
     .CursorLocation = adUseClient
     .ConnectionString = Funktion_Connection_String("SQLOLEDBDS", "", "")
     .Open
     End With



'Den Recordset öffnen
With rst
     .ActiveConnection = conn
     .CursorLocation = adUseClient
     .LockType = adLockOptimistic
     .CursorType = adOpenKeyset
     .Source = "SELECT * FROM Frontendspeicher WHERE FE_Typ=" & intFE_Typ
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
adStr.Write rst.Fields("FE_Frontenddatei")

' Stream als Datei speichern
adStr.SaveToFile strSpeicherpfad & "\" & strDateiname & "." & strDateiendung


adStr.Close
rst.Close
conn.Close



'Den erfolgreichen Download im Logfile dokumentieren
Select Case intFE_Typ
       
       'Updatedatenbank
       Case Is = 5, 6
            If SPAktionsabfrage("Prod_Insert_LogSys", 1, 11, "Download Updatedatenbank", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Die Updatedatenbank wurde in der aktuellen Version heruntergeladen") = 0 Then
               End If
       
            'Ggf. noch Erfolgsmeldung ausgeben
            If bErfolgsmeldung = True Then Call Erfolgsmeldung(2, "Das Update wurde erfolgreich durchgeführt!", 0, True, False)
       
       'Die Vertragsunterlagen
       Case Is = 11
            If SPAktionsabfrage("Prod_Insert_LogSys", 1, 12, "Download Vertragsunterlagen", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Die aktuellen Vertragsunterlagen wurden heruntergeladen") = 0 Then
               End If
        
        'Das Handbuch
       Case Is = 21
            If SPAktionsabfrage("Prod_Insert_LogSys", 1, 13, "Download Handbuch", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Das aktuelle Handbuch wurde heruntergeladen") = 0 Then
               End If
            
            'Ggf. noch Erfolgsmeldung ausgeben
            If bErfolgsmeldung = True Then Call Erfolgsmeldung(2, "Das Handbuch wurde erfolgreich heruntergeladen und im Datenbankpfad gespeichert!", 0, True, False)
       
       
       End Select




sprEnde:


'Den Mauszeiger auf fertig schalten
DoCmd.Hourglass False

'Hinweistext ausblenden
Forms("Hauptmenü").Hinweistext.visible = False


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing


Update_Start = True

Exit Function


sprFehler:
DoCmd.Hourglass False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Update_Start")

Update_Start = False

On Error Resume Next

adStr.Close
rst.Close
conn.Close


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing


End Function








'---------------------------------------------------------------------------------------
' Prozedur       : Programm_aktiv
' Autor          : Stefan
' Datum          : 04.11.2018
' Beschreibung   : Prüft, ob ein bestimmtes Programm geöffnet ist
'                  Beispiel: debug.print Programm_aktiv("Word.Application")
'---------------------------------------------------------------------------------------
'
Public Function Programm_aktiv(ByVal Programmname As String) As Boolean

Dim oProgramm As Object

'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next
Set oProgramm = GetObject(, Programmname)

Programm_aktiv = Not (oProgramm Is Nothing)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Word_holen
' Autor          : Stefan
' Datum          : 04.11.2018
' Beschreibung   : Holt ein geöffnetes Word-Programm oder öffnet ein neues
'---------------------------------------------------------------------------------------
'
Public Function Word_holen() As Object
On Error GoTo sprFehler


If Programm_aktiv("Word.Application") = True Then
   Set Word_holen = GetObject(, "Word.Application")
   Else
   Set Word_holen = CreateObject("Word.Application")
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Word_holen")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Dokument_Feld_existiert
' Autor          : Stefan
' Datum          : 04.11.2018
' Beschreibung   : Prüft, ob ein bestimmtes Formularfeld in Word existiert
'---------------------------------------------------------------------------------------
'
Public Function Dokument_Feld_existiert(oDokument As Object, strFeldname As String) As Boolean
On Error GoTo sprFehler


Dim oFeld As Variant


For Each oFeld In oDokument.FormFields
    If oFeld.Name = strFeldname Then
       Dokument_Feld_existiert = True
       Exit For
       End If
    Next oFeld

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Dokument_Feld_existiert = False
Call Fehler("Funktionen_Modul", "Dokument_Feld_existiert")

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Dokument_Textmarke_existiert
' Autor          : Stefan
' Datum          : 05.11.2018
' Beschreibung   : Prüft, ob eine bestimmte Textmarke in Word existiert
'---------------------------------------------------------------------------------------
'
Public Function Dokument_Textmarke_existiert(oDokument As Object, strTextmarke As String) As Boolean
On Error GoTo sprFehler


Dim oTextmarke As Variant


For Each oTextmarke In oDokument.Bookmarks
    If oTextmarke.Name = strTextmarke Then
       Dokument_Textmarke_existiert = True
       Exit For
       End If
    Next oTextmarke

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Dokument_Textmarke_existiert = False
Call Fehler("Funktionen_Modul", "Dokument_Textmarke_existiert")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Konvertierung_zu_UTF8
' Autor          : Stefan
' Datum          : 23.03.2019
' Beschreibung   : Konvertiert Text ins UTF8-Format
'---------------------------------------------------------------------------------------
'
Public Function Konvertierung_zu_UTF8(strEingabetext As Variant, Optional bLeerzeichen_als_Plus As Boolean = False) As String
On Error GoTo sprFehler


Dim bytes() As Byte
Dim B As Byte
Dim i As Integer
Dim strLeerzeichen As String


If bLeerzeichen_als_Plus Then strLeerzeichen = "+" Else strLeerzeichen = "%20"

If Len(strEingabetext) = 0 Then Exit Function
    

With New ADODB.stream
     .Mode = adModeReadWrite
     .type = adTypeText
     .Charset = "UTF-8"
     .Open
     .WriteText strEingabetext
     .Position = 0
     .type = adTypeBinary
     .Position = 3 ' skip BOM
     bytes = .Read
     End With


ReDim result(UBound(bytes)) As String


For i = UBound(bytes) To 0 Step -1
    
    B = bytes(i)
      
    Select Case B
           
           Case 97 To 122, 65 To 90, 48 To 57, 45, 46, 95, 126
                result(i) = Chr(B)
        
           Case 32
                result(i) = strLeerzeichen
           
           Case 0 To 15
                result(i) = "%0" & Hex(B)
        
           Case Else
                result(i) = "%" & Hex(B)
           
           End Select
    Next i


Konvertierung_zu_UTF8 = Join(result, "")

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Konvertierung_zu_UTF8")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Dateidownload
' Autor          : Stefan
' Datum          : 30.05.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Dateidownload(strSpeicherpfad As String, intDatei_ID As Integer, _
                      strDateiname As String, strDateiendung As String, intVersion_ID As Integer, _
                      intFE_Typ As Integer, bErfolgsmeldung As Boolean) As Boolean
On Error GoTo sprFehler



Dim rst As New ADODB.Recordset
Dim conn As New ADODB.Connection
Dim adStr As ADODB.stream

Set rst = New ADODB.Recordset


'Den Mauszeiger auf beschäftigt schalten
DoCmd.Hourglass True

'Zuerst die vorherige Dateiversion löschen
If Dir(strSpeicherpfad & "\" & strDateiname & "." & strDateiendung) <> "" Then
   Kill (strSpeicherpfad & "\" & strDateiname & "." & strDateiendung)
   End If



'Jetzt die direkte Verbindung zum SQL-Server öffnen
With conn
     .CursorLocation = adUseClient
     .ConnectionString = Funktion_Connection_String("SQLOLEDBDS", "", "")
     .Open
     End With



'Den Recordset öffnen
With rst
     .ActiveConnection = conn
     .CursorLocation = adUseClient
     .LockType = adLockOptimistic
     .CursorType = adOpenKeyset
     .Source = "SELECT * FROM Frontendspeicher WHERE FE_Typ=" & intFE_Typ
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
adStr.Write rst.Fields("FE_Frontenddatei")

' Stream als Datei speichern
adStr.SaveToFile strSpeicherpfad & "\" & strDateiname & "." & strDateiendung


'Ggf. noch Erfolgsmeldung ausgeben
If bErfolgsmeldung = True Then
   Call Erfolgsmeldung(2, "Die Datei wurde erfolgreich gespeichert: " & strSpeicherpfad & "\" & strDateiname & "." & strDateiendung, 0, True, False, , , strSpeicherpfad & "\" & strDateiname & "." & strDateiendung)
   End If


adStr.Close
rst.Close
conn.Close



sprEnde:


'Den Mauszeiger auf fertig schalten
DoCmd.Hourglass False

'Hinweistext ausblenden
Forms("Hauptmenü").Hinweistext.visible = False


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing


Dateidownload = True

Exit Function


sprFehler:
DoCmd.Hourglass False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Dateidownload")

Dateidownload = False

On Error Resume Next

adStr.Close
rst.Close
conn.Close


Set adStr = Nothing
Set rst = Nothing
Set conn = Nothing


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Update_ACCDB
' Autor          : Stefan
' Datum          : 26.06.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Download_Installationsprogramm()
On Error GoTo sprFehler


'Rückfrage vor Dateidownload
Select Case Meldung("Soll das Installationsprogramm für Munus auf den Rechner heruntergeladen werden?", vbQuestion + vbYesNo, "Download des Installationsprogramms")
       
       Case vbNo
            Exit Sub
            
       End Select


'Jetzt den Download starten
If Dateidownload(Environ("USERPROFILE") & "\Desktop\", 0, "VER_DB_Installationsprogramm", "exe", 0, 8, True) = False Then Exit Sub

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Download_Installationsprogramm")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Ordnerpfad
' Autor          : Stefan
' Datum          : 30.05.2019
' Beschreibung   : Bereinigt einen übergebenen Pfad
'---------------------------------------------------------------------------------------
'
Function Ordnerpfad(strPfad As String) As String
On Error GoTo sprFehler


If Len(strPfad) < 2 Then Exit Function

If Right(strPfad, 1) <> "\" Then
   Ordnerpfad = strPfad & "\"
   Else
   Ordnerpfad = strPfad
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Ordnerpfad")

End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Dateiendung_Datenbank
' Autor           : Stefan
' Datum           : 08.12.2019
' Letzte Änderung : 08.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Function Dateiendung_Datenbank() As String

On Error GoTo sprFehler

     
'Die Dateiendung extrahieren
Dateiendung_Datenbank = Right$(CurrentProject.FullName, Len(CurrentProject.FullName) - _
                        InStrRev(CurrentProject.FullName, "."))
   

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Funktionen_Modul", "Dateiendung_Datenbank", 0, Err.Description)


End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Alle_Verweise_Auflisten
' Autor           : Stefan
' Datum           : 18.12.2019
' Letzte Änderung : 18.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Alle_Verweise_Auflisten()
On Error GoTo sprFehler


 
'Variablen deklarieren
Dim ref As VBIDE.Reference

 
For Each ref In Application.VBE.ActiveVBProject.References
    Debug.Print ref.GUID & vbTab & ref.Major & vbTab & ref.Minor & vbTab & ref.Name & vbTab & ref.FullPath & vbTab
    Next

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Alle_Verweise_Auflisten")

End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Verweis_Vorhanden
' Autor           : Stefan
' Datum           : 18.12.2019
' Letzte Änderung : 18.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Verweis_Vorhanden(strVerweis As String) As Boolean
On Error GoTo sprFehler



'Variablen deklarieren
Dim ref As VBIDE.Reference


'Initialisieren
Verweis_Vorhanden = False


For Each ref In Application.VBE.ActiveVBProject.References
    If ref.Name = strVerweis Then
       Verweis_Vorhanden = True
       Exit Function
       End If
    Next

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Verweis_Vorhanden = False
Call Fehler("Funktionen_Modul", "Verweis_Vorhanden")

End Function


'------------------------------------------------------------------------------------------
' Prozedur        : VerweisHinzufügen
' Autor           : Stefan
' Datum           : 18.12.2019
' Letzte Änderung : 18.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Verweis_Hinzufügen(strVerweisPfad As String)


Application.VBE.ActiveVBProject.References.AddFromFile strVerweisPfad


End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Verweis_Hinzufügen_GUID
' Autor           : Stefan
' Datum           : 18.12.2019
' Letzte Änderung : 18.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Verweis_Hinzufügen_GUID(strGUID As String, lngMaj As Long, lngMin As Long)


Application.VBE.ActiveVBProject.References.AddFromGuid strGUID, lngMaj, lngMin


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Verweis_Löschen
' Autor           : Stefan
' Datum           : 18.12.2019
' Letzte Änderung : 18.12.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Verweis_Löschen(strVerweis As String)

'Variablen deklarieren
Dim ref As VBIDE.Reference


Set ref = Application.VBE.ActiveVBProject.References(strVerweis)
Application.VBE.ActiveVBProject.References.Remove ref

End Sub




'------------------------------------------------------------------------------------------
' Prozedur        : Onlineschnittstelle
' Autor           : Stefan
' Datum           : 14.11.2020
' Letzte Änderung : 14.11.2020
' Beschreibung    : Ruft einen Einzelwert aus der Onlineschnittstelle ab
'------------------------------------------------------------------------------------------
'
Public Function Onlineschnittstelle(strDomain As String, intDomainergänzen As Integer, strParameter As String, strXML_Basis As String) As Long
On Error GoTo sprFehler


Dim strRückmeldung As String
Dim strRückmeldung_Klartext As String

Dim xmlDoc As MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim oURL As Object


'Den Klartext der Rückmeldung zurücksetzen
TempVars("XML_Rückmeldung_Klartext").Value = vbNullString

'Die Domain ggf. noch noch ergänzen
If intDomainergänzen = 1 Then strDomain = TempVars("DE_Online_URL").Value & strDomain & "?"


'Die Knoten für die Werte bestimmen
strRückmeldung = "/" & strXML_Basis & "/Rueckmeldung"
strRückmeldung_Klartext = "/" & strXML_Basis & "/Rueckmeldung_Klartext"





'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60


'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
xmlDoc.loadXML Munus_Senden(strDomain, strParameter)




Set xmlKnoten = xmlDoc.selectSingleNode(strRückmeldung)


'Das Ergebnis zurückgeben
If xmlKnoten Is Nothing Then
   Onlineschnittstelle = -99
   GoTo sprAusstieg
   End If


'Den Rückgabewert übergeben
Onlineschnittstelle = CLng(xmlKnoten.text)


'Falls es einen Klartext zum Rückgabewert gibt, dann diesen auch übernehmen
Set xmlKnoten = xmlDoc.selectSingleNode(strRückmeldung_Klartext)
If xmlKnoten Is Nothing Then GoTo sprAusstieg
TempVars("XML_Rückmeldung_Klartext").Value = xmlKnoten.text




sprAusstieg:


Set xmlKnoten = Nothing
Set xmlDoc = Nothing
Set oURL = Nothing

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Onlineschnittstelle")

End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Onlineschnittstelle_XML
' Autor           : Stefan
' Datum           : 16.05.2021
' Letzte Änderung : 16.05.2021
' Beschreibung    : Ruft eine Listenausgabe als XML ab und übergibt sie
'---------------------------------------------------------------------------------------
'
Public Function Onlineschnittstelle_XML(strDomain As String, intDomainergänzen As Integer, strParameter As String) As MSXML2.DOMDocument60
On Error GoTo sprFehler


Dim xmlDoc As MSXML2.DOMDocument60
Dim oURL As Object


'Die Domain ggf. noch noch ergänzen
If intDomainergänzen = 1 Then strDomain = TempVars("DE_Online_URL").Value & strDomain & "?"



'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60


'Asynchrones einlesen ausschalten
xmlDoc.async = False



'Signierter Aufruf der Onlinekomponente (Modul MunusZugang)
xmlDoc.loadXML Munus_Senden(strDomain, strParameter)


'Die abgerufene Liste übergeben
If Not xmlDoc Is Nothing Then
   Set Onlineschnittstelle_XML = xmlDoc
   End If



Set xmlDoc = Nothing
Set oURL = Nothing

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Onlineschnittstelle_XML")

End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Hashwert_von_Datei
' Autor           : Stefan
' Datum           : 14.06.2021
' Letzte Änderung : 14.06.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Hashwert_von_Datei(ByVal strDateipfad As String) As String

'MD5-Prüfsumme der Datei (Großbuchstaben), berechnet in Systemfunktionen.Datei_MD5
Hashwert_von_Datei = Datei_MD5(strDateipfad)

End Function




'------------------------------------------------------------------------------------------
' Prozedur       : Text_zu_Datei
' Autor          : Stefan Bauer
' Datum          : 15.05.2019
' Beschreibung   : Speichert einen übergebenen Text als Textdatei
'------------------------------------------------------------------------------------------
'
Public Function Text_zu_Datei(strEingabetext As String, strAusgabepfad As String, Optional intKodierung As Integer = 1) As Boolean
On Error GoTo sprFehler


Dim fso As Object
Dim ADODBStream As ADODB.stream
Dim tsAusgabedatei As Object



Select Case intKodierung

       Case Is = 1
            Set fso = CreateObject("Scripting.FileSystemObject")
            Set tsAusgabedatei = fso.CreateTextFile(strAusgabepfad, True, True)
            tsAusgabedatei.Write strEingabetext
            tsAusgabedatei.Close
            Set tsAusgabedatei = Nothing
            Set fso = Nothing
       
       Case Is = 2
            Set ADODBStream = CreateObject("ADODB.Stream")
            
            With ADODBStream
                 .Charset = "UTF-8"
                 .Mode = adModeReadWrite
                 .type = adTypeText 'Nummerisch: 2
                 .Open
                 .WriteText strEingabetext
                 .SaveToFile strAusgabepfad, adSaveCreateOverWrite
                 .Close
                 End With
                 
            Set ADODBStream = Nothing
       
       End Select






Text_zu_Datei = True
Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Funktionen_Modul", "Text_zu_Datei")
Text_zu_Datei = False

End Function