Option Compare Database
Option Explicit

'Name des Menübands in der lokalen Tabelle USysRibbons und in den Datenbankoptionen
Private Const MENÜBAND_NAME As String = "RibbonVER"


Public gobjRibbon As IRibbonUI


                                                              

Public bolEnabled As Boolean    ' Fuer Callback "getEnabled" -- Genauere Informationen in Callback "getEnabled".
                               
Public bolVisible As Boolean    ' Für Callback "getVisible"



Public Sub getLabel_labelControl(control As IRibbonControl, ByRef controlText)
On Error GoTo sprFehler

   
If isloaded("Hauptmenü") = True Then
   controlText = Forms("Hauptmenü").Hinweistext.Caption
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "getLabel_labelControl")

End Sub


Sub Button_Info(control As IRibbonControl)
On Error GoTo sprFehler


DoCmd.OpenForm "Infotext", acNormal, , , acFormReadOnly, acWindowNormal

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Info")

End Sub


Sub Button_Forum(control As IRibbonControl)
On Error GoTo sprFehler


'Prüfen, ob ein gültiger Link hinterlegt ist
If Leer(TempVars("DE_Internetforum").Value) = True Then
   Call Erfolgsmeldung(2, "Es ist keine gültige Internetadresse für das Internetforum in den Datenbankeinstellungen hinterlegt!", 2, True, False)
   Exit Sub
   End If

'Jetzt den Link aufrufen
If Linkaufruf(TempVars("DE_Internetforum").Value) = False Then Exit Sub

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Forum")

End Sub



Sub Button_Benutzermenü(control As IRibbonControl)

If Aufruf_Benutzermenü(TempVars("Benutzer_ID").Value) = True Then Exit Sub

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Button_Benutzer_wechseln
' Autor          : Stefan
' Datum          : 16.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Button_Benutzer_wechseln(control As IRibbonControl)

'Hauptmenü schließen

On Error GoTo sprFehler

DoCmd.Close acForm, "Hauptmenü", acSaveNo

'Datengrundlage für das Starmenü erstellen
If SPRecordsource("Prod_Datenbankanmeldung", "", Environ("Username"), Environ("Userdomain")) = "" Then GoTo sprFehler

'Jetzt das Formular zur Datenbankanmeldung öffnen
DoCmd.OpenForm "Datenbankanmeldung", acNormal, , , acFormEdit, acWindowNormal

On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Menüleiste", "Button_Benutzer_wechseln", 0, Err.Description)



End Sub



Sub Button_Newsletterliste(control As IRibbonControl)

On Error GoTo sprFehler


If TempVars("Benutzer_Newsletter").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Newsletterlisten-Menü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


'Erst einmal die aktuelle Newsletterliste als Datengrundlage erstellen - zuletzt geändert am: 25.01.2018
If SPRecordsource("Prod_Aufruf_Newsletter", "_Einstellungen", , TempVars("VER_ID").Value, , , 2) = "" Then GoTo sprFehler


'Das Formular mit den Newslettern öffnen
DoCmd.OpenForm "Newsletter Menü", acNormal, , , acFormEdit, acWindowNormal



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Menüleiste", "Button_Newsletterliste", 0, Err.Description)


End Sub


Sub Button_Führungszeugnis(control As IRibbonControl)
On Error GoTo sprFehler


