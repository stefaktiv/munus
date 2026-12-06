Option Compare Database
Option Explicit



Public intVERid As Integer
Public intVERAufrufart As Integer




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_VER_Menü
' Autor          : Stefan
' Datum          : 20.12.2014
' Beschreibung   : Ruft das Verbands-Menü anhand der Verbands-ID auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_VER_Menü(intVER_ID As Long, intAufrufart As Integer) As Boolean


On Error GoTo sprFehler

'Die Unterformulare lesen die Aufrufart beim Laden noch aus der globalen Variable,
'weil der Merker im Menü erst nach dem Öffnen gesetzt wird (siehe Aufrufart_Menü)
intVERAufrufart = intAufrufart

'Fehler abfangen
If intVER_ID = 0 Then GoTo sprFehler


'Die Datengrundlage für die Unterformulare laden
If SPRecordsource("Prod_Aufruf_PersAdr", "_VER", intVER_ID, , 3) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_VER", intVER_ID, , 3) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_VER", intVER_ID, , 3) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersKto", "_VER", intVER_ID, , 4) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_VER_Mitarbeiter", "_Vorstand", intVER_ID, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_VER_Mitarbeiter", "_Hauptamtliche", intVER_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_VER_Mitarbeiter", "_Ehrenamtliche", intVER_ID, 3) = "" Then GoTo sprFehler


'Das Verband Menü versteckt öffnen
DoCmd.OpenForm "Verband Menü", acNormal, , , acFormEdit, acHidden


'Die Aufrufart übergeben
Forms("Verband Menü").Aufrufart.Value = intAufrufart


'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Verband Menü"), "Prod_Aufruf_VER", intVER_ID) = False Then Exit Function
Forms("Verband Menü").Datenänderung.Value = False


