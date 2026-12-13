Option Compare Database
Option Explicit

'Emailvariablen
Public intSucheEmail_ID As Variant
Public strSucheEmail_Adresse As Variant
Public bSucheEmail_dienstlich As Variant
Public bSucheEmail_privat As Variant
Public bSucheEmail_aktuell As Variant




'------------------------------------------------------------------------------------------
' Prozedur        : Aufruf_Emailmenü
' Autor           : Stefan
' Datum           : 12.02.2015
' Letzte Änderung : 07.05.2020
' Beschreibung    : Ruft das E-Mail-Menü auf
'------------------------------------------------------------------------------------------
'
Sub Aufruf_Emailmenü(intEmail_ID As Long)


On Error GoTo sprFehler

'Erst die übergebene ID prüfen
If SPCount("Email_ID", "Emailadressen", "Email_ID=" & intEmail_ID) = 0 Then
   Call Erfolgsmeldung(2, "Die übergebene ID der E-Mailadresse ist nicht existent - ggf. wurde die E-Mailadresse zwischenzeitlich schon gelöscht?", 3, True, False, vbExclamation, "Fehlermeldung")
   GoTo sprAusstieg
   End If


'Falls das Emailmenü noch geöffnet war, jetzt schließen
If isloaded("Email Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Email Menü").Datenänderung.Value, 2, "Email Menü") = False Then GoTo sprAusstieg

   DoCmd.Close acForm, "Email Menü", acSaveYes
   End If



'Datenaufruf für die eingetragenen Newsletter-Abos
If SPRecordsource("Prod_Aufruf_EmailNL", "", intEmail_ID) = "" Then GoTo sprFehler

'Datenaufruf für die Nutzer der E-Mailadresse
If SPRecordsource("Prod_Aufruf_Email_Nutzer", "", intEmail_ID) = "" Then GoTo sprFehler

'Das E-Mailmenü versteckt öffnen
DoCmd.OpenForm "Email Menü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Email Menü"), "Prod_Aufruf_Emailadresse", intEmail_ID) = False Then Exit Sub

'Jetzt das Formular anzeigen
Forms("Email Menü").visible = True


sprAusstieg:


On Error GoTo 0
Exit Sub


sprFehler:

Call Fehler("Emailadressen_Modul", "Aufruf_Emailmenü", 0, Err.Description)

End Sub

'---------------------------------------------------------------------------------------------
' Prozedur       : Emailadresse_prüfen
' Autor          : Stefan
' Datum          : 10.05.2015
' Beschreibung   : Überprüft die E-Mailadresse auf fehlerhafte Zeichen und entfernt diese ggf.
'---------------------------------------------------------------------------------------------
'
Function Emailadresse_prüfen(strEmailadresse As String, bGruppenanmeldung As Boolean, intErfolgsmeldung As Integer) As String

On Error GoTo sprFehler

'Zuerst alle vorangestellten und nachgestellten Leerzeichen entfernen
strEmailadresse = Trim(strEmailadresse)

'Jetzt auf verbotene Zeichen prüfen
If InStr(1, strEmailadresse, " ") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, ",") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "ä", vbBinaryCompare) <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "ö", vbBinaryCompare) <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "ü", vbBinaryCompare) <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "ß", vbBinaryCompare) <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, ";") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "&") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "*") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "@@") <> 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, "@") = 0 Then GoTo sprFehler
If InStr(1, strEmailadresse, ".") = 0 Then GoTo sprFehler


'Jetzt die geprüfte Emailadresse übernehmen
Emailadresse_prüfen = strEmailadresse

Exit Function


sprFehler:
'Bewusst ohne Fehlermeldung: eigene Rückfrage zur Korrektur der Adresse

'Die Emailadresse muss bei Einzelanmeldungen per Hand geändert werden - bei Gruppenanmeldungen Hinweisfenster
If bGruppenanmeldung = False Then
   strEmailadresse = Eingabe("Fehler beim Überprüfen der Emailadresse!" & vbCrLf & vbCrLf & _
                              "ggf. enthält die Emailadresse ein verbotenes Zeichen (Leerzeichen, Komma etc.)" & vbCrLf & vbCrLf & _
                              "Bitte überprüfen Sie die Emailadresse selbst:", _
                              "Fehlerhafte Emailadresse!", strEmailadresse)
   Else
   Call Erfolgsmeldung(intErfolgsmeldung, "Es handelt sich um eine Gruppenanmeldung, bei welcher der Teilnehmer keine E-Mailadresse angegeben hat, " & _
                                          "oder diese verbotene Zeichen (Leerzeichen, Komma, etc.) enthält!", 3, True, False, vbExclamation, "Fehlerhafte oder fehlende E-Mailadresse")
   End If