If TempVars("Benutzer_Führungszeugnis_sehen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Führungszeugnis-Menü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


Call Aufruf_Führungszeugnis_Menü

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Führungszeugnis")

End Sub


Sub Button_Finanzmenü(control As IRibbonControl)

On Error GoTo sprFehler


'Erst noch einmal die Berechtigung prüfen
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Finanzmenü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If

Call Aufruf_Finanzmenü


On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Menüleiste", "Button_Finanzmenü", 0, Err.Description)

End Sub



Sub Button_Finanzen_QS(control As IRibbonControl)

On Error GoTo sprFehler


'Erst noch einmal die Berechtigung prüfen
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Menü für die Finanz-QS aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If

Call Aufruf_Finanzen_QS


On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Menüleiste", "Button_Finanzen_QS", 0, Err.Description)

End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Button_Onlinebanking
' Autor           : Stefan
' Datum           : 17.07.2019
' Letzte Änderung : 17.07.2019
' Beschreibung    : Ruft die Umsätze aus dem Onlinebanking ab
'------------------------------------------------------------------------------------------
'
Sub Button_Onlinebanking(control As IRibbonControl)

On Error GoTo sprFehler



'Erst noch einmal die Berechtigung prüfen
If TempVars("Benutzer_Kassierer").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um den Menüpunkt 'Onlinebanking' aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


'Sonderbehandlung für die Schulungs- und Testdatenbank (Nutzungsart 90 in den Datenbankeinstellungen)
If TempVars("DE_DB_Nutzungsart").Value = 90 Then
   
   Select Case Meldung("Sollen zufällige Kontoumsätze für die Schulungsumgebung / Entwicklungsumgebung generiert werden?", vbYesNo + vbQuestion, _
                      "Onlinebanking-Funktion in der Schulungsumgebung / Entwicklung")
                      
          Case vbYes
               Call Schulungsdatenbank_Umsätze_erstellen
          
          Case vbNo
          
          End Select
   
   Exit Sub
   End If



'Vor dem Abruf noch einmal nachfragen
Select Case Meldung("Sollen die neuen Umsätze aus der Onlinebanking-Datenbank abgerufen werden?" & vbCrLf & vbCrLf & _
                   "Sie müssen dazu vorher die Umsätze im Onlinebanking-Programm 'Jameica / Hibiscus' aktualisiert / abgerufen haben", vbYesNo + vbQuestion, _
                   "Umsätze aus der Onlinebanking-Datenbank abrufen")
       Case vbNo
            Exit Sub
            
       
       'Jetzt die Funktion aufrufen
       Case vbYes
            Call Onlinebanking_Umsätze_abrufen

       End Select




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Menüleiste", "Button_Onlinebanking", 0, Err.Description)


End Sub



Sub Button_Datenbankupdate(control As IRibbonControl)
On Error GoTo sprFehler


Dim strAufrufpfad As String


'Erst einmal prüfen, ob die Update-Datei überhaupt vorhanden ist
If Dir$(Application.CurrentProject.Path & "\Update.accde") = "" Then
   If Dir$(Application.CurrentProject.Path & "\Update.accdb") = "" Then
      Meldung "Fehler! Die Update-Datenbank 'Update.accdb' bzw. 'Update.accde' wurde nicht im Hauptverzeichnis gefunden!", vbExclamation
      Exit Sub
      End If
   End If


If Dir$(Application.CurrentProject.Path & "\Update.accde") <> "" Then
   
   'Aufrufpfad der Updatedatenbank zusammenstellen
   strAufrufpfad = SysCmd(acSysCmdAccessDir) & "msaccess.exe " & Chr(34) & Application.CurrentProject.Path & "\Update.accde " & Chr(34) & "/cmd " & CStr(DMax("Versionsnr_Nr", "Versionsnummer"))
   
   Else
   
   'Aufrufpfad der Updatedatenbank zusammenstellen
   strAufrufpfad = SysCmd(acSysCmdAccessDir) & "msaccess.exe " & Chr(34) & Application.CurrentProject.Path & "\Update.accdb " & Chr(34) & "/cmd " & CStr(DMax("Versionsnr_Nr", "Versionsnummer"))
   
   End If
 
 
'Jetzt die Updatedatenbank aufrufen
Shell strAufrufpfad, vbNormalFocus

'Access beenden
If Datenbankende() = False Then Exit Sub

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Datenbankupdate")

End Sub



Sub Button_DB_beenden(control As IRibbonControl)
On Error GoTo sprFehler


If Datenbankende() = False Then Exit Sub

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_DB_beenden")

End Sub


Function Datenbankende() As Boolean


Dim obj As AccessObject
Dim strSQL As String
Dim intVER_ID As Integer
Dim intBenutzer_ID As Integer


'Bewusst ohne Fehlermeldung: beim Beenden keine Rückfragen
On Error Resume Next


'Verbands-ID übernehmen
intVER_ID = TempVars("VER_ID").Value
intBenutzer_ID = TempVars("Benutzer_ID").Value


'Einen Verbindungstest durchführen, weil sonst keine Abmeldung eingetragen werden kann
If Verbindungstest = True Then

   'Die Abmeldung eintragen
   If SPAktionsabfrage("Prod_Insert_LogSys", 1, 2, "Benutzerabmeldung", intVER_ID, intBenutzer_ID, Benutzername, "") = 0 Then
      End If
      
   End If


'Erst einmal alle Abfragen löschen
For Each obj In Application.CurrentData.AllQueries
    DoCmd.DeleteObject acQuery, obj.Name
    Next obj


Set obj = Nothing


'Den Tickerverlauf löschen
strSQL = "DELETE FROM Tickerverlauf WHERE Ticker_ID>0"
CurrentDb.Execute strSQL, dbSeeChanges + dbFailOnError


Datenbankende = True


'Dann schließen
Application.Quit




On Error GoTo 0
Exit Function

sprFehler:

Datenbankende = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Menüleiste", "Datenbankende", 0, Err.Description)


End Function



Sub Button_Abrechnungsmenue(control As IRibbonControl)

Call Aufruf_Datenbankabrechnungsmenü

End Sub


Sub Button_Katalogverwaltung(control As IRibbonControl)


On Error GoTo sprFehler


'Datengrundlage für die Auswahl erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_1") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_1", 1, 1) = "" Then GoTo sprFehler
   End If


'Datengrundlage für die erste Auswahl erstellen
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_Auflistung", 2, 1) = "" Then GoTo sprFehler



'Jetzt das Menü öffnen
DoCmd.OpenForm "Katalogverwaltung Menü", acNormal, , , acFormEdit, acWindowNormal


'Filter und Sortierung einstellen
Forms("Katalogverwaltung Menü").Katalogverwaltung_Unterformular_Katalogwerte.Form.Filter = "Kat_Schlüssel>0"
Forms("Katalogverwaltung Menü").Katalogverwaltung_Unterformular_Katalogwerte.Form.FilterOn = True
Forms("Katalogverwaltung Menü").Katalogverwaltung_Unterformular_Katalogwerte.Form.OrderBy = "Kat_Schlüssel, Kat_inaktuell DESC, Kat_Wert, Kat_Klartext"
Forms("Katalogverwaltung Menü").Katalogverwaltung_Unterformular_Katalogwerte.Form.OrderByOn = True



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Menüleiste", "Button_Katalogverwaltung", 0, Err.Description)



End Sub



Sub Button_Datenbankmenue(control As IRibbonControl)

Call Aufruf_Datenbankmenue

End Sub


Sub Button_Ticker(control As IRibbonControl)
On Error GoTo sprFehler


Dim intTicker_ID As Integer
Dim strSpeicherpfad As Variant


'Die letzte ID der aktuellen Tickers holen
intTicker_ID = DMax("Ticker_ID", "Tickerverlauf")
If intTicker_ID = 0 Then Exit Sub

'Jetzt anhand der ID den Speicherpfad holen
strSpeicherpfad = DLookup("Ticker_Dateiaufruf", "Tickerverlauf", "Ticker_ID=" & intTicker_ID)

'Wenn der Speicherpfad leer ist - Ticker löschen
If strSpeicherpfad = vbNullString Or IsNull(strSpeicherpfad) = True Then
   Call Erfolgsmeldung(2, "", -2, False, False)
   Exit Sub
   End If


'Wenn der Speicherpfad nicht leer ist - prüfen, ob der Pfad vorhanden ist
If Dir(strSpeicherpfad) <> "" Then
   Call ShellExecute(0, "open", strSpeicherpfad, "", "", vbNormalFocus)
   Else
   Call Erfolgsmeldung(2, "", -2, False, False)
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Ticker")

End Sub

Sub Button_Tickerbild(control As IRibbonControl)

Call Erfolgsmeldung(2, "", -2, False, False)

End Sub



Sub Button_Erfolgsmeldung(control As IRibbonControl)

Call Erfolgsmeldung(2, "", -2, False, False)

End Sub



Sub Button_DB_sperren(control As IRibbonControl)

Dim bGesperrt As Boolean
Dim strSQL As String

On Error GoTo sprFehler



If TempVars("Benutzer_Entwickler").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Datenbankmenü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If



bGesperrt = TempVars("Frontend_gesperrt").Value



'Den aktuellen DB-Status prüfen - entsprechend umschalten
If bGesperrt = True Then
   
   SetProperties "AllowBypassKey", dbBoolean, True 'Bypass enabled
   strSQL = "UPDATE Frontendeinstellungen SET FE_gesperrt=0"
   CurrentDb.Execute strSQL, dbSeeChanges + dbFailOnError
   Call RibbonXML_bestimmen
   
   Call Erfolgsmeldung(2, "Datenbank auf Entwickler geschalten - Neustart erforderlich!", 0, True, False)
   
   Else
   
   SetProperties "AllowBypassKey", dbBoolean, False 'Bypass disabled
   strSQL = "UPDATE Frontendeinstellungen SET FE_gesperrt=-1"
   CurrentDb.Execute strSQL, dbSeeChanges + dbFailOnError
   Call RibbonXML_bestimmen
  
   Call Erfolgsmeldung(2, "Entwicklermodus ausgeschalten - Neustart erforderlich!", 0, True, False)
   
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_DB_sperren")

End Sub


Sub Button_Versionsnummer(control As IRibbonControl)
On Error GoTo sprFehler


Meldung "Versionsnummer", vbInformation

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_Versionsnummer")

End Sub


Sub Button_ACCDE_erstellen(control As IRibbonControl)
On Error GoTo sprFehler


If TempVars("Benutzer_Entwickler").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um die Funktion auszuführen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


If Funktion_ACCDE_erstellen = False Then
   Meldung "Fehler beim Erstellen der ACCDE-Version der Datenbank!", vbExclamation
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Button_ACCDE_erstellen")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Dialogbox_Ticker
' Autor          : Stefan
' Datum          : 29.09.2015
' Beschreibung   : Öffnet den ausführlichen Ticker mit den letzten Tickermeldungen
'---------------------------------------------------------------------------------------
'
Sub Dialogbox_Ticker(control As IRibbonControl)
On Error GoTo sprFehler


DoCmd.OpenForm "Tickerverlauf", acNormal, , , acFormReadOnly, acWindowNormal

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Dialogbox_Ticker")

End Sub



Sub Tickerbild(control As IRibbonControl, ByRef image)
On Error GoTo sprFehler

    
If isloaded("Hauptmenü") = True Then
   image = (Forms("Hauptmenü").Ticker_Image.Value)
   Else
   image = "ObjectEffectSoftEdgesGallery"
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "Tickerbild")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : GetVisible
' Autor          : Stefan
' Datum          : 13.08.2016
' Beschreibung   : Entscheidet, ob ein Button sichtbar ist oder nicht
'---------------------------------------------------------------------------------------
'
Sub GetVisible(control As IRibbonControl, ByRef visible)
On Error GoTo sprFehler



