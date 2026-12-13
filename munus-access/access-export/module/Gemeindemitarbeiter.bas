Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Gemeindemitarbeiter_Menü
' Autor          : Stefan
' Datum          : 24.01.2015
' Beschreibung   : Ruft das Menü zur Gemeindemitgliedschaft und -mitarbeit auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Gemeindemitarbeiter_Menü(intPersGmd_ID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler


'Die Datengrundlage für die Unterformulare erstellen
If SPRecordsource("Prod_Aufruf_Gemeinde_Eckdaten", "_GMA", intPersGmd_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Person_Eckdaten", "_GMA", intPersGmd_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersGmd_Mitarbeiter", "_AF", intPersGmd_ID, Null, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersGmd_Mitarbeiter", "_AW", intPersGmd_ID, Null, 2) = "" Then GoTo sprFehler




'Das Gemeindemitarbeiter-Menü versteckt öffnen
DoCmd.OpenForm "Gemeindemitarbeiter Menü", acNormal, , , acFormEdit, acHidden

'Jetzt die Aufrufart übergeben
Forms("Gemeindemitarbeiter Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Gemeindemitarbeiter Menü"), "Prod_Aufruf_Gemeindemitarbeiter", intPersGmd_ID) = False Then Exit Function

'Ggf. das Formular sperren lassen
If intAufrufart = 0 Then
   If Formular_Felder_sperren(Forms("Gemeindemitarbeiter Menü")) = False Then GoTo sprFehler
   End If

   
'Je nach Aufrufart Menü voreinstellen
If intAufrufart > 0 Then
   
   'Ggf Onlinelink ergänzen
   If Forms("Gemeindemitarbeiter Menü").PersGmd_Link_ZC.Value = "" Or IsNull(Forms("Gemeindemitarbeiter Menü").PersGmd_Link_ZC.Value) Then Call Online_Hash_eintragen(1, intPersGmd_ID)

   Forms("Gemeindemitarbeiter Menü").Button_Abbrechen.visible = True
   Forms("Gemeindemitarbeiter Menü").Button_Löschbutton.visible = True
   Forms("Gemeindemitarbeiter Menü").Button_Übernehmen.Caption = "übernehmen"
   
   Else
   
   Forms("Gemeindemitarbeiter Menü").Button_Abbrechen.visible = False
   Forms("Gemeindemitarbeiter Menü").Button_Löschbutton.visible = False
   Forms("Gemeindemitarbeiter Menü").Button_Übernehmen.Caption = "schließen"
   
   End If
   

'Voreinstellungen für das Formular einstellen
Call Gemeindemitarbeitermenü_Voreinstellungen(Forms("Gemeindemitarbeiter Menü").PersGmd_inaktuell.Value, Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied.Value, _
                                              Forms("Gemeindemitarbeiter Menü").PersGmd_Freundesliste.Value, Forms("Gemeindemitarbeiter Menü").PersGmd_Dauerbesuch.Value)


'Die relevanten Unterformulare filtern
Call Gemeindemitarbeitermenü_Filter



'Jetzt das Formular anzeigen
Forms("Gemeindemitarbeiter Menü").visible = True


Aufruf_Gemeindemitarbeiter_Menü = True

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Gemeindemitarbeiter", "Aufruf_Gemeindemitarbeiter_Menü")
   End If
Aufruf_Gemeindemitarbeiter_Menü = False

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Gemeindemitarbeitermenü_Filter
' Autor           : Stefan
' Datum           : 30.09.2020
' Letzte Änderung : 30.09.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Gemeindemitarbeitermenü_Filter()
On Error GoTo sprFehler


If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.Filter = vbNullString Then
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.Filter = "Kat_ID>0"
   Else
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.Filter = Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.Filter
   End If
   
   
If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.Filter_inaktuelle.Value = -1 Then
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.Filter = "PGMA_ID>0"
   Else
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.Filter = "PGMA_inaktuell=0"
   End If


If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.FilterOn = False Then Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktionsauswahl.Form.FilterOn = True
If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.FilterOn = False Then Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.FilterOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeitermenü_Filter")

End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Gemeindemitarbeit_Details
' Autor           : Stefan
' Datum           : 01.10.2020
' Letzte Änderung : 16.10.2020
' Beschreibung    : Stellt die Details zur aktuellen Gemeindemitarbeit ein
'------------------------------------------------------------------------------------------
'
Public Function Gemeindemitarbeit_Details(intPGMA_ID As Long) As Boolean


On Error GoTo sprFehler


'Datengrundlage für die Logeinträge erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_35") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_35", 1, 35) = "" Then GoTo sprFehler
   End If


'Das zugehörige Formular einstellen - falls noch nicht geschehen
If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.SourceObject <> "PersGmd Mitarbeiter Details" Then
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.SourceObject = "PersGmd Mitarbeiter Details"
   
   'Das zugehörige Formular war schon eingestellt - prüfen, ob Änderungen vorhanden sind
   Else
   
   'Der vorherige Datensatz wurde geändert - Warnhinweis ausgeben
   If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.Datenänderung.Value = True Then
           
      Select Case Meldung("Die Angaben zur zuvor ausgewählten Funktion wurden geändert. Sollen diese Änderungen gespeichert werden?", vbYesNo, _
                         "Rückfrage nach Datenänderung")
                         
             Case vbYes
                   
                    
             Case vbNo
                  
             
             End Select
           
      End If
   
   End If

'Die Datenfelder mit den Werten füllen
If Formular_füllen(Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form, "Prod_Aufruf_PersGmd_Mitarbeiter", intPGMA_ID, Null, 3) = False Then Exit Function

'Jetzt noch das Dropdown mit der Art der Mitarbeit füllen
Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.PGMA_Art_Klartext.Value = Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.PGMA_Art.Value

'Das Feld mit der Freitexteingabe nur bei Auffangwerten einblenden
If Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.PGMA_Funktion.Value > 99900 Then
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.PGMA_Funktion_Freitext.visible = True
   Else
   Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form.PGMA_Funktion_Freitext.visible = False
   End If


'Im Formular mit der Liste den aktiven Eintrag bestimmen
Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Funktion.Form.PGMA_ID_aktiv.Value = intPGMA_ID


Gemeindemitarbeit_Details = True
    


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeit_Details", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Gemeindemitarbeit_Details_speichern
' Autor           : Stefan
' Datum           : 16.10.2020
' Letzte Änderung : 16.10.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Gemeindemitarbeit_Details_speichern()

On Error GoTo sprFehler

Dim oFormular As Form


Set oFormular = Forms("Gemeindemitarbeiter Menü").Gemeindemitarbeiter_Unterformular_Details.Form



'Prüfen, ob etwas geändert wurde, falls ja, dann die Änderungen zurückschreiben
   'Code zuletzt geändert am: 02.10.2020
   If SPAktionsabfrage("Prod_Update_PersGmd_Mitarbeiter", 1, oFormular.PGMA_ID.Value, oFormular.PersGmd_ID.Value, CIntNull(oFormular.PGMA_Art.Value), _
      CIntNull(oFormular.PGMA_Funktion.Value), CNullString(oFormular.PGMA_Funktion_Freitext.Value), SQLDatum(oFormular.PGMA_Beginn.Value), _
      SQLDatum(oFormular.PGMA_Ende.Value), CIntNull(oFormular.PGMA_inaktuell.Value), TempVars("Benutzer_ID").Value) = 0 Then
      Call Erfolgsmeldung(2, "Fehler beim Updaten der Details zur Gemeindemitarbeit!", 3, True, False)
      End If


Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeit_Details_speichern")

End Sub






'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Gemeindemitarbeitermenü_Voreinstellungen
' Autor          : Stefan
' Datum          : 26.03.2019
' Beschreibung   : Zuletzt aktualisiert bzgl. des Reiters Gemeindemitarbeit
'---------------------------------------------------------------------------------------
'
Sub Gemeindemitarbeitermenü_Voreinstellungen(bPersGmd_inaktuell As Boolean, bPersGmd_Mitglied As Boolean, _
                                             bPersGmd_Freundesliste As Boolean, bPersGmd_Dauerbesuch As Boolean)


On Error GoTo sprFehler

   
'Mitarbeiter-Felder sperren oder entsperren
Forms("Gemeindemitarbeiter Menü").PersGmd_inaktuell_seit.enabled = bPersGmd_inaktuell
Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied.enabled = Not bPersGmd_inaktuell
Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied_seit.enabled = Not bPersGmd_inaktuell
Forms("Gemeindemitarbeiter Menü").PersGmd_Freundesliste.enabled = Not bPersGmd_inaktuell
Forms("Gemeindemitarbeiter Menü").PersGmd_Freundesliste_seit.enabled = Not bPersGmd_inaktuell
Forms("Gemeindemitarbeiter Menü").PersGmd_Dauerbesuch.enabled = Not bPersGmd_inaktuell

Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied_seit.enabled = bPersGmd_Mitglied
Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied_seit.enabled = Not bPersGmd_Freundesliste
Forms("Gemeindemitarbeiter Menü").PersGmd_Mitglied_seit.enabled = Not bPersGmd_Dauerbesuch
Forms("Gemeindemitarbeiter Menü").PersGmd_Freundesliste_seit.enabled = Not bPersGmd_Mitglied
Forms("Gemeindemitarbeiter Menü").PersGmd_Freundesliste_seit.enabled = Not bPersGmd_Dauerbesuch


On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeitermenü_Voreinstellungen", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Online_Hash_eintragen
' Autor          : Stefan
' Datum          : 01.02.2019
' Beschreibung   : Erzeugt einen Hashwert für die Gemeindemitarbeit und trägt diesen in die Datenbank ein
'---------------------------------------------------------------------------------------
'
Public Sub Online_Hash_eintragen(intAufrufart As Integer, intPersGmd_ID As Long)

On Error GoTo sprFehler

Dim intPers_ID As Long
Dim intGmd_ID As Long

Dim strHashVomHash As String
Dim strPersGmd_Link_ZC As Variant


On Error GoTo sprFehler


'Zuerst die fehlenden IDs holen
intPers_ID = SPLookup("Pers_ID", "PersGmd", "PersGmd_ID=" & intPersGmd_ID)
intGmd_ID = SPLookup("Gmd_ID", "PersGmd", "PersGmd_ID=" & intPersGmd_ID)
strPersGmd_Link_ZC = SPLookup("PersGmd_Link_ZC", "PersGmd", "PersGmd_ID=" & intPersGmd_ID)


'Wenn es schon einen Hashwert gibt, dann jetzt aussteigen
If Leer(strPersGmd_Link_ZC) = False Then Exit Sub


'Einen zufälligen Zugangscode erzeugen
strHashVomHash = Zufallscode(40)