'Die Beschriftung der Unterformulare anpassen
If UFO_nach_Aufrufart("Verband Menü", "VER_Unterformular_Adressen", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Verband Menü", "VER_Unterformular_Email", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Verband Menü", "VER_Unterformular_Konto", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Verband Menü", "VER_Unterformular_Telefon", intAufrufart) = False Then Exit Function


'Die Datengrundlage für die verknüpften Entitäten setzen
Forms("Verband Menü").VER_Unterformular_Adressen.Form.RecordSource = "ptProd_Aufruf_PersAdr_VER"
Forms("Verband Menü").VER_Unterformular_Email.Form.RecordSource = "ptProd_Aufruf_PersEmail_VER"
Forms("Verband Menü").VER_Unterformular_Konto.Form.RecordSource = "ptProd_Aufruf_PersKto_VER"
Forms("Verband Menü").VER_Unterformular_Telefon.Form.RecordSource = "ptProd_Aufruf_PersTel_VER"
Forms("Verband Menü").VER_Unterformular_Vorstand.Form.RecordSource = "ptProd_Aufruf_VER_Mitarbeiter_Vorstand"
Forms("Verband Menü").VER_Unterformular_Hauptamtliche.Form.RecordSource = "ptProd_Aufruf_VER_Mitarbeiter_Hauptamtliche"
Forms("Verband Menü").VER_Unterformular_Ehrenamtliche.Form.RecordSource = "ptProd_Aufruf_VER_Mitarbeiter_Ehrenamtliche"


'Im Lesemodus die Eingabefelder sperren, das Löschen nur im Änderungsmodus anbieten
Select Case intAufrufart
       Case Is = 0
            If Formular_Felder_sperren(Forms("Verband Menü")) = False Then GoTo sprFehler
            Forms("Verband Menü").PersVER_Funktion.enabled = True
            Forms("Verband Menü").PersVER_Funktion.Locked = False
            Forms("Verband Menü").Liste_Arbeitsbereich.enabled = True
            Forms("Verband Menü").Liste_Arbeitsbereich.Locked = False
            Forms("Verband Menü").Button_Verband_löschen.visible = False
            Forms("Verband Menü").Button_abbrechen.visible = False
       End Select

'Wie in den anderen Menüs: im Lesemodus nur "Schließen"
If intAufrufart = 0 Then
   Forms("Verband Menü").Button_übernehmen.Caption = "Schließen"
   Else
   Forms("Verband Menü").Button_übernehmen.Caption = "Übernehmen"
   End If


'Jetzt das Formular anzeigen
Forms("Verband Menü").visible = True



'Funktion erfolgreich durchlaufen
Aufruf_VER_Menü = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Aufruf_VER_Menü = False
      
Call Fehler("Verband_Modul", "Aufruf_VER_Menü", 0, Err.Description)



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Katalogwerte_PersVER_Einfachtreffer
' Autor          : Stefan
' Datum          : 02.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Katalogwerte_PersVER_Einfachtreffer(objForms As Variant, intVER As Long)

'Arbeitsbereiche und Funktionen sind für alle Verbände gleich (Katalogverwaltung, Kataloge 6 und 7)
objForms.PersVER_Arbeitsbereich.RowSource = "SELECT Kat_Klartext FROM ptProd_Aufruf_Katalogwerte_6 ORDER BY Kat_Klartext"
objForms.PersVER_Funktion.RowSource = "SELECT Kat_Klartext FROM ptProd_Aufruf_Katalogwerte_7 ORDER BY Kat_Klartext"

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Voreinstellungen_PersVER_Einfachtreffer
' Autor          : Stefan
' Datum          : 02.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Voreinstellungen_PersVER_Einfachtreffer(objForms As Variant, intButton As Integer)

'intButton: 0 = alle Voreinstellungen, 1 = Funktion, 2 = hauptamtlich, 3 = aktuell, 4 = inaktuell, 5 = gewählt

Dim strKürzel As String

On Error GoTo sprFehler


'Voreinstellungen anhand der Funktion - gesteuert über das Kürzel im Katalog "Verband Funktion"
'(Katalogverwaltung): V = gewähltes Vorstandsmitglied, H = hauptamtliches Vorstandsmitglied
If intButton = 0 Or intButton = 1 Then

   strKürzel = Nz(DLookup("Kat_Kürzel", "ptProd_Aufruf_Katalogwerte_7K", "Kat_Klartext='" & Replace(Nz(objForms.PersVER_Funktion.Value, ""), "'", "''") & "'"), "")

   Select Case UCase(strKürzel)

          Case Is = "V"
               objForms.PersVER_letzte_Wahl.enabled = True
               If objForms.PersVER_Vorstand.Value = False Then objForms.PersVER_Vorstand.Value = True
               If objForms.PersVER_gewählt.Value = False Then objForms.PersVER_gewählt.Value = True

          Case Is = "H"
               objForms.PersVER_Hauptamtlich_Stundenzahl.enabled = True
               objForms.PersVER_letzte_Wahl.enabled = False
               If objForms.PersVER_Vorstand.Value = False Then objForms.PersVER_Vorstand.Value = True
               If objForms.PersVER_gewählt.Value = True Then objForms.PersVER_gewählt.Value = False
               If objForms.PersVER_Hauptamtlich.Value = False Then objForms.PersVER_Hauptamtlich.Value = True

          End Select

   End If


'Voreinstellungen für Hauptamtliche
If intButton = 0 Or intButton = 2 Then
   If objForms.PersVER_Hauptamtlich.Value = True Then
      objForms.PersVER_Hauptamtlich_Stundenzahl.enabled = True
      Else
      If IsNull(objForms.PersVER_Hauptamtlich_Stundenzahl.Value) = False Then objForms.PersVER_Hauptamtlich_Stundenzahl.Value = Null
      objForms.PersVER_Hauptamtlich_Stundenzahl.enabled = False
      End If
   End If


'Voreinstellungen bei Änderungen am Feld "aktuell"
If intButton = 0 Or intButton = 3 Then
   If objForms.PersVER_aktuell.Value = True Then
      If objForms.PersVER_inaktuell.Value = True Then objForms.PersVER_inaktuell.Value = False
      objForms.PersVER_aktuell_seit.enabled = True
      objForms.PersVER_inaktuell_seit.enabled = False
      Else
      If objForms.PersVER_inaktuell.Value = False Then objForms.PersVER_inaktuell.Value = True
      objForms.PersVER_aktuell_seit.enabled = False
      objForms.PersVER_inaktuell_seit.enabled = True
      End If
   End If


'Voreinstellungen bei Änderungen am Feld "inaktuell"
If intButton = 4 Then
   If objForms.PersVER_inaktuell.Value = True Then
      If objForms.PersVER_aktuell.Value = True Then objForms.PersVER_aktuell.Value = False
      objForms.PersVER_inaktuell_seit.enabled = True
      objForms.PersVER_aktuell_seit.enabled = False
      Else
      If objForms.PersVER_aktuell.Value = False Then objForms.PersVER_aktuell.Value = True
      objForms.PersVER_inaktuell_seit.enabled = False
      objForms.PersVER_aktuell_seit.enabled = True
      End If
   End If


'Voreinstellungen bei Änderungen am Feld "gewählt"
If intButton = 0 Or intButton = 5 Then
   If objForms.PersVER_gewählt.Value = True Then
      objForms.PersVER_letzte_Wahl.enabled = True
      Else
      objForms.PersVER_letzte_Wahl.enabled = False
      If IsDate(objForms.PersVER_letzte_Wahl.Value) = True Then objForms.PersVER_letzte_Wahl.Value = Null
      End If
   End If



On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Verband_Modul", "Voreinstellungen_PersVER_Einfachtreffer", 0, Err.Description)

End Sub










'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_VER_Email_senden
' Autor          : Stefan
' Datum          : 15.04.2015
' Beschreibung   : Erstellt eine E-Mail mit den E-Mailadressen der Mitarbeiter eines Verbands
'---------------------------------------------------------------------------------------
'
Public Function Funktion_VER_Email_senden(intErfolgsmeldung As Integer, bBCC As Boolean) As Boolean

Dim strEmailadressenTemp As String
Dim strEmailVER As String

Dim rst As DAO.Recordset

Dim oApp As Object
Dim oMail As Object
Dim oAccount As Object

Const olMailItem As Long = 0


On Error GoTo sprFehler


'Emailadresse holen
strEmailVER = TempVars("DE_VER_Email").Value


'Die Abfrage mit den Daten öffnen
Select Case intErfolgsmeldung

       
       
       Case Is = 9, 10
            Set rst = CurrentDb().OpenRecordset("SELECT Email_Adresse FROM [ptProd_Suche_VER_Mitarbeiter_Mail] WHERE Email_Adresse IS NOT NULL GROUP BY Email_Adresse")
       
       End Select


'Leere Recordsets abfangen
If rst.EOF Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Keine Treffer vorhanden!", 1, True, False, vbInformation, "Kein Treffer vorhanden")
   Funktion_VER_Email_senden = True
   Exit Function
   End If
   



Do Until rst.EOF
   
   strEmailadressenTemp = strEmailadressenTemp & rst.Fields("Email_Adresse").Value & "; "
   rst.MoveNext
   
   Loop


'Jetzt wieder schließen
rst.Close


Set rst = Nothing


'Prüfen, ob Outlook installiert ist
If DLookup("Office_Outlook", "Officeversionen", "Office_ID=1") = 1 Then

   'Prüfen, ob Outlook schon offen ist, ansonsten öffnen
   Set oApp = Outlook_öffnen

   'Jetzt ein neues Email erstellen
   Set oMail = oApp.CreateItem(olMailItem)


   'Jetzt das richtige Konto zum Emailversand einstellen
   If IsNull(TempVars("Benutzer_Emailadresse").Value) = False And Len(TempVars("Benutzer_Emailadresse").Value) > 15 Then
      
      On Error Resume Next   'Mailkonto: je nach Outlook-Version nicht abfragbar
      For Each oAccount In oApp.Session.Accounts
    
          'Code zuletzt geändert am: 18.04.2020
          If oAccount.DisplayName = TempVars("Benutzer_Emailadresse").Value Then
             Set oMail.SendUsingAccount = oAccount
             GoTo sprAccountBestimmt
             End If
       
          Next oAccount
      End If
    
    
   'Das Hauptpostfach einrichten, wenn kein anderes Verbands-Postfach gefunden wurde
   On Error Resume Next   'Mailkonto: je nach Outlook-Version nicht abfragbar
   For Each oAccount In oApp.Session.Accounts
    
       'Code zuletzt geändert am: 18.04.2020
       If oAccount.DisplayName = strEmailVER Then
          Set oMail.SendUsingAccount = oAccount
          GoTo sprAccountBestimmt
          End If
       
       Next oAccount
    
    
    
   'Das Verbands-Emailaccount ist nicht eingerichtet - Fehlermeldung ausgeben
   Call Erfolgsmeldung(intErfolgsmeldung, "Emailaccount " & strEmailVER & " offensichtlich nicht eingerichtet!", 1, True, False, vbExclamation, "Kein E-Mailaccount eingerichtet")
    
    
   'Sprungmarke, falls das Konto bestimmt wurde
sprAccountBestimmt:
On Error GoTo sprFehler


   'Mail zusammenstellen und verschicken
   With oMail
        '.Subject = strEmailBetreffTemp
        '.htmlBody = strMailinhalt     'Text einfügen
     
        If bBCC = False Then
           .To = strEmailadressenTemp    'Empfänger einfügen
           Else
           .BCC = strEmailadressenTemp    'Empfänger BCC einfügen
           End If
     
        Call Mail_anzeigen(oMail)        'Nachricht anzeigen
        End With
     

   'Objekte zurücksetzen
   Set oAccount = Nothing
   Set oApp = Nothing
   Set oMail = Nothing


   'Outlook ist offensichtlich nicht vorhanden - E-Mailadressen in die Zwischenablage kopieren
   Else
   
   'Jetzt den Text in die Zwischenablage kopieren
   Call Zwischenablage_setzen(strEmailadressenTemp)

   
   Call Erfolgsmeldung(1, "Offensichtlich ist Outlook auf dem Rechner nicht installiert. Die E-Mailadressen wurden daher in die Zwischenablage kopiert. " & _
                       "Sie können einfach im eigenen E-Mailprogramm in eine neue E-Mail eingefügt werden." & vbCrLf & vbCrLf & _
                       "Bitte unbedingt das BCC-Feld verwenden, damit die Empfänger die E-Mailadressen der anderen Empfänger nicht sehen können!", _
                       1, True, False, vbExclamation, "Outlook nicht installiert")

   End If


'Emailversand geglückt
Funktion_VER_Email_senden = True


Exit Function


sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Verband_Modul", "Funktion_VER_Email_senden")
Funktion_VER_Email_senden = False


End Function






'---------------------------------------------------------------------------------------
' Prozedur        : Newsletter_VER_Hauptmenü_einstellen
' Autor           : Stefan
' Datum           : 10.03.2021
' Letzte Änderung : 10.03.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Sub Newsletter_VER_Hauptmenü_einstellen(intAufrufart As Integer)
On Error GoTo sprFehler



intNewsletterArt = intAufrufart


'Das Unterformular auf eine Suche nach Mitarbeitern eines Verbands einstellen
Forms("Hauptmenü").Unterformular_Newsletter.SourceObject = "Newsletter Suche Verband MA"


'Die Datengrundlage für die einzelnen Dropdown-Felder eintragen
Forms("Hauptmenü").Unterformular_Newsletter.Form.VER_Name.RowSource = "SELECT VER_ID, VER_Name, VER_Art_Klartext FROM [ptProd_Aufruf_VER_Liste] ORDER BY VER_Art, VER_Name"
Forms("Hauptmenü").Unterformular_Newsletter.Form.PersVER_Arbeitsbereich.RowSource = "SELECT Kat_Klartext FROM ptProd_Aufruf_Katalogwerte_6 ORDER BY Kat_Klartext"
Forms("Hauptmenü").Unterformular_Newsletter.Form.PersVER_Funktion.RowSource = "SELECT Kat_Klartext FROM ptProd_Aufruf_Katalogwerte_7 ORDER BY Kat_Klartext"
Forms("Hauptmenü").Unterformular_Newsletter.Form.VER_Name_Bez.Caption = "Verband"
Forms("Hauptmenü").Unterformular_Newsletter.Form.PersVER_Arbeitsbereich_Bez.Caption = "Arbeitsbereich"
Forms("Hauptmenü").Unterformular_Newsletter.Form.PersVER_Funktion_Bez.Caption = "Funktion"
Forms("Hauptmenü").Unterformular_Newsletter.Form.VER_Name.Value = TempVars("VER_ID").Value

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Verband_Modul", "Newsletter_VER_Hauptmenü_einstellen")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Verband_erstellen
' Beschreibung   : Legt einen neuen Verband an und öffnet ihn im Verband Menü zum Bearbeiten
'---------------------------------------------------------------------------------------
'
Public Function Verband_erstellen() As Boolean

Dim strName As String
Dim intVER_ID As Long

On Error GoTo sprFehler


strName = Trim(Eingabe("Bezeichnung des neuen Verbands:", "Verband erstellen"))
If strName = vbNullString Then Exit Function

If SPCount("VER_ID", "Verbände", "VER_Name='" & Replace(strName, "'", "''") & "'") > 0 Then
   Call Erfolgsmeldung(2, "Ein Verband mit der Bezeichnung '" & strName & "' ist bereits vorhanden!", 2, True, False)
   Exit Function
   End If

intVER_ID = SPAktionsabfrage("Prod_Insert_VER", 1, strName, Null, TempVars("Benutzer_ID").Value)
If intVER_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Anlegen des Verbands! " & strRückmeldungSQLServer, 3, True, False)
   Exit Function
   End If


'Die Liste der Verbände neu laden und den neuen Verband im Änderungsmodus öffnen
If SPRecordsource("Prod_Aufruf_VER", "_Liste", 99, 2) = "" Then GoTo sprFehler
If isloaded("Hauptmenü") = True Then Forms("Hauptmenü").Unterformular_VER.Form.VER_Name.Requery
intVERAufrufart = 1
If Aufruf_VER_Menü(intVER_ID, 1) = False Then Exit Function

Verband_erstellen = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume



Verband_erstellen = False

Call Fehler("Verband_Modul", "Verband_erstellen", 0, Err.Description)

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Verband_löschen
' Beschreibung   : Löscht einen Verband, wenn er nirgends mehr verwendet wird
'---------------------------------------------------------------------------------------
'
Public Function Verband_löschen(intVER_ID As Long, strVER_Name As String, _
                                Optional strVER_Kürzel As String = "", Optional strVER_Art As String = "") As Boolean

On Error GoTo sprFehler


'Der Verband, für den diese Datenbank eingerichtet ist, kann nicht gelöscht werden
If intVER_ID = Nz(TempVars("VER_ID").Value, 0) Then
   Call Erfolgsmeldung(2, "Der Verband '" & strVER_Name & "' ist der Verband dieser Datenbank und kann nicht gelöscht werden!", _
                       2, True, False, vbExclamation, "Verband nicht gelöscht")
   Exit Function
   End If


'Vor dem Löschvorgang noch einmal warnen und nachfragen, ob wirklich gelöscht werden soll
Select Case Meldung("ACHTUNG!" & vbCrLf & vbCrLf & _
                   "Ein Verband sollte niemals leichtfertig gelöscht werden!" & vbCrLf & vbCrLf & vbCrLf & _
                   "Wollen Sie den Verband" & vbCrLf & vbCrLf & _
                   "Bezeichnung:" & vbTab & strVER_Name & vbCrLf & _
                   "Kürzel:" & vbTab & vbTab & strVER_Kürzel & vbCrLf & _
                   "Art:" & vbTab & vbTab & strVER_Art & vbCrLf & vbCrLf & _
                   "trotzdem löschen?" & vbCrLf & vbCrLf & _
                   "Das Löschen ist nur möglich, wenn dem Verband keine Personen, Freizeiten, Buchungen, " & _
                   "Benutzer oder sonstigen Daten mehr zugeordnet sind.", _
                   vbYesNo + vbExclamation + vbDefaultButton2, "Sicherheitsabfrage - Verband löschen")
       Case vbNo
            Exit Function
       End Select


If SPAktionsabfrage("Prod_Delete_VER", 1, intVER_ID) = 0 Then
   Call Erfolgsmeldung(2, "Der Verband wurde nicht gelöscht. " & strRückmeldungSQLServer, 2, True, False, vbExclamation, "Verband nicht gelöscht")
   Exit Function
   End If


'Die Liste der Verbände neu laden
If SPRecordsource("Prod_Aufruf_VER", "_Liste", 99, 2) = "" Then GoTo sprFehler
If isloaded("Hauptmenü") = True Then Forms("Hauptmenü").Unterformular_VER.Form.VER_Name.Requery

Call Erfolgsmeldung(2, "Der Verband '" & strVER_Name & "' wurde erfolgreich gelöscht!", 1, True, False, vbInformation, "Verband gelöscht")

Verband_löschen = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume



Verband_löschen = False

Call Fehler("Verband_Modul", "Verband_löschen", 0, Err.Description)

End Function