If isloaded("Hauptmenü") = True Then
   
   Select Case control.ID
        
          Case "btn_Ticker", "btn_Ticker2", "btn_Ticker3"
               visible = Forms("Hauptmenü").Ticker_sichtbar.Value
          
          Case "btn_Tickerbild", "btn_Tickerbild2", "btn_Tickerbild3"
               visible = Forms("Hauptmenü").Ticker_sichtbar.Value
          
          Case "btn_Fuehrungszeugnis"
               visible = TempVars("Benutzer_Führungszeugnis_sehen").Value
          
          Case "btn_Finanzmenue"
               visible = TempVars("Benutzer_Buchhaltungsdaten_sehen").Value
          
          Case "btn_Finanzen_QS"
               visible = TempVars("Benutzer_Buchhaltungsdaten_sehen").Value
          
          Case "btn_Onlinebanking"
               visible = TempVars("Benutzer_Buchhaltungsdaten_sehen").Value
          
          Case "btn_abrechnungsmenue"
               visible = TempVars("Benutzer_Abrechnungsdaten_sehen").Value
          
          Case "btn_Datenschutz"
               visible = TempVars("Benutzer_Datenschutz").Value
          
          Case "btn_qs_menue"
               visible = TempVars("Benutzer_Datenschutz").Value
          
          Case "btn_Katalogverwaltung"
               visible = TempVars("Benutzer_Katalogverwaltung").Value
          
          Case "btn_installationsprogramm"
               visible = TempVars("Benutzer_Berechtigungen_setzen").Value
          
          Case "btn_datenbankmenue"
               visible = TempVars("Benutzer_Berechtigungen_setzen").Value
          
          Case "btn_Newsletterliste"
               visible = TempVars("Benutzer_Onlinerecht").Value
          
          Case "btn_Excelimport"
               visible = TempVars("Benutzer_Berechtigungen_setzen").Value
          
          Case "btn_Bibeltexte_einlesen"
               visible = TempVars("Benutzer_Entwickler").Value
          
         Case "btn_Notfallmenue"
              visible = TempVars("Benutzer_Berechtigungen_setzen").Value
          
          Case "tab_ver3"
               If TempVars("Benutzer_Abrechnungsdaten_sehen").Value = True Or _
                  TempVars("Benutzer_Berechtigungen_setzen").Value = True Or _
                  TempVars("Benutzer_Datenschutz").Value = True Or _
                  TempVars("Benutzer_Katalogverwaltung").Value = True Then
                  visible = True
                  Else
                  visible = False
                  End If
                  
          Case "grp_sonderfunktionen"
               If TempVars("Benutzer_Abrechnungsdaten_sehen").Value = True Or _
                  TempVars("Benutzer_Berechtigungen_setzen").Value = True Or _
                  TempVars("Benutzer_Datenschutz").Value = True Or _
                  TempVars("Benutzer_Katalogverwaltung").Value = True Then
                  visible = True
                  Else
                  visible = False
                  End If
          
          Case "tab_ver4"
               visible = TempVars("Benutzer_Entwickler").Value
          
          Case "grp_admin"
               visible = TempVars("Benutzer_Entwickler").Value
          
          Case "btn_db_sperren"
               visible = TempVars("Benutzer_Entwickler").Value
          
          Case "btn_ACCDE_erstellen"
               visible = TempVars("Benutzer_Entwickler").Value
          
          Case "FileCompactAndRepairDatabase"
               visible = TempVars("Benutzer_Entwickler").Value
          
          Case Else
               visible = True

          End Select
   
   
   Else
   
   Select Case control.ID
        
          Case "btn_Ticker", "btn_Ticker2", "btn_Ticker3"
               visible = False

          Case "btn_Fuehrungszeugnis"
               visible = False
          
          Case "btn_Finanzmenue"
               visible = False
          
          Case "btn_Finanzen_QS"
               visible = False
          
          Case "btn_Onlinebanking"
               visible = False
          
          Case "btn_abrechnungsmenue"
               visible = False
          
          Case "btn_Katalogverwaltung"
               visible = False
          
          Case "btn_installationsprogramm"
               visible = False
          
          Case "btn_datenbankmenue"
               visible = False
          
          Case "btn_Newsletterliste"
               visible = False
          
          Case "grp_sonderfunktionen"
               visible = False
          
          Case "tab_ver2"
               visible = False
          
          Case "grp_admin"
               visible = False
          
          Case "btn_db_sperren"
               visible = False
         
          Case "btn_ACCDE_erstellen"
               visible = False
          
          Case "FileCompactAndRepairDatabase"
               visible = False
          
          Case Else
               visible = True

          End Select
   
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "GetVisible")