'In die Gemeindemitarbeit zurückschreiben - zuletzt geändert am: 28.10.2020
If SPAktionsabfrage("Prod_Update_PersGmd", 1, intPersGmd_ID, , , , , , , , strHashVomHash, , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Updaten der Gemeindemitarbeit!", 3, True, False)
   Exit Sub
   End If
   
   
Select Case intAufrufart

       'Jetzt noch im Formular für Gemeindemitarbeiter erneuern
       Case Is = 1

            If isloaded("Gemeindemitarbeiter Menü") = True Then
               Forms("Gemeindemitarbeiter Menü").PersGmd_Link_ZC.Value = strHashVomHash
               End If
   
   
       End Select





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeindemitarbeiter", "Online_Hash_eintragen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Gemeindemitarbeiter_Aktualisierung
' Autor          : Stefan
' Datum          : 07.01.2015
' Beschreibung   : Führt die Gemeindemitarbeiter-Aktualisierung durch
'---------------------------------------------------------------------------------------
'
Public Function Gemeindemitarbeiter_Aktualisierung(intAusgabeart As Integer, intErfolgsmeldung As Integer, intPers_ID As Integer, _
                                                   strDateiname As String, strÜberschrift As String) As Boolean

Dim rst As DAO.Recordset


On Error GoTo sprFehler


'Zuerst prüfen, ob überhaupt eine aktuelle Gemeindemitarbeit der Person besteht
If SPAktionsabfrage("Prod_Dlookup_Gemeindemitarbeit", 1, intPers_ID) = 0 Then
   If intErfolgsmeldung = 0 Then intErfolgsmeldung = 1
   Call Erfolgsmeldung(intErfolgsmeldung, "Das Übersichtsblatt der Gemeindemitarbeit konnte nicht erstellt werden. Ggf. besteht keine aktuelle Gemeindemitarbeit?", 1, True, False, vbExclamation, "Übersichtsblatt Gemeindemitarbeit konnte nicht erstellt werden")
   Exit Function
   End If



'Bei Mailversand prüfen, ob eine E-Mailadresse der Person vorhanden ist
If intAusgabeart > 4 Then
   
   Set rst = SPRecordset("Prod_DLookup_Email", 1, intPers_ID)
   
   If rst.EOF Or rst.Fields.count = 0 Then
      Call Erfolgsmeldung(intErfolgsmeldung, "Die Person hat keine aktuell gültige E-Mailadresse!", 1, True, True, vbInformation, "Person hat keine E-Mailadresse")
      Exit Function
      End If
   
   Set rst = Nothing
   
   End If


'Recordset mit den Gemeindeverknüpfungen holen
Set rst = SPRecordset("Prod_Aufruf_PersGmd", 1, intPers_ID, 0)


'Durchlaufschleife für alle Gemeindeverknüpfungen
With rst
     .MoveFirst
     
     Do Until .EOF
        If Berichterstellung(130, intAusgabeart, intErfolgsmeldung, .Fields("PersGmd_ID").Value, strDateiname, strÜberschrift, "", _
                             .Fields("Gmd_Name").Value, .Fields("Gmd_Ort").Value) = True Then
           End If
        
        'Ausstieg, falls nur Vorschau
        If intAusgabeart = 0 Then Exit Do
        
        .MoveNext
        Loop

     End With
     



On Error GoTo 0
Exit Function



sprFehler:

Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeiter_Aktualisierung", 0, Err.Description)
End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Gemeindeverknüpfung_online
' Autor           : Stefan
' Datum           : 06.01.2015
' Letzte Änderung : 25.10.2021
' Beschreibung    : Stellt eine Gemeindeverknüpfung online
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Gemeindeverknüpfung_online(intPersGmd_ID As Long, intErfolgsmeldung As Integer) As Boolean




Dim strParameter As String
Dim rst As DAO.Recordset



On Error GoTo sprFehler


'Ausstieg, falls keine ID übergeben wurde
If intPersGmd_ID = 0 Then Exit Function


'Ggf. noch einmal fragen, bevor der Link online gestellt wird
If intErfolgsmeldung > 0 Then

   Select Case Meldung("Sollen die Links zur Aktualisierung der Angaben zur Gemeindemitarbeit jetzt online freigeschalten werden?" & vbCrLf & vbCrLf & _
                      "(Hinweis: alle derzeit online eingetragenen Informationen werden damit überschrieben!)", vbYesNo + vbQuestion, "Mitarbeiterdaten online stellen")
                   
          Case vbNo
               'Abgelehnt: Wahr nur, wenn die Daten schon früher online gestellt wurden - sonst
               'funktioniert der Link im Übersichtsblatt nicht und es wird nicht erstellt
               Funktion_Gemeindeverknüpfung_online = Not Leer(SPLookup("PersGmd_Link_letzte_Abfrage", "PersGmd", "PersGmd_ID=" & intPersGmd_ID))
               Exit Function
               
          End Select
   End If



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If Leer(TempVars("DE_PersGmd_URL").Value) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Daten hinterlegt, um eine Gemeindeverknüpfung online einzutragen!", 1, True, False, vbExclamation, "Fehlende Angaben in den Datenbankeinstellungen")
   Exit Function
   End If


'Bevor es losgeht muss zur Sicherheit noch geprüft werden, ob der Onlinelink vorhanden ist - sonst muss der noch erzeugt werden
If Leer(SPLookup("PersGmd_Link_ZC", "PersGmd", "PersGmd_ID=" & intPersGmd_ID)) = True Then Call Online_Hash_eintragen(2, intPersGmd_ID)


'Die Daten per DAO-Recordset übernehmen - zuletzt geändert am: 10.10.2020
Set rst = SPRecordset("Prod_Bericht_Gemeindelisten", 1, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, intPersGmd_ID, 130, Null, Null, Null)


With rst
     
     If rst.EOF Then GoTo sprFehler
     
     'Parameter zusammenstellen
     strParameter = vbNullString
     
     strParameter = strParameter & "PersGmd_Link_ZC=" & .Fields("PersGmd_Link_ZC").Value & "&"
     strParameter = strParameter & "PersGmd_Link_letzte_Abfrage_durch_Vorname=" & URLEncode(TempVars("Benutzer_Vorname").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "PersGmd_Link_letzte_Abfrage_durch_Nachname=" & URLEncode(TempVars("Benutzer_Nachname").Value, False, False, False, 1) & "&"
     
     
     'Alle Angaben zur Person
     strParameter = strParameter & "Pers_ID=" & .Fields("Pers_ID").Value & "&"
     strParameter = strParameter & "Pers_Nachname=" & URLEncode(.Fields("Pers_Nachname").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Pers_Geburtsname=" & URLEncode(.Fields("Pers_Geburtsname").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Pers_Vorname=" & URLEncode(.Fields("Pers_Vorname").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Pers_Vorname_Weitere=" & URLEncode(.Fields("Pers_Vorname_Weitere").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Pers_Geburtsdatum=" & Format(.Fields("Pers_Geburtsdatum").Value, "yyyy-mm-dd") & "&"
     strParameter = strParameter & "Pers_Geburtsort=" & URLEncode(.Fields("Pers_Geburtsort").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Pers_Geschlecht=" & .Fields("Pers_Geschlecht").Value & "&"
     strParameter = strParameter & "Pers_Religion=" & .Fields("Pers_Religion").Value & "&"
     
     'Alle Angaben zur Adresse der Person
     strParameter = strParameter & "Adr_ID=" & .Fields("Adr_ID").Value & "&"
     strParameter = strParameter & "Adr_Strasse=" & URLEncode(.Fields("Adr_Straße").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_Nr_von=" & .Fields("Adr_Nr_von").Value & "&"
     strParameter = strParameter & "Adr_Buchstabe=" & URLEncode(.Fields("Adr_Buchstabe").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_PLZ=" & URLEncode(.Fields("Adr_PLZ").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_Ort=" & URLEncode(.Fields("Adr_Ort").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_Zusatz=" & URLEncode(.Fields("Adr_Zusatz").Value, False, False, False, 1) & "&"
      
     'Alle Angaben zur E-Mailadresse der Person
     strParameter = strParameter & "Email_ID=" & .Fields("Email_ID").Value & "&"
     strParameter = strParameter & "Email_Adresse=" & URLEncode(.Fields("Email_Adresse").Value, False, False, False, 1) & "&"
      
     'Alle Angaben zur Telefonnummer der Person
     strParameter = strParameter & "Tel_ID=" & .Fields("Tel_ID").Value & "&"
     strParameter = strParameter & "Tel_Landesvorwahl=" & URLEncode(.Fields("Tel_Landesvorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Tel_Vorwahl=" & URLEncode(.Fields("Tel_Vorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Tel_Rufnummer=" & URLEncode(.Fields("Tel_Rufnummer").Value, False, False, False, 1) & "&"
     
     'Alle Angaben zur Handynummer der Person
     strParameter = strParameter & "Handy_ID=" & .Fields("Handy_ID").Value & "&"
     strParameter = strParameter & "Handy_Landesvorwahl=" & URLEncode(.Fields("Handy_Landesvorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Handy_Vorwahl=" & URLEncode(.Fields("Handy_Vorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Handy_Rufnummer=" & URLEncode(.Fields("Handy_Rufnummer").Value, False, False, False, 1) & "&"

     'Alle Angaben zur Faxnummer der Person
     strParameter = strParameter & "Fax_ID=" & .Fields("Fax_ID").Value & "&"
     strParameter = strParameter & "Fax_Landesvorwahl=" & URLEncode(.Fields("Fax_Landesvorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Fax_Vorwahl=" & URLEncode(.Fields("Fax_Vorwahl").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Fax_Rufnummer=" & URLEncode(.Fields("Fax_Rufnummer").Value, False, False, False, 1) & "&"
          
     'Alle Angaben zur Gemeinde und Gemeindemitarbeit der Person
     strParameter = strParameter & "Gmd_ID=" & .Fields("Gmd_ID").Value & "&"
     strParameter = strParameter & "Gmd_Name=" & URLEncode(.Fields("Gmd_Name").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Gmd_Ort=" & URLEncode(.Fields("Gmd_Ort").Value, False, False, False, 1) & "&"
     strParameter = strParameter & "Gmd_Konfession=" & .Fields("Gmd_Konfession").Value & "&"
     strParameter = strParameter & "PersGmd_ID=" & .Fields("PersGmd_ID").Value

     .Close
     End With
      
     
Set rst = Nothing
     
     
     
'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

'Leerzeichen bereinigen
strParameter = Replace(strParameter, " ", "%20")
     

     
'Das Rückgabeergebnis auswerten
Select Case Onlineschnittstelle(TempVars("DE_PersGmd_URL").Value, 1, strParameter, "Gemeindemitarbeiter")

       Case -1 To -5
            Call Erfolgsmeldung(2, "Fehler beim Onlinestellen der Gemeindemitarbeit: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
            GoTo sprFehler
       
       
       'Die Gemeindemitarbeit wurde online gelöscht
       Case Is = 1
       
       
       
       'Die Gemeindemitarbeit wurde online gestellt
       Case Is = 2
            
            'Im Erfolgsfall, die Daten zurück in die Tabelle schreiben - zuletzt geändert am: 13.11.2020
            If SPAktionsabfrage("Prod_Update_PersGmd", 1, intPersGmd_ID, , , , , , , , , Format(Date, "YYYYMMDD"), TempVars("Benutzer_ID").Value, , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler


            'Erfolgsmeldung ausgeben
            Call Erfolgsmeldung(intErfolgsmeldung, "Die Gemeindemitgliedschaft wurde erfolgreich in die Onlinedatenbank eingetragen", 0, True, False)
       
       End Select


   
   


'*** In einem zweiten Schritt müssen noch alle Funktionen zur Gemeindemitarbeit übertragen werden ***

'Die Daten per DAO-Recordset übernehmen - zuletzt geändert am: 14.11.2020
Set rst = SPRecordset("Prod_Aufruf_PersGmd_Mitarbeiter", 1, intPersGmd_ID, Null, 4)


With rst
     
     If rst.EOF Then GoTo sprOhneFunktionen   'keine Funktionen: nichts zu übertragen, kein Fehler
     
     .MoveFirst
     
     
     Do Until .EOF

              'Allgemeine Parameter zusammenstellen
              strParameter = vbNullString
              strParameter = strParameter & "Benutzername=" & URLEncode(Benutzername, False, False, False, 1) & "&"
     
              'Parameter zur Funktion
              strParameter = strParameter & "PGMA_ID=" & .Fields("PGMA_ID").Value & "&"
              strParameter = strParameter & "PersGmd_ID=" & .Fields("PersGmd_ID").Value & "&"
              strParameter = strParameter & "PGMA_Art=" & .Fields("PGMA_Art").Value & "&"
              strParameter = strParameter & "PGMA_Funktion=" & .Fields("PGMA_Funktion").Value & "&"
              strParameter = strParameter & "PGMA_Funktion_Freitext=" & URLEncode(CNullString(.Fields("PGMA_Funktion_Freitext").Value), False, False, False, 1) & "&"
              strParameter = strParameter & "PGMA_Beginn=" & Format(.Fields("PGMA_Beginn").Value, "yyyy-mm-dd") & "&"
              strParameter = strParameter & "PGMA_Ende=" & Format(.Fields("PGMA_Ende").Value, "yyyy-mm-dd") & "&"
              strParameter = strParameter & "PGMA_inaktuell=" & CInt(.Fields("PGMA_inaktuell").Value) & "&"
              strParameter = strParameter & "PGMA_Anlagedatum=" & Format(.Fields("PGMA_Anlagedatum").Value, "yyyy-mm-dd")
              
              'Zeitangabe hinzufügen, um den Internetcache zu umgehen
              strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

              'Leerzeichen bereinigen
              strParameter = Replace(strParameter, " ", "%20")
              
              
'Hinweis: Die Schnittstelle heißt online pgmaeintragen.php (früher fälschlich pgma_insert.php)

              
              'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
              If Onlineschnittstelle("pgmaeintragen.php", 1, strParameter, "PGMA") < 0 Then
                 Call Erfolgsmeldung(2, "Fehler beim Onlinestellen der Funktion der Gemeindemitarbeit: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
                 GoTo sprFehler
                 End If
              
              .MoveNext
              
              Loop
     
     
     .Close
     End With
      
     
sprOhneFunktionen:
Set rst = Nothing
     
     




'Die Funktion war erfolgreich
Funktion_Gemeindeverknüpfung_online = True




On Error GoTo 0
Exit Function



sprFehler:

Funktion_Gemeindeverknüpfung_online = False

Call Fehler("Gemeindemitarbeiter", "Funktion_Gemeindeverknüpfung_online", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Gemeindemitarbeiter_via_Email
' Autor          : Stefan
' Datum          : 07.01.2015
' Beschreibung   : Erzeugt den E-Mailtext für die Aktualisierungsanfrage
'---------------------------------------------------------------------------------------
'
Public Sub Gemeindemitarbeiter_via_Email(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, intPersGmd_ID As Long, strAnlage As String)

On Error GoTo sprFehler


Dim rst As DAO.Recordset

On Error GoTo sprFehler


'Mailtext holen
Set rst = SPRecordset("Prod_Aufruf_Mailtext", 1, intPersGmd_ID, intBericht, "", "", "", "", strAnlage, TempVars("Benutzer_ID").Value)


With rst

     'Auf Treffer prüfen
     If .EOF Then GoTo sprFehler

     'Prüfen, ob ein Empfänger vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Empfänger").Value) Then
        .Close
        Set rst = Nothing
        Exit Sub
        End If


     'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Mailtext").Value) Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
        .Close
        Set rst = Nothing
        Exit Sub
        End If


     'E-Mail erstellen
     Select Case intAusgabeart
        
            'Newsletterversand - direkt anstoßen - zuletzt überprüft am: 04.03.2020
            Case Is = 5
                 If Funktion_Mailversand(.Fields("Empfänger").Value, .Fields("EmpfängerCC").Value, vbNullString, .Fields("Betreff").Value, .Fields("Mailtext").Value, _
                    False, True, intErfolgsmeldung, .Fields("Bestätigungsart").Value) = False Then
                    Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Emailversand!", 2, True, False, vbExclamation, "Fehler beim E-Mailversand")
                    End If
        
            'Manuell erzeugte E-Mail aus Personenmenü - anzeigen - zuletzt überprüft am: 04.03.2020
            Case Is = 9
                 If Funktion_Mailversand(.Fields("Empfänger").Value, .Fields("EmpfängerCC").Value, vbNullString, .Fields("Betreff").Value, .Fields("Mailtext").Value, _
                    True, False, intErfolgsmeldung, .Fields("Bestätigungsart").Value) = False Then
                    Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Emailversand!", 2, True, False, vbExclamation, "Fehler beim E-Mailversand")
                    End If
                      
            End Select

         
     .Close
     
     End With
     
     

Set rst = Nothing




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeindemitarbeiter", "Gemeindemitarbeiter_via_Email", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_XML_Datenimport_Rückmeldungen_PersGmd_Aktualisierung
' Autor          : Stefan
' Datum          : 27.03.2017
' Beschreibung   : Funktion, zum Auslesen der Rückmeldungen der Gemeindemitarbeiter
'                  Letzte Überarbeitung: Umgang mit zu vielen Rückmeldungen
'---------------------------------------------------------------------------------------
'
Function Funktion_XML_Datenimport_Rückmeldungen_PersGmd_Aktualisierung() As Boolean

Dim xmlDoc As MSXML2.DOMDocument60
Dim rst As DAO.Recordset

Dim strDomainXML As String
Dim strDomain As String
Dim strDomainText As String


Dim intAnzahlEintragungen As Integer
Dim intAnzahlEintragungenZR As Integer
Dim intAnzahlAktuell As Integer
Dim intAnzahlInaktuell As Integer
Dim intAnzahlÄnderung As Integer
Dim intAnzahlUnerledigte As Integer

On Error GoTo sprFehler



'Variablen zurücksetzen
intAnzahlEintragungen = 0
intAnzahlEintragungenZR = 0
intAnzahlUnerledigte = 0


'Objekt deklarieren
Set xmlDoc = New MSXML2.DOMDocument60




'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_PersGmd_einlesen_URL").Value = vbNullString Or _
   TempVars("DE_PersGmd_importiert_URL").Value = vbNullString Or _
   Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Daten von " & _
                       "Rückmeldungen von Gemeindemitarbeitern zu importieren!", 3, True, False)
   GoTo sprKeineNeueRückmeldung
   End If





'Domainnamen zusammenstellen - ohne Einschränkung
strDomainXML = TempVars("DE_Online_URL").Value & TempVars("DE_PersGmd_einlesen_URL").Value



sprWiederholungsabfrage:


'Asynchrones einlesen ausschalten
xmlDoc.async = False

'XML-Dokument öffnen
If xmlDoc.loadXML(Munus_Holen(strDomainXML)) = True Then
   
   'Zähler zurücksetzen
   intAnzahlEintragungenZR = 0
   
   
   'Bei fehlerhaften XML-Strukturen aussteigen
   If xmlDoc.parseError = True Then
      Call Erfolgsmeldung(2, "Fehler beim Einlesen der Mitarbeiterrückmeldungen. Offensichtlich hat die XML-Datei ein fehlerhaftes Format!", 3, True, False, vbExclamation, "Fehlermeldung")
      GoTo sprKeineNeueRückmeldung
      End If
      
      
   'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
   If xmlDoc.selectSingleNode("/Mitarbeiterdaten").childNodes.Length = 0 Then
      GoTo sprErgebnisausgabe
      End If
      
   
   'Die Mitarbeiterrückmeldungen im XML-Format mittels Stored Procedure übergeben und die neu eingefügten IDs zurückbekommen
   Set rst = SPRecordset("Prod_Insert_PersGmd_XML", 1, xmlDoc.XML, TempVars("Benutzer_ID").Value)
   
   With rst
   
        'Prüfen, ob das Eintragen funktioniert hat, sonst aussteigen
        If .EOF Then
           Call Erfolgsmeldung(2, "Fehler beim Übertragen der Gemeindemitarbeiterrückmeldungen in den Server!", 3, True, False)
           Exit Function
           End If
   
        
        'Bis zum letzten Datensatz durchlaufen
        Do Until .EOF
            
           'Jetzt Aktion anhand des Status durchführen
           Select Case .Fields("GM_Status").Value
             
                  'Rückmeldung: die Mitarbeiterdaten sind noch aktuell
                  Case Is = 1
           
                       If SPAktionsabfrage("Prod_Update_PersGmd_XML", 1, .Fields("PersGmd_XML_ID").Value, 2, TempVars("Benutzer_ID").Value, "Mitarbeiteraktualisierung PersGmd_ID " & .Fields("PersGmd_ID").Value) = 0 Then
                          Call Erfolgsmeldung(1, "Fehler beim Import der Mitarbeiterrückmeldung PersGmd_ID " & .Fields("PersGmd_ID").Value, 3, True, False, vbExclamation, "Fehlermeldung")
                          Else
                          intAnzahlAktuell = intAnzahlAktuell + 1
                          End If

                  
                  'Rückmeldung: die Mitarbeiterdaten wurden geändert
                  Case Is = 2
                       intAnzahlÄnderung = intAnzahlÄnderung + 1
           
           
                  'Rückmeldung: die Mitarbeiterdaten sind inaktuell
                  Case Is = 3
           
                       If SPAktionsabfrage("Prod_Update_PersGmd_XML", 1, .Fields("PersGmd_XML_ID").Value, 3, TempVars("Benutzer_ID").Value, "Mitarbeiteraktualisierung PersGmd_ID " & .Fields("PersGmd_ID").Value) = 0 Then
                          Call Erfolgsmeldung(1, "Fehler beim Import der Mitarbeiterrückmeldung PersGmd_ID " & .Fields("PersGmd_ID").Value, 3, True, False, vbExclamation, "Fehlermeldung")
                          Else
                          intAnzahlInaktuell = intAnzahlInaktuell + 1
                          End If
               
           
                  'Rückmeldung: die Mitarbeiterdaten wurden nicht befüllt
                  Case Is = 4
                       intAnzahlUnerledigte = intAnzahlUnerledigte + 1
                  
                  
                  Case Else
                       GoTo sprFehler
                  
                  End Select
            
            
           'Gesamtzahl um eines hochsetzen
           intAnzahlEintragungen = intAnzahlEintragungen + 1
           intAnzahlEintragungenZR = intAnzahlEintragungenZR + 1
            
           'Die Anmeldung online auf importiert stellen
           'Signierter Aufruf (Modul MunusZugang); zz= umgeht den Internetcache
           strDomain = TempVars("DE_Online_URL").Value & TempVars("DE_PersGmd_importiert_URL").Value
           strDomainText = Munus_Holen(strDomain, "ID=" & .Fields("GM_ID").Value & _
                                       "&V=" & Munus_UrlWert(TempVars("Benutzer_Vorname").Value) & _
                                       "&N=" & Munus_UrlWert(TempVars("Benutzer_Nachname").Value) & _
                                       "&zz=" & Format(Time, "hhmmss"))

           Select Case True
                   
                  Case InStr(strDomainText, "+++") > 0
                       Debug.Print "Die Rückmeldung mit der ID " & .Fields("GM_ID").Value & " wurde erfolgreich als importiert markiert!"

                  Case InStr(strDomainText, "###") > 0
                       Debug.Print "Fehler! " & "Die Rückmeldung mit der ID " & .Fields("GM_ID").Value & " konnte nicht als importiert markiert werden!"

                  Case InStr(strDomainText, "---") > 0
                       Debug.Print "Fehler! " & "Es wurden mehrere Rückmeldungen mit der ID " & .Fields("GM_ID").Value & " als importiert markiert!"

                  End Select
            
            
            
           .MoveNext
           Loop
   
        End With
   
   Else
   
   
sprHinweisKeineRückmeldungen:
   
   
   'Es gibt keine Rückmeldungen - Info ausgeben und aussteigen
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.Caption = "Es sind keine neuen Rückmeldungen von Gemeindemitarbeitern bei " & TempVars("DE_VER_URL").Value & " vorhanden!"
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
   
   GoTo sprKeineNeueRückmeldung
   End If

   

sprErgebnisausgabe:

'Prüfen, ob genau 15 Anmeldungen eingelesen wurden - falls ja - Import noch einmal starten
If intAnzahlEintragungenZR > 14 Then
   intAnzahlEintragungenZR = 0
   GoTo sprWiederholungsabfrage
   End If



'Erfolgsmeldung ausgeben
If intAnzahlEintragungen > 0 Then

   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.Caption = "Es wurde(n) " & intAnzahlEintragungen & " Rückmeldung(en) von Gemeindemitarbeitern erfolgreich aus von " & TempVars("DE_VER_URL").Value & " importiert!" & vbCrLf & vbCrLf & _
                                                                            "Darunter aktuelle Mitarbeiterdaten    : " & intAnzahlAktuell & vbCrLf & _
                                                                            "Darunter inaktuelle Mitarbeiterdaten  : " & intAnzahlInaktuell & vbCrLf & _
                                                                            "Darunter zu ändernde Mitarbeiterdaten : " & intAnzahlÄnderung & vbCrLf & vbCrLf & _
                                                                            "Darunter unerledigte Mitarbeiterdaten : " & intAnzahlUnerledigte & vbCrLf & vbCrLf & _
                                                                            "Hinweis: die zu ändernde Mitarbeiterdaten werden nicht automatisch in die Datenbank übertragen!"
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If

   
   Else
   
   If isloaded("Infofenster Datenimport") = True Then
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.ForeColor = vbRed
      Forms("Infofenster Datenimport").Form.MA_Rückmeldung_Ticker.Caption = "Es sind keine neuen Rückmeldungen von Gemeindemitarbeitern bei " & TempVars("DE_VER_URL").Value & " vorhanden!"
      If TempVars("Benutzer_Hinweiston").Value = 1 Then Call Play("a")
      End If
   
   End If



'Sprungmarke, falls keine Rückmeldung vorhanden ist
sprKeineNeueRückmeldung:


Set xmlDoc = Nothing


'Funktion erfolgreich durchgeführt
Funktion_XML_Datenimport_Rückmeldungen_PersGmd_Aktualisierung = True


Exit Function





sprFehler:
'Bewusst ohne Fehlermeldung: eigene Meldung zum XML-Fehler

Meldung "Fehlernummer XML    : " & xmlDoc.parseError.errorCode & vbCrLf & _
       "Fehlerursache XML   : " & xmlDoc.parseError.reason & vbCrLf & _
       "Fehler in Zeile XML : " & xmlDoc.parseError.Line & vbCrLf & _
       "Zeilentext XML      : " & xmlDoc.parseError.srcText & vbCrLf & vbCrLf & _
       "Fehlernummer        :" & Err.Number & vbCrLf & _
       "Fehlerbeschreibung  :" & Err.Description


'Fehler beim Durchführen der Funktion
Funktion_XML_Datenimport_Rückmeldungen_PersGmd_Aktualisierung = False


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Datenimport_PersGmd
' Autor          : Stefan
' Datum          : 27.03.2017
' Beschreibung   : Funktion, um die Mitarbeiterdaten aus der XML-Tabelle in das Importformular zu übernehmen
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Datenimport_PersGmd(intXMLid As Long) As Boolean

Dim bAdresseVorhanden As Boolean
Dim bEmailVorhanden As Boolean
Dim bTelefonVorhanden As Boolean
Dim bHandyVorhanden As Boolean
Dim bFaxVorhanden As Boolean
Dim bAdresseVorhandenVerknüpft As Boolean

Dim intAdresseVorhandenID As Integer
Dim intEmailVorhandenID As Integer
Dim intTelVorhandenID As Integer
Dim intHandyVorhandenID As Integer
Dim intFaxVorhandenID As Integer
Dim intGM_ID As Integer
Dim intPers_ID As Integer
Dim intAdr_ID As Integer
Dim intTelID As Integer
Dim intEmailID As Integer
Dim intHandyID As Integer
Dim intFaxID As Integer

Dim intPersAdr_ID As Integer
Dim intPersEmail_ID As Integer
Dim intPersTel_ID As Integer

'Variablen zurücksetzen
bAdresseVorhanden = False
bEmailVorhanden = False
bTelefonVorhanden = False
bHandyVorhanden = False
bFaxVorhanden = False
bAdresseVorhandenVerknüpft = False

On Error GoTo sprFehler


'Globale Variablen auslesen
intGM_ID = Forms("Hauptmenü").Unterformular_Import.Form.[GM_ID].Value
intPers_ID = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_ID].Value
intAdr_ID = Forms("Hauptmenü").Unterformular_Import.Form.[Adr_ID].Value
intEmailID = Forms("Hauptmenü").Unterformular_Import.Form.[Email_ID].Value
intTelID = Forms("Hauptmenü").Unterformular_Import.Form.[Tel_ID].Value
intHandyID = Forms("Hauptmenü").Unterformular_Import.Form.[Handy_ID].Value
intFaxID = Forms("Hauptmenü").Unterformular_Import.Form.[Fax_ID].Value



'Jetzt den Recordset für das Importmenü laden
If SPRecordsource("Prod_Aufruf_PersGmd_XML", "", intXMLid) = "" Then GoTo sprFehler

'Jetzt das Importmenü Gemeindemitarbeiter öffnen
DoCmd.OpenForm "Import Menü Gemeindemitarbeiter", acNormal, , , acFormEdit, acHidden



'Jetzt die Datengrundlage für die Unterformulare laden
If Forms("Import Menü Gemeindemitarbeiter")!Adr_ID.Value > 0 Then
   If SPRecordsource("Prod_Aufruf_Adresse", "_GX", Forms("Import Menü Gemeindemitarbeiter")!Adr_ID.Value) = "" Then GoTo sprFehler
   End If

If Forms("Import Menü Gemeindemitarbeiter")!Email_ID.Value > 0 Then
   If SPRecordsource("Prod_Aufruf_Emailadresse", "_GX", Forms("Import Menü Gemeindemitarbeiter")!Email_ID.Value) = "" Then GoTo sprFehler
   End If

If Forms("Import Menü Gemeindemitarbeiter")!Tel_ID.Value > 0 Then
   If SPRecordsource("Prod_Aufruf_Rufnummer", "_GXT", Forms("Import Menü Gemeindemitarbeiter")!Tel_ID.Value) = "" Then GoTo sprFehler
   End If

If Forms("Import Menü Gemeindemitarbeiter")!Handy_ID.Value > 0 Then
   If SPRecordsource("Prod_Aufruf_Rufnummer", "_GXH", Forms("Import Menü Gemeindemitarbeiter")!Handy_ID.Value) = "" Then GoTo sprFehler
   End If

If Forms("Import Menü Gemeindemitarbeiter")!Fax_ID.Value > 0 Then
   If SPRecordsource("Prod_Aufruf_Rufnummer", "_GXF", Forms("Import Menü Gemeindemitarbeiter")!Fax_ID.Value) = "" Then GoTo sprFehler
   End If

'Jetzt das Menü anzeigen
Forms("Import Menü Gemeindemitarbeiter").visible = True


'*** Person auf Änderungen hin überprüfen ***
If Person_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Pers_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Pers_weiter.Caption = "Änderungen übernehmen"
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Pers_überspringen.visible = True
   
   Else
   
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Pers_weiter.Caption = "Weiter"
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Pers_überspringen.visible = False
  
   End If



'*** Prüfen, ob die Adresse geändert wurde ***
If Adresse_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Adresse.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Adr_Optionen.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_ergänzen.visible = False
   
   'Falls vorher noch gar keine Adresse eingetragen war, Text ändern
   If (Forms("Hauptmenü").Unterformular_Import.Form.[Adr_ID].Value) = 0 Then
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_geändert_Bez").Caption = _
            "Die Adresse der Person ist (vorher keine eingetragen):"
      End If
   
   'Prüfen, ob die geänderte Adresse schon vorhanden ist - falls ja, ID holen
   intAdresseVorhandenID = Adresse_vorhanden
   
   If intAdresseVorhandenID <> 0 Then
      
      'Den Merker im Formular setzen
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent_Bez.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_existent").Value = True
      
      'Die ID ins Formular eintragen
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_ID_existent").Value = intAdresseVorhandenID
      
      'Die Adresse ist vorhanden - jetzt prüfen, ob sie auch schon mit der Person verknüpft ist
      If SPCount("PersAdr_ID", "PersAdr", "Pers_ID=" & intPers_ID & " AND Adr_ID=" & intAdresseVorhandenID) > 0 Then
         intPersAdr_ID = SPLookup("PersAdr_ID", "PersAdr", "Pers_ID=" & intPers_ID & " AND Adr_ID=" & intAdresseVorhandenID)
         End If
      
      If intPersAdr_ID > 0 Then
         
         'Den Merker im Formular setzen
         Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft_Bez.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_verknüpft").Value = True
         
         
         'Das Datum der aktuellen Adressverknüpfung hochstellen
         If SPAktionsabfrage("Prod_Update_PersAdr", 1, intPersAdr_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
                             
            Call Erfolgsmeldung(2, "Die neue Adressverknüpfung konnte nicht aktualisiert werden!", 1, True, False)
            End If

         'Das Datum der aktuellen Adresse hochstellen
         If SPAktionsabfrage("Prod_Update_Adresse", 1, intAdresseVorhandenID, , , , , , , , , 1, , , , , , , , , , _
                             Benutzername & " (automatisch nach MA-Rückmeldung GM_ID " & intGM_ID & ")", 1) = 0 Then
            Call Erfolgsmeldung(2, "Die neue Adresse konnte nicht aktualisiert werden!", 1, True, False)
            End If
            
            
         'Die ID der vorherigen Adressverknüpfung holen
         intPersAdr_ID = SPLookup("PersAdr_ID", "PersAdr", "Pers_ID=" & intPers_ID & " AND Adr_ID=" & intAdr_ID)
         
         'Jetzt die alte Adressverknüpfung auf inaktuell schalten
         If SPAktionsabfrage("Prod_Update_PersAdr", 1, intPersAdr_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(2, "Die alte Adressverknüpfung konnte nicht inaktuell geschalten werden!", 1, True, False, vbExclamation, "Fehlermeldung")
            Else
                       
            'Den Merker im Formular setzen
            Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell_Bez.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Adr_inaktuell").Value = True
               
            End If
            
         
         'Die Adresse ist zwar schon vorhanden - aber noch nicht mit der Person verknüpft
         Else
         
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_weiter.Caption = "Adresse verknüpfen"
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_überspringen.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_ergänzen.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft_Bez.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell_Bez.visible = False
         
         End If
      
            
      'Die Adresse ist noch nicht vorhanden - neu hinzufügen
      Else
      
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_weiter.Caption = "Adresse erstellen"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_überspringen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_ergänzen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Adr_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell_Bez.visible = False
      
      End If
   
   
   'Die Adresse wurde nicht geändert
   Else
   
   If Forms("Import Menü Gemeindemitarbeiter").Adr_ID.Value > 0 Then
      
      If SPCount("PersAdr_ID", "PersAdr", "Pers_ID=" & intPers_ID & " AND Adr_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.Adr_ID.Value) > 0 Then
         
         'ID der Adressverknüpfung holen
         intPersAdr_ID = SPLookup("PersAdr_ID", "PersAdr", "Pers_ID=" & intPers_ID & " AND Adr_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.Adr_ID.Value)
   
         'Das Datum der Adressverknüpfung hochstellen
         If SPAktionsabfrage("Prod_Update_PersAdr", 1, intPersAdr_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(2, "Die Adressverknüpfung konnte nicht aktualisiert werden!", 1, True, False)
            End If
         End If
   
            
      'Das Datum der Adresse hochstellen
      If SPAktionsabfrage("Prod_Update_Adresse", 1, Forms("Hauptmenü").Unterformular_Import.Form.Adr_ID.Value, , , , , , , , , 1, , , , , , , , , , _
                          Benutzername & " (automatisch nach MA-Rückmeldung GM_ID " & intGM_ID & ")", 1) = 0 Then
         Call Erfolgsmeldung(2, "Das Änderungsdatum der Adresse konnte nicht aktualisiert werden!", 1, True, False)
         End If
   
   
      'Jetzt die Formulare vorbereiten
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Adresse.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Adr_inaktuell_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_weiter.Caption = "Weiter"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Adr_überspringen.visible = False
      End If
   End If
   


'*** Prüfen, ob die Emailadresse geändert wurde ***
If Email_geändert() = True Then
      
   Forms("Import Menü Gemeindemitarbeiter").Email_geändert.Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Email.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Email_Optionen.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_ergänzen.visible = False
      
   'Falls vorher noch gar keine Emailadresse eingetragen war, Text ändern
   If (Forms("Hauptmenü").Unterformular_Import.Form.[Email_ID].Value) = 0 Then
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_geändert_Bez").Caption = _
            "Die Emailadresse der Person ist (vorher keine eingetragen):"
      End If
      
      
   'Prüfen, ob die geänderte Emailadresse schon vorhanden ist - falls ja, ID holen
   intEmailVorhandenID = Email_vorhanden
      
   If intEmailVorhandenID <> 0 Then
      
      'Den Merker im Formular setzen
      Forms("Import Menü Gemeindemitarbeiter").Email_existent.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Email_existent_Bez.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_existent").Value = True
      
      'Die ID ins Formular eintragen
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_ID_existent").Value = intEmailVorhandenID
      
      'Die Emailadresse ist vorhanden - jetzt prüfen, ob sie auch schon mit der Person verknüpft ist
      If SPCount("PersEmail_ID", "PersEmail", "Pers_ID=" & intPers_ID & " AND Email_ID=" & intEmailVorhandenID) > 0 Then
         intPersEmail_ID = SPLookup("PersEmail_ID", "PersEmail", "Pers_ID=" & intPers_ID & " AND Email_ID=" & intEmailVorhandenID)
         End If
      
      If intPersEmail_ID > 0 Then
              
         'Den Merker im Formular setzen
         Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft_Bez.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_verknüpft").Value = True
         
         'Jetzt die alte Emailverknüpfung auf inaktuell schalten
         If SPAktionsabfrage("Prod_Update_PersEmail", 1, intPersEmail_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                             1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
                         
            Call Erfolgsmeldung(2, "Die alte Verknüpfung mit der Emailadresse konnte nicht inaktuell geschalten werden!", 3, True, False, vbExclamation, "Fehlermeldung")
               
            Else
            
            'Den Merker im Formular setzen
            Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell_Bez.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_inaktuell").Value = True
               
            End If
            
            
         'Das Datum der aktuellen Verknüpfung mit der Emailadresse hochstellen
         intPersEmail_ID = SPLookup("PersEmail_ID", "PersEmail", "Pers_ID=" & intPers_ID & " AND Email_ID=" & intEmailVorhandenID)
         
         If SPAktionsabfrage("Prod_Update_PersEmail", 1, intPersEmail_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                             0, Null, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(2, "Die neue Verknüpfung mit der Emailadresse konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         'Das Datum der aktuellen Emailadresse hochstellen
         If SPAktionsabfrage("Prod_Update_Emailadresse", 1, intEmailVorhandenID, , , , , 1, , , , , TempVars("Benutzer_ID").Value, 1, "automatisch nach MA-Rückmeldung GM_ID " & intGM_ID) = 0 Then
            Call Erfolgsmeldung(1, "Die neue Verknüpfung mit der Emailadresse konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         
         'Die Emailadresse ist zwar schon vorhanden - aber noch nicht mit der Person verknüpft
         Else
         
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_weiter.Caption = "Emailadresse verknüpfen"
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_überspringen.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_ergänzen.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft_Bez.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell_Bez.visible = False
         
         End If
      
            
      'Die Emailadresse ist noch nicht vorhanden - neu hinzufügen
      Else
      
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_weiter.Caption = "Emailadresse erstellen"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_überspringen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_ergänzen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Email_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell_Bez.visible = False
      
            
            
      End If
   
   
   'Die Emailadresse wurde nicht geändert
   Else
   
   'Das Datum der Verknüpfung mit der Emailadresse hochstellen
   intPersEmail_ID = SPLookup("PersEmail_ID", "PersEmail", "Pers_ID=" & intPers_ID & " AND Email_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.[Email_ID].Value)
         
   If SPAktionsabfrage("Prod_Update_PersEmail", 1, intPersEmail_ID, , , , , , , "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                             0, Null, TempVars("Benutzer_ID").Value) = 0 Then
      Call Erfolgsmeldung(2, "Die Verknüpfung mit der Emailadresse konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
      End If
            
            
   'Das Datum der Emailadresse hochstellen
   If SPAktionsabfrage("Prod_Update_Emailadresse", 1, Forms("Hauptmenü").Unterformular_Import.Form.[Email_ID].Value, _
                       , , , , 1, , , , , TempVars("Benutzer_ID").Value, 1, "automatisch nach MA-Rückmeldung GM_ID " & intGM_ID) = 0 Then
   
      Call Erfolgsmeldung(1, "Das Änderungsdatum der Emailadresse konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
      End If
   
   
   'Jetzt die Formulare vorbereiten
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Email.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_Optionen.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_existent.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_existent_Bez.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_verknüpft_Bez.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Email_inaktuell_Bez.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_weiter.Caption = "Weiter"
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_überspringen.visible = False
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Email_ergänzen.visible = False
   
   End If
      
      

'*** Prüfen, ob die Rufnummer geändert wurde ***
If Telefon_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Telefon_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Telefon.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Tel_Optionen.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_ergänzen.visible = False
      
   'Falls vorher noch gar keine Rufnummer eingetragen war, Text ändern
   If (Forms("Hauptmenü").Unterformular_Import.Form.[Tel_ID].Value) = 0 Then
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Telefon_geändert_Bez").Caption = _
            "Die Rufnummer der Person ist (vorher keine eingetragen):"
      End If
      
   'Prüfen, ob die geänderte Rufnummer schon vorhanden ist - falls ja, ID holen
   intTelVorhandenID = Tel_vorhanden
      
   If intTelVorhandenID <> 0 Then
      
      'Den Merker im Formular setzen
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent_Bez.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Tel_existent").Value = True
      
      'Die ID ins Formular eintragen
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Tel_ID_existent").Value = intTelVorhandenID
      
      'Die Rufnummer ist vorhanden - jetzt prüfen, ob sie auch schon mit der Person verknüpft ist
      If Tel_verknüpft(intPers_ID, intTelVorhandenID, intGM_ID) = True Then
         
         'Den Merker im Formular setzen
         Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft_Bez.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Tel_verknüpft").Value = True
         
         'Jetzt die alte Verknüpfung zur Rufnummer auf inaktuell schalten
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intTelID)
         
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                             1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
         
            Call Erfolgsmeldung(1, "Die alte Verknüpfung mit der Rufnummer konnte nicht inaktuell geschalten werden!", 3, True, False, vbExclamation, "Fehlermeldung")
               
            Else
            
            'Den Merker im Formular setzen
            Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell_Bez.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Tel_inaktuell").Value = True
               
            End If
            
            
         'Das Datum der aktuellen Verknüpfung mit der Rufnummer hochstellen
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intTelVorhandenID)
  
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                    "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                    0, , TempVars("Benutzer_ID").Value) = 0 Then
         
            Call Erfolgsmeldung(1, "Die alte Verknüpfung mit der Rufnummer konnte nicht inaktuell geschalten werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         'Das Datum der aktuellen Rufnummer hochstellen
         If SPAktionsabfrage("Prod_Update_Rufnummer", 1, intTelVorhandenID, , , , , , , 0, 0, 1, "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
         
            Debug.Print "Die neue Verknüpfung mit der Rufnummer konnte nicht aktualisiert werden!"
            End If
            
            
         
         'Die Rufnummer ist zwar schon vorhanden - aber noch nicht mit der Person verknüpft
         Else
         
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_weiter.Caption = "Rufnummer verknüpfen"
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_überspringen.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_ergänzen.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft_Bez.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell_Bez.visible = False
         
         End If
      
            
      'Die Rufnummer ist noch nicht vorhanden - neu hinzufügen
      Else
      
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_weiter.Caption = "Rufnummer erstellen"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_überspringen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_ergänzen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Tel_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell_Bez.visible = False
      
            
            
      End If
   
   
   'Die Rufnummer wurde nicht geändert
   Else
   
   
   If Forms("Hauptmenü").Unterformular_Import.Form.[Tel_ID].Value > 0 Then
   
      'Das Datum der Verknüpfung mit der Rufnummer hochstellen
      intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.[Tel_ID].Value)
   
      If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                          "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Die Verknüpfung mit der Rufnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
            
            
      'Das Datum der Rufnummer hochstellen
      If SPAktionsabfrage("Prod_Update_Rufnummer", 1, Forms("Hauptmenü").Unterformular_Import.Form.[Tel_ID].Value, _
                                 , , , , , , 0, 0, 1, "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Das Änderungsdatum der Rufnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
   
   
      'Jetzt die Formulare vorbereiten
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Telefon.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Tel_inaktuell_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_weiter.Caption = "Weiter"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Tel_überspringen.visible = False
      End If
   End If
   


'*** Prüfen, ob die Handynummer geändert wurde ***
If Handy_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Handy.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Handy_Optionen.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_ergänzen.visible = False
      
   'Falls vorher noch gar keine Handynummer eingetragen war, Text ändern
   If (Forms("Hauptmenü").Unterformular_Import.Form.[Handy_ID].Value) = 0 Then
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_geändert_Bez").Caption = _
            "Die Handynummer der Person ist (vorher keine eingetragen):"
      End If
     
      
   'Prüfen, ob die geänderte Handynummer schon vorhanden ist - falls ja, ID holen
   intHandyVorhandenID = Handy_vorhanden
      
   If intHandyVorhandenID <> 0 Then
      
      'Den Merker im Formular setzen
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent_Bez.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_existent").Value = True
      
      'Die ID ins Formular eintragen
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_ID_existent").Value = intHandyVorhandenID
      
      'Die Handynummer ist vorhanden - jetzt prüfen, ob sie auch schon mit der Person verknüpft ist
      If Tel_verknüpft(intPers_ID, intHandyVorhandenID, intGM_ID) = True Then
         
         'Den Merker im Formular setzen
         Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft_Bez.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_verknüpft").Value = True
         
         'Jetzt die alte Verknüpfung zur Handynummer auf inaktuell schalten
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intHandyID)
         
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                    "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, _
                    1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
         
            Call Erfolgsmeldung(1, "Die alte Verknüpfung mit der Handynummer konnte nicht inaktuell geschalten werden!", 3, True, False, vbExclamation, "Fehlermeldung")
               
            Else
            
            'Den Merker im Formular setzen
            Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell_Bez.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Handy_inaktuell").Value = True
               
            End If
            
            
         'Das Datum der aktuellen Verknüpfung mit der Handynummer hochstellen
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intHandyVorhandenID)
         
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Die neue Verknüpfung mit der Handynummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         'Das Datum der aktuellen Handynummer hochstellen
         If SPAktionsabfrage("Prod_Update_Rufnummer", 1, intHandyVorhandenID, , , , , , , 1, 0, 1, _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Die neue Verknüpfung mit der Handynummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         
         'Die Handynummer ist zwar schon vorhanden - aber noch nicht mit der Person verknüpft
         Else
         
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_weiter.Caption = "Handynummer verknüpfen"
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_überspringen.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_ergänzen.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft_Bez.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell_Bez.visible = False
         
         End If
      
            
      'Die Handynummer ist noch nicht vorhanden - neu hinzufügen
      Else
      
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_weiter.Caption = "Handynummer erstellen"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_überspringen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_ergänzen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Handy_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell_Bez.visible = False
            
      End If
   
   
   'Die Handynummer wurde nicht geändert
   Else
   
   If Forms("Hauptmenü").Unterformular_Import.Form.Handy_ID.Value > 0 Then
   
      'Das Datum der Verknüpfung mit der Handynummer hochstellen
      intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.[Handy_ID].Value)
   
      If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                          "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Die Verknüpfung mit der Handynummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
            
            
      'Das Datum der Handynummer hochstellen
      If SPAktionsabfrage("Prod_Update_Rufnummer", 1, Forms("Hauptmenü").Unterformular_Import.Form.[Handy_ID].Value, , , , , , , 1, 0, 1, _
                          "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Das Änderungsdatum der Handynummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
   
   
      'Jetzt die Formulare vorbereiten
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Handy.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Handy_inaktuell_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_weiter.Caption = "Weiter"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Handy_überspringen.visible = False
      End If
   End If
   



'*** Prüfen, ob die Faxnummer geändert wurde ***
If Fax_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Fax.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Fax_Optionen.visible = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_ergänzen.visible = False
      
   'Falls vorher noch gar keine Faxnummer eingetragen war, Text ändern
   If (Forms("Hauptmenü").Unterformular_Import.Form.[Fax_ID].Value) = 0 Then
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_geändert_Bez").Caption = _
            "Die Faxnummer der Person ist (vorher keine eingetragen):"
      End If
     
      
   'Prüfen, ob die geänderte Faxnummer schon vorhanden ist - falls ja, ID holen
   intFaxVorhandenID = Fax_vorhanden
      
   If intFaxVorhandenID <> 0 Then
      
      'Den Merker im Formular setzen
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent_Bez.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_existent").Value = True
      
      'Die ID ins Formular eintragen
      Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_ID_existent").Value = intFaxVorhandenID
      
      'Die Faxnummer ist vorhanden - jetzt prüfen, ob sie auch schon mit der Person verknüpft ist
      If Tel_verknüpft(intPers_ID, intFaxVorhandenID, intGM_ID) = True Then
         
         'Den Merker im Formular setzen
         Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft_Bez.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_verknüpft").Value = True
         
         'Jetzt die alte Verknüpfung zur Faxnummer auf inaktuell schalten
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intFaxID)
         
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 1, Datum, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Die alte Verknüpfung mit der Faxnummer konnte nicht inaktuell geschalten werden!", 3, True, False, vbExclamation, "Fehlermeldung")
               
            Else
            
            'Den Merker im Formular setzen
            Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell_Bez.visible = True
            Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Fax_inaktuell").Value = True
               
            End If
            
            
         'Das Datum der aktuellen Verknüpfung mit der Faxnummer hochstellen
         intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & intFaxVorhandenID)
   
         If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Die neue Verknüpfung mit der Faxnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         'Das Datum der aktuellen Faxnummer hochstellen
         If SPAktionsabfrage("Prod_Update_Rufnummer", 1, intFaxVorhandenID, , , , , , , 0, 1, 1, _
                             "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
            Call Erfolgsmeldung(1, "Die neue Verknüpfung mit der Faxnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
            End If
            
            
         'Die Faxnummer ist zwar schon vorhanden - aber noch nicht mit der Person verknüpft
         Else
         
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_weiter.Caption = "Faxnummer verknüpfen"
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_überspringen.visible = True
         Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_ergänzen.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft_Bez.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell.visible = False
         Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell_Bez.visible = False
         
         End If
      
            
      'Die Faxnummer ist noch nicht vorhanden - neu hinzufügen
      Else
      
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_weiter.Caption = "Faxnummer erstellen"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_überspringen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_ergänzen.visible = True
      Forms("Import Menü Gemeindemitarbeiter").Fax_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell_Bez.visible = False
            
      End If
   
   
   'Die Faxnummer wurde nicht geändert
   Else
   
   If Forms("Hauptmenü").Unterformular_Import.Form.[Fax_ID].Value > 0 Then
   
      'Das Datum der Verknüpfung mit der Faxnummer hochstellen
      intPersTel_ID = SPLookup("PersTel_ID", "PersTel", "Pers_ID=" & intPers_ID & " AND Tel_ID=" & Forms("Hauptmenü").Unterformular_Import.Form.[Fax_ID].Value)
   
      If SPAktionsabfrage("Prod_Update_PersTel", 1, intPersTel_ID, , , , , , , _
                          "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, 0, , TempVars("Benutzer_ID").Value) = 0 Then
         Call Erfolgsmeldung(1, "Die Verknüpfung mit der Faxnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
            
            
      'Das Datum der Faxnummer hochstellen
      If SPAktionsabfrage("Prod_Update_Rufnummer", 1, Forms("Hauptmenü").Unterformular_Import.Form.[Fax_ID].Value, , , , , , , 0, 1, 1, _
                          "Automatisch aktualisiert nach MA-Rückmeldung GM_ID " & intGM_ID, TempVars("Benutzer_ID").Value) = 0 Then
                          Call Erfolgsmeldung(1, "Das Änderungsdatum der Faxnummer konnte nicht aktualisiert werden!", 3, True, False, vbExclamation, "Fehlermeldung")
         End If
   
   
      'Jetzt die Formulare vorbereiten
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Unterformular_Fax.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_Optionen.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_existent_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_verknüpft_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Fax_inaktuell_Bez.visible = False
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_weiter.Caption = "Weiter"
      Forms("Import Menü Gemeindemitarbeiter").Datenimport_Fax_überspringen.visible = False
      End If
   End If




'*** Prüfen, ob die Mitarbeiterdaten geändert wurde ***
If PersGmd_geändert() = True Then
   
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("PersGmd_geändert").Value = True
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_PersGmd_weiter.Caption = "Import abschließen"
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_PersGmd_überspringen.visible = True
   
   
   'Die Mitarbeiterdaten wurden nicht geändert
   Else
   
   
   'Das Datum der Gemeindemitarbeit hochstellen - zuletzt geändert am: 28.10.2020
   If SPAktionsabfrage("Prod_Update_PersGmd", 1, Forms("Hauptmenü").Unterformular_Import.Form.PersGmd_ID.Value, , , , , , _
                       , , , , , , , , , , , 0, , TempVars("Benutzer_ID").Value, 1, "automatisch nach MA-Rückmeldung GM_ID " & intGM_ID) = 0 Then
      Call Erfolgsmeldung(2, "Die Gemeindemitarbeit konnte nicht aktualisiert werden!", 1, True, False, vbExclamation, "Fehlermeldung")
      End If
   
   
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_PersGmd_weiter.Caption = "Weiter"
   Forms("Import Menü Gemeindemitarbeiter").Datenimport_PersGmd_überspringen.visible = False
     
   
   End If



'Funktion erfolgreich durchlaufen
Funktion_Datenimport_PersGmd = True



Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Gemeindemitarbeiter", "Funktion_Datenimport_PersGmd")
   End If
Funktion_Datenimport_PersGmd = False

End Function


'** 3a) Person auf Änderungen überprüfen **

Function Person_geändert() As Boolean

Dim varPerson(0 To 10, 2) As Variant
Dim strFilter As String
Dim bPersonVerändert As Boolean
Dim i As Integer


On Error GoTo sprFehler


'Prüfen, ob das Importmenü schon geöffenet ist - sonst jetzt öffnen
If isloaded("Import Menü Gemeindemitarbeiter") = False Then
   DoCmd.OpenForm "Import Menü Gemeindemitarbeiter", acNormal, , , acFormEdit, acWindowNormal
   End If


'Zuerst einmal alle Variablen für die Person übernehmen
varPerson(0, 0) = "Pers_ID"
varPerson(1, 0) = "Pers_Nachname"
varPerson(2, 0) = "Pers_Geburtsname"
varPerson(3, 0) = "Pers_Vorname"
varPerson(4, 0) = "Pers_Vorname_Weitere"
varPerson(5, 0) = "Pers_Geburtsdatum"
varPerson(6, 0) = "Pers_Geburtsort"
varPerson(7, 0) = "Pers_Geschlecht"
varPerson(8, 0) = "Pers_Religion"
varPerson(0, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_ID].Value
varPerson(1, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Nachname].Value
varPerson(2, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Geburtsname].Value
varPerson(3, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Vorname].Value
varPerson(4, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Vorname_Weitere].Value
varPerson(5, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Geburtsdatum].Value
varPerson(6, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Geburtsort].Value
varPerson(7, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Geschlecht].Value
varPerson(8, 1) = Forms("Hauptmenü").Unterformular_Import.Form.[Pers_Religion].Value


'Jetzt alle Werte abprüfen
For i = 1 To 8
    
    strFilter = ""
    strFilter = Funktion_PersGmd_XML_Filter(varPerson(0, 0), varPerson(0, 1), varPerson(i, 0), varPerson(i, 1))
    If strFilter = "" Then GoTo sprLeererWertPers
    
    If SPCount("Pers_ID", "Personen", strFilter) = 0 Then
       varPerson(i, 2) = True
       bPersonVerändert = True
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).ControlSource = ""
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).Value = varPerson(i, 1)
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).ForeColor = vbRed
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).enabled = True
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).Locked = False
              
       Else
       varPerson(i, 2) = False
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).ForeColor = -2147483615
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).enabled = False
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varPerson(i, 0)).Locked = True
       
       End If
       
       
sprLeererWertPers:
       
    Next i


'Ermittelten Wert übernehmen
Person_geändert = bPersonVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Person_geändert")
Person_geändert = False

End Function


'** 3b) Adresse auf Änderungen überprüfen **

Function Adresse_geändert() As Boolean

Dim varAdresse(0 To 10, 2) As Variant
Dim bAdresseVerändert As Boolean
Dim i As Integer
Dim strFilter As String


On Error GoTo sprFehler


'Zuerst einmal alle Variablen für die Adresse übernehmen
varAdresse(0, 0) = "Adr_ID"
varAdresse(1, 0) = "Adr_Straße"
varAdresse(2, 0) = "Adr_Nr_von"
varAdresse(3, 0) = "Adr_Buchstabe"
varAdresse(4, 0) = "Adr_PLZ"
varAdresse(5, 0) = "Adr_Ort"
varAdresse(6, 0) = "Adr_Zusatz"
varAdresse(0, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_ID.Value
varAdresse(1, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_Straße.Value
varAdresse(2, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_Nr_von.Value
varAdresse(3, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_Buchstabe.Value
varAdresse(4, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_PLZ.Value
varAdresse(5, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_Ort.Value
varAdresse(6, 1) = Forms("Import Menü Gemeindemitarbeiter").Adr_Zusatz.Value



'Jetzt alle Werte abprüfen
For i = 1 To 6
    
    strFilter = ""
    strFilter = Funktion_PersGmd_XML_Filter(varAdresse(0, 0), varAdresse(0, 1), varAdresse(i, 0), varAdresse(i, 1))
    If strFilter = "" Then GoTo sprLeererWertAdr
    
    If SPCount("Adr_ID", "Adressen", strFilter) = 0 Then
       varAdresse(i, 2) = True
       bAdresseVerändert = True
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).ControlSource = ""
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).Value = varAdresse(i, 1)
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).ForeColor = vbRed
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).enabled = True
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).Locked = False
       
       Else
       varAdresse(i, 2) = False
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).ForeColor = -2147483615
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).enabled = False
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varAdresse(i, 0)).Locked = True
       
       End If
       
             
       
sprLeererWertAdr:
       
    Next i



'Ermittelten Wert übernehmen
Adresse_geändert = bAdresseVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Adresse_geändert")
Adresse_geändert = False


End Function


'** 3c) Emailadresse auf Änderungen überprüfen **

Function Email_geändert() As Boolean

Dim strEmail_Adresse As String
Dim bEmailVerändert As Boolean
Dim strFilter As String


On Error GoTo sprFehler


strEmail_Adresse = Forms("Import Menü Gemeindemitarbeiter").Email_Adresse.Value

strFilter = ""
strFilter = "Email_ID=" & Forms("Import Menü Gemeindemitarbeiter").Email_ID.Value & " AND " & _
            "Email_Adresse='" & strEmail_Adresse & "'"



If SPCount("Email_ID", "Emailadressen", strFilter) = 0 Then
   bEmailVerändert = True
       
   'Die Daten ins Importmenü übertragen
   Forms("Import Menü Gemeindemitarbeiter").Email_Adresse.ControlSource = ""
   Forms("Import Menü Gemeindemitarbeiter").Email_Adresse.Value = strEmail_Adresse
   Forms("Import Menü Gemeindemitarbeiter").Email_Adresse.ForeColor = vbRed
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_Adresse").enabled = True
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_Adresse").Locked = False
       
   Else
       
   'Die Daten ins Importmenü übertragen
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_Adresse").ForeColor = -2147483615
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_Adresse").enabled = False
   Forms("Import Menü Gemeindemitarbeiter").Controls.Item("Email_Adresse").Locked = True
       
   End If


'Ermittelten Wert übernehmen
Email_geändert = bEmailVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Email_geändert")
Email_geändert = False


End Function


'** 3d) Rufnummer auf Änderungen überprüfen **

Function Telefon_geändert() As Boolean


Dim varTelefon(0 To 5, 2) As Variant
Dim bTelefonVerändert As Boolean
Dim i As Integer
Dim strFilter As String



On Error GoTo sprFehler


'Zuerst einmal alle Variablen für die Person übernehmen
varTelefon(0, 0) = "Tel_ID"
varTelefon(1, 0) = "Tel_Landesvorwahl"
varTelefon(2, 0) = "Tel_Vorwahl"
varTelefon(3, 0) = "Tel_Rufnummer"
varTelefon(0, 1) = Forms("Import Menü Gemeindemitarbeiter").Tel_ID.Value
varTelefon(1, 1) = Forms("Import Menü Gemeindemitarbeiter").Tel_Landesvorwahl.Value
varTelefon(2, 1) = Forms("Import Menü Gemeindemitarbeiter").Tel_Vorwahl.Value
varTelefon(3, 1) = Forms("Import Menü Gemeindemitarbeiter").Tel_Rufnummer.Value



'Jetzt alle Werte abprüfen
For i = 1 To 3
    
    strFilter = ""
    strFilter = Funktion_PersGmd_XML_Filter(varTelefon(0, 0), varTelefon(0, 1), varTelefon(i, 0), varTelefon(i, 1))
    If strFilter = "" Then GoTo sprLeererWertTel
    
    
    If SPCount("Tel_ID", "Rufnummern", strFilter) = 0 Then
       varTelefon(i, 2) = True
       bTelefonVerändert = True
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).ControlSource = ""
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).Value = varTelefon(i, 1)
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).ForeColor = vbRed
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).enabled = True
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).Locked = False
       
       Else
       varTelefon(i, 2) = False
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).ForeColor = -2147483615
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).enabled = False
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(varTelefon(i, 0)).Locked = True
       
       End If
    
       
       
sprLeererWertTel:
       
    Next i


'Ermittelten Wert übernehmen
Telefon_geändert = bTelefonVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Telefon_geändert")
Telefon_geändert = False


End Function


'** 3e) Handy auf Änderungen überprüfen **

Function Handy_geändert() As Boolean

Dim varHandy(0 To 5, 2) As Variant
Dim strTemp As String
Dim bHandyVerändert As Boolean
Dim i As Integer
Dim strFilter As String


On Error GoTo sprFehler



'Zuerst einmal alle Variablen für die Handynummer übernehmen
varHandy(0, 0) = "Tel_ID"
varHandy(1, 0) = "Tel_Landesvorwahl"
varHandy(2, 0) = "Tel_Vorwahl"
varHandy(3, 0) = "Tel_Rufnummer"
varHandy(0, 1) = Forms("Import Menü Gemeindemitarbeiter").Handy_ID.Value
varHandy(1, 1) = Forms("Import Menü Gemeindemitarbeiter").Handy_Landesvorwahl.Value
varHandy(2, 1) = Forms("Import Menü Gemeindemitarbeiter").Handy_Vorwahl.Value
varHandy(3, 1) = Forms("Import Menü Gemeindemitarbeiter").Handy_Rufnummer.Value



'Jetzt alle Werte abprüfen
For i = 1 To 3
    
    strFilter = ""
    strFilter = Funktion_PersGmd_XML_Filter(varHandy(0, 0), varHandy(0, 1), varHandy(i, 0), varHandy(i, 1))
    If strFilter = "" Then GoTo sprLeererWertHandy
    
    'Feldname anpassen - die Handynummer wird ja auch in der Tabelle "Rufnummern" gesucht
    strTemp = Replace(varHandy(i, 0), "Tel_", "Handy_")
        
        
    If SPCount("Tel_ID", "Rufnummern", strFilter) = 0 Then
       varHandy(i, 2) = True
       bHandyVerändert = True
           
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ControlSource = ""
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Value = varHandy(i, 1)
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ForeColor = vbRed
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).enabled = True
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Locked = False
       
       Else
       varHandy(i, 2) = False
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ForeColor = -2147483615
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).enabled = False
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Locked = True
       
       End If
       
       
sprLeererWertHandy:
       
    Next i



'Ermittelten Wert übernehmen
Handy_geändert = bHandyVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Handy_geändert")
Handy_geändert = False


End Function


'** 3f) Fax auf Änderungen überprüfen **

Function Fax_geändert() As Boolean

Dim varFax(0 To 5, 2) As Variant
Dim bFaxVerändert As Boolean
Dim i As Integer
Dim strFilter As String
Dim strTemp As String



On Error GoTo sprFehler


'Zuerst einmal alle Variablen für die Person übernehmen
varFax(0, 0) = "Tel_ID"
varFax(1, 0) = "Tel_Landesvorwahl"
varFax(2, 0) = "Tel_Vorwahl"
varFax(3, 0) = "Tel_Rufnummer"
varFax(0, 1) = Forms("Import Menü Gemeindemitarbeiter").Fax_ID.Value
varFax(1, 1) = Forms("Import Menü Gemeindemitarbeiter").Fax_Landesvorwahl.Value
varFax(2, 1) = Forms("Import Menü Gemeindemitarbeiter").Fax_Vorwahl.Value
varFax(3, 1) = Forms("Import Menü Gemeindemitarbeiter").Fax_Rufnummer.Value



'Jetzt alle Werte abprüfen
For i = 1 To 3
    
    strFilter = ""
    strFilter = Funktion_PersGmd_XML_Filter(varFax(0, 0), varFax(0, 1), varFax(i, 0), varFax(i, 1))
    If strFilter = "" Then GoTo sprLeererWertFax
    
    'Feldname anpassen - die Faxnummer wird ja auch in der Tabelle "Rufnummern" gesucht
    strTemp = Replace(varFax(i, 0), "Tel_", "Fax_")
    
    If SPCount("Tel_ID", "Rufnummern", strFilter) = 0 Then
       varFax(i, 2) = True
       bFaxVerändert = True
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ControlSource = ""
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Value = varFax(i, 1)
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ForeColor = vbRed
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).enabled = True
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Locked = False
       
       Else
       varFax(i, 2) = False
       
       'Die Daten ins Importmenü übertragen
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).ForeColor = -2147483615
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).enabled = False
       Forms("Import Menü Gemeindemitarbeiter").Controls.Item(strTemp).Locked = True
       
       End If
       
       
sprLeererWertFax:
       
    Next i


'If bFaxVerändert = True Then
'   Debug.Print "Die Angaben zur Faxnummer wurden verändert!"
'   Else
'   Debug.Print "Die Angaben zur Faxnummer wurden NICHT verändert!"
'   End If



'Ermittelten Wert übernehmen
Fax_geändert = bFaxVerändert

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Fax_geändert")
Fax_geändert = False


End Function


'TODO: 29.10.2020 Mit der Umstellung auf Katalogwerte muss die Änderungsprüfung vollständig überarbeitet werden

'** 3g) Gemeindemitarbeit auf Änderungen überprüfen **

Function PersGmd_geändert() As Boolean
'Wahr, wenn zu dieser Rückmeldung noch offene Aufgabenänderungen vorliegen (neue oder beendete
'Aufgaben). Lädt dazu die Liste auf der Seite "7. Mitarbeit" des Import Menü Gemeindemitarbeiter.
'(28.11.2026: ersetzt den Vergleich der früheren Ja/Nein-Felder der Aufgaben)
On Error GoTo sprFehler

Dim lngXML_ID As Long

lngXML_ID = Forms("Import Menü Gemeindemitarbeiter")!PersGmd_XML_ID.Value

'Liste der gemeldeten Aufgabenänderungen laden
If SPRecordsource("Prod_Aufruf_PersGmd_Mitarbeiter_XML", "_GX", lngXML_ID) = "" Then GoTo sprFehler
Forms("Import Menü Gemeindemitarbeiter").Unterformular_Aufgaben.Form.RecordSource = "ptProd_Aufruf_PersGmd_Mitarbeiter_XML_GX"

PersGmd_geändert = (SPCount("PGMX_ID", "PersGmd_Mitarbeiter_XML", "PersGmd_XML_ID=" & lngXML_ID & " AND PGMX_Status=0") > 0)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
PersGmd_geändert = False
Call Fehler("Gemeindemitarbeiter", "PersGmd_geändert")

End Function


'*** Jetzt mit den Erkenntnissen prüfen, ob die geänderten Werte bereits bestehende Datensätze abbilden ***


'** 3h) Prüfen, ob die Adresse vorhanden ist **

Function Adresse_vorhanden() As Long

On Error GoTo sprFehler
  
  
  
'Den Suchfilter zurücksetzen
Erase varSuchFilter

'Suchvariablen befüllen
varSuchFilter(1, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_Straße].Value
varSuchFilter(2, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_Nr_von].Value
varSuchFilter(3, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_Buchstabe].Value
varSuchFilter(4, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_PLZ].Value
varSuchFilter(5, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_Ort].Value
varSuchFilter(6, 0) = Forms("Import Menü Gemeindemitarbeiter").[Adr_Zusatz].Value



'SQL-Commands befüllen
varSuchFilter(1, 1) = "Adr_Straße='"
varSuchFilter(2, 1) = "Adr_Nr_von="
varSuchFilter(3, 1) = "Adr_Buchstabe='"
varSuchFilter(4, 1) = "Adr_PLZ='"
varSuchFilter(5, 1) = "Adr_Ort='"
varSuchFilter(6, 1) = "Adr_Zusatz='"


'Filter mit entsprechender Funktion zusammenbasteln
Call Funktion_Filter_zusammensetzen
   
'Wenn gar kein Feld ausgewählt wurde - jetzt aussteigen
If IsEmpty(varSuchFilter(0, 1)) Then GoTo sprKeinErgebnis
   

'Prüfen, ob die Adresse vorhanden ist
If SPCount("Adr_ID", "Adressen", CStr(varSuchFilter(0, 1))) = 0 Then GoTo sprKeinErgebnis
   
'Jetzt die ID der Adresse übergeben
Adresse_vorhanden = SPLookup("Adr_ID", "Adressen", CStr(varSuchFilter(0, 1)))
         
         
         
Exit Function
         
         
sprKeinErgebnis:
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Adresse_vorhanden")
         
Adresse_vorhanden = 0
        
End Function
         
         


'** 3j) Prüfen, ob die Emailadresse vorhanden ist **

Function Email_vorhanden() As Long

On Error GoTo sprFehler
  
Dim strFilter As String


'Filter zusammensetzen
strFilter = "Email_Adresse='" & Forms("Import Menü Gemeindemitarbeiter").Email_Adresse.Value & "'"

'Prüfen, ob die Emailadresse vorhanden ist
If SPCount("Email_ID", "Emailadressen", strFilter) = 0 Then GoTo sprKeinErgebnis
   
'Jetzt die ID der Emailadresse übergeben
Email_vorhanden = SPLookup("Email_ID", "Emailadressen", strFilter)
         
         
         
Exit Function
         
         
sprKeinErgebnis:
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Email_vorhanden")
         
Email_vorhanden = 0
        
End Function
         
        


'** 3l) Prüfen, ob die Rufnummer vorhanden ist **

Function Tel_vorhanden() As Long

On Error GoTo sprFehler
  
  
  
'Den Suchfilter zurücksetzen
Erase varSuchFilter

'Suchvariablen befüllen
varSuchFilter(1, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Tel_Landesvorwahl].Value
varSuchFilter(2, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Tel_Vorwahl].Value
varSuchFilter(3, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Tel_Rufnummer].Value


'SQL-Commands befüllen
varSuchFilter(1, 1) = "Tel_Landesvorwahl="
varSuchFilter(2, 1) = "Tel_Vorwahl="
varSuchFilter(3, 1) = "Tel_Rufnummer="


'Filter mit entsprechender Funktion zusammenbasteln
Call Funktion_Filter_zusammensetzen
   
'Wenn gar kein Feld ausgewählt wurde - jetzt aussteigen
If IsEmpty(varSuchFilter(0, 1)) Then GoTo sprKeinErgebnis
   

'Prüfen, ob die Rufnummer vorhanden ist
If SPCount("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1))) = 0 Then GoTo sprKeinErgebnis
   
'Jetzt die ID der Rufnummer übergeben
Tel_vorhanden = SPLookup("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1)))
         
         
         
Exit Function
         
         
sprKeinErgebnis:
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Tel_vorhanden")
         
Tel_vorhanden = 0
        
End Function
         
         
'** 3m) Prüfen, ob die Handynummer vorhanden ist **

Function Handy_vorhanden() As Long

On Error GoTo sprFehler
  
  
  
'Den Suchfilter zurücksetzen
Erase varSuchFilter

'Suchvariablen befüllen
varSuchFilter(1, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Handy_Landesvorwahl].Value
varSuchFilter(2, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Handy_Vorwahl].Value
varSuchFilter(3, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Handy_Rufnummer].Value


'SQL-Commands befüllen
varSuchFilter(1, 1) = "Tel_Landesvorwahl="
varSuchFilter(2, 1) = "Tel_Vorwahl="
varSuchFilter(3, 1) = "Tel_Rufnummer="


'Filter mit entsprechender Funktion zusammenbasteln
Call Funktion_Filter_zusammensetzen
   
'Wenn gar kein Feld ausgewählt wurde - jetzt aussteigen
If IsEmpty(varSuchFilter(0, 1)) Then GoTo sprKeinErgebnis
   

'Prüfen, ob die Rufnummer vorhanden ist
If SPCount("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1))) = 0 Then GoTo sprKeinErgebnis
   
'Jetzt die ID der Rufnummer übergeben
Handy_vorhanden = SPLookup("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1)))
         
         
         
Exit Function
         
         
sprKeinErgebnis:
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Handy_vorhanden")
         
Handy_vorhanden = 0
        
End Function
         
         
'** 3n) Prüfen, ob die Handynummer vorhanden ist **

Function Fax_vorhanden() As Long

On Error GoTo sprFehler
  
  
  
'Den Suchfilter zurücksetzen
Erase varSuchFilter

'Suchvariablen befüllen
varSuchFilter(1, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Fax_Landesvorwahl].Value
varSuchFilter(2, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Fax_Vorwahl].Value
varSuchFilter(3, 0) = Forms("Hauptmenü").Unterformular_Import.Form.[Fax_Rufnummer].Value


'SQL-Commands befüllen
varSuchFilter(1, 1) = "Tel_Landesvorwahl="
varSuchFilter(2, 1) = "Tel_Vorwahl="
varSuchFilter(3, 1) = "Tel_Rufnummer="


'Filter mit entsprechender Funktion zusammenbasteln
Call Funktion_Filter_zusammensetzen
   
'Wenn gar kein Feld ausgewählt wurde - jetzt aussteigen
If IsEmpty(varSuchFilter(0, 1)) Then GoTo sprKeinErgebnis
   

'Prüfen, ob die Rufnummer vorhanden ist
If SPCount("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1))) = 0 Then GoTo sprKeinErgebnis
   
'Jetzt die ID der Rufnummer übergeben
Fax_vorhanden = SPLookup("Tel_ID", "Rufnummern", CStr(varSuchFilter(0, 1)))
         
         
         
Exit Function
         
         
sprKeinErgebnis:
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Fax_vorhanden")
         
Fax_vorhanden = 0
        
End Function
         
         
                  
'** 3o) Prüfen, ob die Rufnummer bereits verknüpft ist **

Function Tel_verknüpft(intPers_ID As Integer, inTel_ID As Integer, intGM_ID As Integer) As Boolean
         
         
On Error GoTo sprFehler
         
        

'Die neu eingegebene Rufnummer ist vorhanden - jetzt prüfen, ob sie auch mit der Person verknüpft ist
If SPCount("PersTel_ID", "PersTel", "Tel_ID=" & inTel_ID & " AND " & _
          "Pers_ID=" & intPers_ID) > 0 Then
             
  
   'Funktion erfolgreich ausgeführt
   Tel_verknüpft = True
 
 
   Else
   
   'Funktion erfolgreich ausgeführt
   Tel_verknüpft = False
   
   End If
 
 
Exit Function
 
 
 
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Tel_verknüpft")
Tel_verknüpft = False
 
 

End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Newsletter_Gemeindemitarbeiter_Start
' Autor           : Stefan
' Datum           : 31.10.2020
' Letzte Änderung : 02.11.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Newsletter_Gemeindemitarbeiter_Start(intSuchformular_Art As Integer)




On Error GoTo sprFehler




'Die Datengrundlage für die verfügbaren Gemeindemitarbeiter erstellen
If SPAktionsabfrage("Prod_Suche_Newsletter_Gmd_MA", 1, 1, TempVars("Benutzer_ID").Value, Null, Null, Null, Null, Null, 0) = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Austragen des ausgewählten Suchkriteriums!", 2, True)
   End If

'Die Datengrundlage für die verfügbaren Gemeindemitarbeiter laden
If SPRecordsource("Prod_Suche_Newsletter_Gmd_MA", "_VF", 2, TempVars("Benutzer_ID").Value, Null, Null, Null, Null, Null, 0) = "" Then GoTo sprFehler

'Die Datengrundlage für die ausgewählten Gemeindemitarbeiter laden
If SPRecordsource("Prod_Suche_Newsletter_Gmd_MA", "_AF", 3, TempVars("Benutzer_ID").Value, Null, Null, Null, Null, Null, 0) = "" Then GoTo sprFehler


'Datengrundlage für die Art der Gemeindemitarbeit
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_35_0") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_35_0", 4, 35) = "" Then GoTo sprFehler
   End If


'Das Unterformular für die Newslettersuche nach Gemeindemitarbeitern einstellen
Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche Gemeindemitarbeiter"
Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Erwachsenenverband.Value = TempVars("VER_Name").Value



'Berücksichtigung der Herkunftsart / des Aufrufzwecks
Forms("Hauptmenü").Unterformular_Newsletter.Form.Suchformular_Art.Value = intSuchformular_Art


Select Case intSuchformular_Art
       
       'Reguläre Mitarbeitersuche E-Mailversand
       Case Is = 1
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung_Bez.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Bild_Postversand.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Hinweis_Newslettersperren.Caption = "E-Mailadressen mit Newsletter-sperren werden nicht angezeigt!"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Gruppieren_Bez.Caption = "Gleiche E-Mailadressen zusammenfassen"

            
       'Mitarbeitersuche E-Mailversand für Datenaktualisierung
       Case Is = 2
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung.visible = True
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung_Bez.visible = True
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Bild_Postversand.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Hinweis_Newslettersperren.Caption = "E-Mailadressen mit Newsletter-sperren werden nicht angezeigt!"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Gruppieren_Bez.Caption = "Gleiche E-Mailadressen zusammenfassen"
       
       'Mitarbeitersuche Postversand
       Case Is = 3
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Tage_seit_Aktualisierung_Bez.visible = False
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Bild_Postversand.visible = True
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Hinweis_Newslettersperren.Caption = "Adressen mit Newslettersperren werden nicht angezeigt!"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.Gruppieren_Bez.Caption = "Gleiche Adressen zusammenfassen"
       
       End Select




'Jetzt noch die Filterung einstellen
Call Newsletter_Gemeindemitarbeiter_Filter

    


On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeindemitarbeiter", "Newsletter_Gemeindemitarbeiter_Start", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Newsletter_Gemeindemitarbeiter_Filter
' Autor           : Stefan
' Datum           : 31.10.2020
' Letzte Änderung : 31.10.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Newsletter_Gemeindemitarbeiter_Filter()
On Error GoTo sprFehler



If Leer(Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.Filter) = True Then
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.Filter = "PGMA_Funktion>0"
   Else
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.Filter = Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.Filter
   End If

If Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.FilterOn = False Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.FilterOn = True


If Leer(Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.OrderBy) = True Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.OrderBy = "PGMA_Funktion"

If Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.OrderByOn = False Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Auswahl.Form.OrderByOn = True



If Leer(Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.Filter) = True Then
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.Filter = "PGMA_Funktion>0"
   Else
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.Filter = Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.Filter
   End If

If Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.FilterOn = False Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.FilterOn = True
 
 
If Leer(Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.OrderBy) = True Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.OrderBy = "PGMA_Funktion"

If Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.OrderByOn = False Then _
   Forms("Hauptmenü").Unterformular_Newsletter.Form.Unterformular_Suchkriterien.Form.OrderByOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeindemitarbeiter", "Newsletter_Gemeindemitarbeiter_Filter")

End Sub





'------------------------------------------------------------------------------------------
' Prozedur        : Newsletter_Suchabfrage_starten
' Autor           : Stefan
' Datum           : 15.06.2014
' Letzte Änderung : 02.11.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Newsletter_Gemeindemitarbeiter_Suche(intSuchformular_Art As Integer, bGruppieren As Boolean, _
                                                intNL_Konfession As Variant, intNL_Erwachsenenverband As Variant, _
                                                intMitarbeiterart As Variant, intNL_Tage_seit_Aktualisierung As Variant)


On Error GoTo sprFehler


Dim intAufrufart As Integer


'Vorbelegten E-Mailtext leeren
strEmailBodyText = ""


'Die Aufrufart für die SQL-Abfrage festlegen
Select Case intSuchformular_Art
       
       'Reguläre Mitarbeitersuche E-Mailversand
       Case Is = 1
            intNewsletterArt = 2
            
            If bGruppieren = False Then
               intAufrufart = 11
               Else
               intAufrufart = 12
               End If
       
       
       'Mitarbeitersuche E-Mailversand für Datenaktualisierung
       Case Is = 2
            intNewsletterArt = 5
            intAufrufart = 11
       
       
       'Mitarbeitersuche Postversand
       Case Is = 3
            intNewsletterArt = 7
       
            If bGruppieren = False Then
               intAufrufart = 13
               Else
               intAufrufart = 14
               End If
       
       End Select






'*** Jetzt die Datengrundlage für den Newsletterversand erzeugen
If SPRecordsource("Prod_Suche_Newsletter_Gmd_MA", vbNullString, intAufrufart, TempVars("Benutzer_ID").Value, CNull(intNL_Konfession), _
                  CNull(intNL_Erwachsenenverband), CNull(intNL_Tage_seit_Aktualisierung), CNull(intMitarbeiterart), Null, 0) = "" Then GoTo sprFehler



'Jetzt das Unterformular im Hauptmenü einstellen
Select Case intSuchformular_Art
       
       'Reguläre Mitarbeitersuche E-Mailversand // 'Mitarbeitersuche E-Mailversand für Datenaktualisierung
       Case Is = 1, 2
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suchtreffer"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.RecordSource = "ptProd_Suche_Newsletter_Gmd_MA"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.OrderBy = "Pers_Nachname, Pers_Vorname, Email_Adresse"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.OrderByOn = True

       
       'Mitarbeitersuche Postversand
       Case Is = 3
            Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suchtreffer Postversand"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.RecordSource = "ptProd_Suche_Newsletter_Gmd_MA"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.OrderBy = "Pers_Nachname, Pers_Vorname, Adr_Ort"
            Forms("Hauptmenü").Unterformular_Newsletter.Form.OrderByOn = True
       
       
       End Select




'Jetzt noch die Anzahl der Datensätze eintragen
Forms("Hauptmenü").Unterformular_Newsletter.Form.NL_Trefferanzahl.Value = _
                   DCount("Pers_ID", "ptProd_Suche_Newsletter_Gmd_MA")



On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeindemitarbeiter", "Newsletter_Gemeindemitarbeiter_Suche", 0, Err.Description)


End Sub