'Jetzt die geprüfte Emailadresse übernehmen
Emailadresse_prüfen = strEmailadresse


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Emailadresse_suchen
' Autor           : Stefan
' Datum           : 11.02.2015
' Letzte Änderung : 30.01.2020
' Beschreibung    : Sucht eine E-Mailadresse anhand übergebener Parameter
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Emailadresse_suchen(strHauptformular As String, strUnterformular As String, strEinfachtreffer As String, strMehrfachtreffer As String, _
                                             intAufrufart As Integer, bEmailadresse_anlegen As Boolean, _
                                             intVerknüpfungsart As Integer, intErfolgsmeldung As Integer, _
                                             Optional intEmail_ID As Variant, Optional strEmail_Adresse As Variant, _
                                             Optional intSucheEmail_dienstlich As Variant, Optional intSucheEmail_privat As Variant, _
                                             Optional bSucheEmail_aktuell As Variant, Optional intID As Variant) As Integer



Dim rst As DAO.Recordset



On Error GoTo sprFehler


'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intEmail_ID) And IsNull(strEmail_Adresse) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein relevantes Suchkriterium (ID oder E-Mailadresse) ausgewählt sein!", 1, True, False)
   Exit Function
   End If




'Die Suchanfrage starten
If SPRecordsource("Prod_Suche_Email", vbNullString, intEmail_ID, strEmail_Adresse, _
                  intSucheEmail_dienstlich, intSucheEmail_privat, bSucheEmail_aktuell, TempVars("Benutzer_ID").Value, intID, _
                  intVerknüpfungsart, CInt(bEmailadresse_anlegen)) = "" Then GoTo sprFehler


'Jetzt den Recordset laden
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Email", dbOpenDynaset)




With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If .EOF Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
        GoTo sprEnde
        End If
     
     'Es wurden Treffer gefunden - auswerten
     .MoveLast
     .MoveFirst
     
     'Es wurden zu viele Suchtreffer gefunden
     If .RecordCount > 100 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
        GoTo sprEnde
        End If
     
     'Sonderbehandlung für Datenimport
     If strHauptformular = "Import Menü" Then
        If .RecordCount = 1 And .Fields("Email_ID_neu").Value > 0 Then
           Forms("Import Menü").Email_ID.Value = .Fields("Email_ID_neu").Value
           Forms("Import Menü").PersEmail_ID.Value = .Fields("PersEmail_ID_neu").Value
           Call Datenimport_Farbe_Emailadresse_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        If .RecordCount = 1 And .Fields("Alternativtreffer").Value = 0 Then
           Forms("Import Menü").Email_ID.Value = .Fields("Email_ID").Value
           Forms("Import Menü").PersEmail_ID.Value = .Fields("PersEmail_ID_neu").Value
           Call Datenimport_Farbe_Emailadresse_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        'Die Seite für die E-Mailadresse einblenden
        Call Datenimport_Importmenü_einstellen(True, True, False, False, False, True, False, False, False, False, True, True, True, False, True, False, False)
        Forms("Import Menü").Datenimport_Seite_Email.SetFocus
        
        End If
     
     
     'Es handelt sich um einen neu erstellten Datensatz - dann direkt aufrufen
     If .RecordCount = 1 And .Fields("Email_ID_neu").Value > 0 Then
        If UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular, strUnterformular, strEinfachtreffer, "Prod_Aufruf_Emailadresse", .Fields("Email_ID_neu").Value, intAufrufart) = False Then Exit Function
        Call Erfolgsmeldung(intErfolgsmeldung, "Eine neue E-Mailadresse wurde angelegt und die Person mit dieser verknüpft!", 1, True, False)
        GoTo sprEnde
        End If
     
     'Es wurden Treffer gefunden - Zielformular einstellen
     Forms(strHauptformular).Controls(strUnterformular).SourceObject = strMehrfachtreffer
     
     'Buttons ein- oder ausblenden
     If bEmailadresse_anlegen = False Then Forms(strHauptformular).Controls(strUnterformular).Form.Button_gehe_zu.SetFocus
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Neu.visible = bEmailadresse_anlegen
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.visible = bEmailadresse_anlegen
        
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere E-Mailadressen gefunden. Bitte wählen Sie die zutreffende E-Mailadresse mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                      
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde eine E-Mailadresse gefunden. Falls diese zutreffend ist, wählen Sie die E-Mailadresse mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine E-Mailadressen gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine E-Mailadressen gefunden - die alternative Suche ergab jedoch einen möglichen Treffer.", 0, True, False)
        End If
     
     
sprEnde:
     
     .Close
     End With
   
   
   
Set rst = Nothing
 

Funktion_Emailadresse_suchen = 2


Exit Function


sprEndeDatenimport:
     
rst.Close
Set rst = Nothing
 
Funktion_Emailadresse_suchen = 3


Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Emailadressen_Modul", "Funktion_Emailadresse_suchen")
   End If
Funktion_Emailadresse_suchen = 0


End Function