End Sub



Sub GetEnabled(control As IRibbonControl, ByRef enabled)
On Error GoTo sprFehler


    ' Setzen der Enabled Eigenschaft eines Ribbon Controls
    ' Weitere Informationen: http://www.accessribbon.de/index.php?Downloads:12

    Select Case control.ID
        
        Case "btn_info"
            enabled = True

        Case Else
            enabled = True

    End Select

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "GetEnabled")

End Sub


Public Sub OnActionButton(control As IRibbonControl)
On Error GoTo sprFehler

    

Select Case control.ID
       
       Case Is = "btn_Listendruck"
            Call Aufruf_Druckmenü
       
       Case Is = "btn_Qualifikationen"
            Call Aufruf_Qualifikationen_Menü
       
       Case Is = "btn_Manueller_Logsys"
            Call Manueller_Logsys
            
       Case Is = "btn_Datenschutz"
            Call Aufruf_Datenschutzmenü
            
       Case Is = "btn_qs_menue"
            Call Aufruf_QS_Menü
            
       Case Is = "btn_installationsprogramm"
            Call Download_Installationsprogramm
            
       Case Is = "btn_Excelimport"
            DoCmd.OpenForm "Excelimport", acNormal, , , acFormEdit, acWindowNormal
       
       Case Is = "btn_Bibeltexte_einlesen"
            Call Bibeltexte_einlesen
       
       Case Is = "btn_Notfallmenue"
            DoCmd.OpenForm "Notfallmenü", acNormal, , , acFormEdit, acWindowNormal
       
             
       Case Else
            Call Erfolgsmeldung(2, "Fehler! Es wurde ein Button geklickt, der nicht zugeordnet ist: '" & control.ID & "'", 2, True, False)
            Exit Sub
            
       End Select

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Menüleiste", "OnActionButton")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : RibbonXML_erzeugen
' Autor          : Stefan
' Datum          : 05.09.2015
' Beschreibung   : Anhand der Berechtigungen des Benutzers wird das Ribbon angepasst
'---------------------------------------------------------------------------------------
'
Public Function RibbonXML_erzeugen() As String

Dim bFE_gesperrt As Boolean
Dim strRibbonXML As String
Dim strSQLTemp As String


On Error GoTo sprFehler



bFE_gesperrt = DLookup("FE_gesperrt", "Frontendeinstellungen", "FE_ID=1")




strRibbonXML = strRibbonXML & "<customUI xmlns='http://schemas.microsoft.com/office/2009/07/customui' onLoad='CallbackOnLoad'>" & vbCrLf & vbCrLf


'Ist der Status der Datenbank gesperrt, dann sonstige Funktionen sperren
If bFE_gesperrt = True Then
    
   strRibbonXML = strRibbonXML & "<commands>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='Help' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowClose' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowRestore' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowMinimize' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='ApplicationOptionsDialog' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='FileExit' enabled='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "</commands>" & vbCrLf & vbCrLf
   
   strRibbonXML = strRibbonXML & "<ribbon startFromScratch='true'>" & vbCrLf & vbCrLf
   
   strRibbonXML = strRibbonXML & "<tabs>" & vbCrLf & vbCrLf
   
   Else
    
   strRibbonXML = strRibbonXML & "<commands>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='Help' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowClose' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowRestore' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='WindowMinimize' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='ApplicationOptionsDialog' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<command idMso='FileExit' enabled='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "</commands>" & vbCrLf & vbCrLf

   strRibbonXML = strRibbonXML & "<ribbon startFromScratch='false'>" & vbCrLf & vbCrLf
   
   strRibbonXML = strRibbonXML & "<tabs>" & vbCrLf & vbCrLf
   
   End If


'Jetzt die Ribbons einfügen, die immer zu sehen sind bzw. je nach Berechtigung zu sehen sind
strRibbonXML = strRibbonXML & "<tab id='tab_ver1' insertBeforeMso='TabHomeAccess' label='Standardfunktionen' getVisible='GetVisible' tag='RibbonName:=RibbonVER'>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_Standardfunktionen' autoScale='false' centerVertically='false' label=' ' getVisible ='GetVisible' tag = 'RibbonName:=;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' >" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Listendruck' size='large' label='Druckmen&#252;' imageMso='PrintTitles' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Newsletterliste' size='large' label='Newslettermen&#252;' imageMso='CreateEmail' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Newsletterliste' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Fuehrungszeugnis' size='large' label='F&#252;hrungszeugnis Men&#252;' imageMso='AnonymousAccess' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Führungszeugnis' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Qualifikationen' size='large' label='Qualifikationen Men&#252;' imageMso='DatabaseUserLevelSecurityWizard' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Finanzmenue' size='large' label='Finanzmen&#252;' imageMso='CalculatedCurrency' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Finanzmenü' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Finanzen_QS' size='large' label='Finanzen QS' imageMso='FunctionsFinancialInsertGallery' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Finanzen_QS' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Onlinebanking' size='large' label='Onlinebanking' imageMso='TableSharePointListsRefreshList' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Onlinebanking' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Update' size='large' label='Update' imageMso='ProductUpdates' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Datenbankupdate' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_info' autoScale='false' centerVertically='false' label=' ' getVisible='GetVisible' tag='RibbonName:=;CustomPicture:=verband.jpg;CustomPicturePath:=C:\Munus\Entwicklung\'>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_forum' size='large' label='Forum aufrufen' imageMso='NewDiscussionTool' onAction='Button_Forum' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_info' size='large' label='Info und Handbuch' imageMso='AddressBook' onAction='Button_Info' getEnabled='GetEnabled' />" & vbCrLf 'ControlPropertyDigitalSignatures
strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_DB_beenden' autoScale='false' centerVertically='false' label=' ' getVisible ='GetVisible' tag = 'RibbonName:=;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' >" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_DB_beenden' size='large' label='Datenbank beenden' imageMso='CancelRequest' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_DB_beenden' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_Ticker' autoScale='false' centerVertically='false' label=' ' getVisible='GetVisible'>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Tickerbild' size='large' getImage='Tickerbild' tag='RibbonName:=;' onAction='Button_Tickerbild' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Ticker' getLabel='getLabel_labelControl' tag='RibbonName:=;' onAction='Button_Ticker' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='dlb_Ticker' onAction='Dialogbox_Ticker' getVisible='GetVisible'/>" & vbCrLf
strRibbonXML = strRibbonXML & "</dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "</group>"

strRibbonXML = strRibbonXML & "</tab>" & vbCrLf & vbCrLf


'Hier kommen die Benutzerfunktionen
strRibbonXML = strRibbonXML & "<tab id='tab_ver2' insertBeforeMso='TabHomeAccess' label='Benutzer' tag='RibbonName:=RibbonBenutzerfunktionen' getVisible='GetVisible'>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "<group id='grp_Benutzerfunktionen' autoScale='false' centerVertically='false' label=' ' getVisible ='GetVisible' tag = 'RibbonName:=;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' >" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Benutzermenue' size='large' label='Benutzermen&#252;' imageMso='DelegateAccess' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Benutzermenü' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Benutzer_wechseln' size='large' label='Benutzer wechseln' imageMso='AddOrRemoveAttendees' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Benutzer_wechseln' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "</tab>" & vbCrLf & vbCrLf


'Hier kommen die Sonderfunktionen
strRibbonXML = strRibbonXML & "<tab id='tab_ver3' insertBeforeMso='TabHomeAccess' label='Sonderfunktionen' tag='RibbonName:=RibbonSonderfunktionen' getVisible='GetVisible'>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "<group id='grp_sonderfunktionen' autoScale='false' centerVertically='false' label=' ' getVisible ='GetVisible' tag='RibbonName:=;'>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_abrechnungsmenue' size='large' label='Abrechnungsmen&#252;' imageMso='CssReports' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Abrechnungsmenue' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_katalogverwaltung' size='large' label='Katalogverwaltung' imageMso='ControlLayoutTabular' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Katalogverwaltung' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_installationsprogramm' size='large' label='Installations- programm' imageMso='DownloadHeaders' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_datenschutz' size='large' label='Datenschutz' imageMso='AdpDiagramKeys' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_qs_menue' size='large' label='QS-Men&#252;' imageMso='BorderErase' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_excelimport' size='large' label='Excelimport' imageMso='ImportExcel' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Bibeltexte_einlesen' size='large' label='Bibeltexte einlesen' imageMso='ImportLotus' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Notfallmenue' size='large' label='Notfallmen&#252;' imageMso='AdpDiagramIndexesKeys' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_datenbankmenue' size='large' label='Datenbankmen&#252;' imageMso='CurrentViewSettings' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_Datenbankmenue' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_Ticker2' autoScale='false' centerVertically='false' label=' ' getVisible='GetVisible'>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Tickerbild2' size='large' getImage='Tickerbild' tag='RibbonName:=;' onAction='Button_Tickerbild' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Ticker2' getLabel='getLabel_labelControl' tag='RibbonName:=;' onAction='Button_Ticker' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='dlb_Ticker2' onAction='Dialogbox_Ticker' getVisible='GetVisible'/>" & vbCrLf
strRibbonXML = strRibbonXML & "</dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "</group>"

strRibbonXML = strRibbonXML & "</tab>" & vbCrLf & vbCrLf



'Hier kommt der Admin-Bereich
strRibbonXML = strRibbonXML & "<tab id='tab_ver4' insertBeforeMso='TabHomeAccess' label='Administration' tag='RibbonName:=RibbonAdministration' getVisible='GetVisible'>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "<group id='grp_admin' autoScale='false' centerVertically='false' label='Administration' tag='RibbonName:=;' getVisible='GetVisible'>" & vbCrLf
   
If bFE_gesperrt = True Then
   strRibbonXML = strRibbonXML & "<button id='btn_db_sperren' size='large' label='Datenbank entsperren' imageMso='AdpPrimaryKey' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_DB_sperren' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
   Else
   strRibbonXML = strRibbonXML & "<button id='btn_db_sperren' size='large' label='Datenbank sperren' imageMso='AdpPrimaryKey' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_DB_sperren' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
   End If
   
strRibbonXML = strRibbonXML & "<button id='btn_ACCDE_erstellen' size='large' label='ACCDE erstellen' imageMso='ConvertDatabaseFormat' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='Button_ACCDE_erstellen' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button idMso='FileCompactAndRepairDatabase' size='large' label='Komprimieren' imageMso='FileCompactAndRepairDatabase' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Manueller_Logsys' size='large' label='Manueller Logeintrag' imageMso='QueryShowTable' tag='RibbonName:=RibbonVER;inMenu:=;CustomTagValue1:=;CustomTagValue2:=;CustomTagValue3:=;CustomPicture:=;CustomPicturePath:=' onAction='OnActionButton' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf

strRibbonXML = strRibbonXML & "</group>" & vbCrLf & vbCrLf

strRibbonXML = strRibbonXML & "<group id='grp_Ticker3' autoScale='false' centerVertically='false' label=' ' getVisible='GetVisible'>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Tickerbild3' size='large' getImage='Tickerbild' tag='RibbonName:=;' onAction='Button_Tickerbild' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='btn_Ticker3' getLabel='getLabel_labelControl' tag='RibbonName:=;' onAction='Button_Ticker' getVisible='GetVisible' getEnabled='GetEnabled' />" & vbCrLf
strRibbonXML = strRibbonXML & "<dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "<button id='dlb_Ticker3' onAction='Dialogbox_Ticker' getVisible='GetVisible'/>" & vbCrLf
strRibbonXML = strRibbonXML & "</dialogBoxLauncher>" & vbCrLf
strRibbonXML = strRibbonXML & "</group>"

strRibbonXML = strRibbonXML & "</tab>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "</tabs>" & vbCrLf & vbCrLf
strRibbonXML = strRibbonXML & "</ribbon>" & vbCrLf & vbCrLf


'Je nach Status der Datenbank Backstage-Bereich einrichten
If bFE_gesperrt = True Then
    
   strRibbonXML = strRibbonXML & "<backstage>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='FileCloseDatabase' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='FileSave' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabInfo' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabOfficeStart' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabRecent' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabSave' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabPrint' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabHelp' visible='false'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='ApplicationOptionsDialog' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "</backstage>" & vbCrLf & vbCrLf
   
   Else

   strRibbonXML = strRibbonXML & "<backstage>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='FileCloseDatabase' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='FileSave' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabInfo' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabOfficeStart' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabRecent' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabSave' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabPrint' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<tab idMso='TabHelp' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "<button idMso='ApplicationOptionsDialog' visible='true'/>" & vbCrLf
   strRibbonXML = strRibbonXML & "</backstage>" & vbCrLf & vbCrLf
   
   End If



strRibbonXML = strRibbonXML & "</customUI>" & vbCrLf

RibbonXML_erzeugen = strRibbonXML

On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Menüleiste", "RibbonXML_erzeugen", 0, Err.Description)
End Function


'---------------------------------------------------------------------------------------
' Prozedur       : RibbonXML_bestimmen
' Beschreibung   : Schreibt das Menüband (aus RibbonXML_erzeugen) in die lokale Tabelle
'                  USysRibbons unter dem Namen MENÜBAND_NAME und stellt die Datenbank auf
'                  dieses Menüband ein. Access liest es beim nächsten Start.
'---------------------------------------------------------------------------------------
'
Sub RibbonXML_bestimmen()

Dim strRibbonXML As String
Dim rst As DAO.Recordset

On Error GoTo sprFehler

strRibbonXML = RibbonXML_erzeugen()
If strRibbonXML = "" Then Exit Sub

Set rst = CurrentDb.OpenRecordset("SELECT RibbonName, RibbonXML FROM USysRibbons WHERE RibbonName='" & MENÜBAND_NAME & "'", dbOpenDynaset)
If rst.EOF Then
   rst.AddNew
   rst!RibbonName = MENÜBAND_NAME
   Else
   rst.Edit
   End If
rst!RibbonXML = strRibbonXML
rst.Update
rst.Close

'Die Datenbank auf dieses Menüband einstellen (ältere Datenbanken verwenden noch einen
'anderen Namen)
If Menüband_eingestellt() <> MENÜBAND_NAME Then Call SetProperties("CustomRibbonID", dbText, MENÜBAND_NAME)

On Error GoTo 0
Exit Sub

sprFehler:
Call Fehler("Menüleiste", "RibbonXML_bestimmen", 0, Err.Description)
End Sub


'Name des Menübands, das in den Optionen der Datenbank eingestellt ist (leer, wenn keins)
Private Function Menüband_eingestellt() As String
'Bewusst ohne Fehlermeldung: Prüffunktion
On Error Resume Next
Menüband_eingestellt = CurrentDb.Properties("CustomRibbonID").Value
End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Menüband_abgleichen
' Beschreibung   : Vergleicht beim Start das gespeicherte und eingestellte Menüband mit dem
'                  aktuellen Stand des Codes (z. B. nach einem Import) und aktualisiert es bei
'                  Bedarf. Die Änderung wird beim nächsten Start sichtbar.
'---------------------------------------------------------------------------------------
'
Public Sub Menüband_abgleichen()

Dim strGespeichert As String
Dim strAktuell As String

On Error GoTo sprFehler

strAktuell = RibbonXML_erzeugen()
If strAktuell = "" Then Exit Sub
strGespeichert = Nz(DLookup("RibbonXML", "USysRibbons", "RibbonName='" & MENÜBAND_NAME & "'"), "")

If StrComp(strGespeichert, strAktuell, vbBinaryCompare) <> 0 Or Menüband_eingestellt() <> MENÜBAND_NAME Then
   Call RibbonXML_bestimmen
   Call Erfolgsmeldung(2, "Das Menüband wurde aktualisiert. Die Änderung ist nach einem Neustart sichtbar.", 1, False, True)
   End If

On Error GoTo 0
Exit Sub

sprFehler:
Call Fehler("Menüleiste", "Menüband_abgleichen", 0, Err.Description)
End Sub


Sub CallbackOnLoad(ribbon As IRibbonUI)

Set gobjRibbon = ribbon

End Sub