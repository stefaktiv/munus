Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Anmeldemenü
' Autor          : Stefan
' Datum          : 12.04.2018
' Beschreibung   : Ruft das Anmeldemenü anhand der Anmelde-ID auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Anmeldemenü(intPersFZ_ID As Long, intAufrufart As Integer, Optional bAnmeldemenü_anzeigen As Boolean = True) As Boolean


On Error GoTo sprFehler


'Erst Fehler abfangen
If SPCount("PersFZ_ID", "PersFZ", "PersFZ_ID=" & intPersFZ_ID) = 0 Or intPersFZ_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler! es wurde keine gültige ID der Anmeldung übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
   GoTo sprAusstieg
   End If


'Falls das Anmeldemenü noch geöffnet ist, dann jetzt schließen
If isloaded("Anmeldung Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Anmeldung Menü").Datenänderung.Value, 2, "Anmeldung Menü") = False Then GoTo sprAusstieg
      
   DoCmd.Close acForm, "Anmeldung Menü", acSaveNo
   End If



'Die Datenquelle für die Unterformulare erstellen
If SPRecordsource("Prod_Aufruf_Anmeldung_Buchungen", "", intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Anmeldung_Buchungen_Summe", "", intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Anmeldung_Gruppe", "", intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Anmeldung_Gruppen", "", intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Freizeitoptionen", "_AMM", 2, intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Ressourcen", "_PFZO", 0, 4, , , intPersFZ_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Anmeldung_FZ", "_AMM", intPersFZ_ID) = vbNullString Then GoTo sprFehler
'If SPRecordsource("Prod_Aufruf_Anmeldung_Zusatzdaten", "_AMM", intPersFZ_ID) = vbNullString Then GoTo sprFehler


'Das Anmeldemenü versteckt öffnen
DoCmd.OpenForm "Anmeldung Menü", acNormal, , , acFormEdit, acHidden


'Die Recordsets der Unterformulare laden
Set Forms("Anmeldung Menü").Unterformular_Freizeit.Form.Recordset = SPRecordset("Prod_Aufruf_Anmeldung_FZ", 1, intPersFZ_ID)
Set Forms("Anmeldung Menü").Unterformular_Person.Form.Recordset = SPRecordset("Prod_Aufruf_Anmeldung_Zusatzdaten", 1, intPersFZ_ID)


'Jetzt die Aufrufart übergeben
Forms("Anmeldung Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Anmeldung Menü"), "Prod_Aufruf_Anmeldung", intPersFZ_ID) = False Then GoTo sprFehler


'Im Lesemodus die Eingabefelder sperren
Select Case intAufrufart

       Case Is = 0
            If Formular_Felder_sperren(Forms("Anmeldung Menü")) = False Then GoTo sprFehler
       
       End Select


'Jetzt die Voreinstellungen des Formulars anwenden
Call Anmeldungmenü_Voreinstellungen(intAufrufart, intPersFZ_ID)
     


'Jetzt das Formular anzeigen
Forms("Anmeldung Menü").visible = bAnmeldemenü_anzeigen



sprAusstieg:

Aufruf_Anmeldemenü = True



Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Anmeldungen_Modul", "Aufruf_Anmeldemenü")
   End If
Aufruf_Anmeldemenü = False

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Anmeldungmenü_Voreinstellungen
' Autor          : Stefan
' Datum          : 17.09.2016
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Anmeldungmenü_Voreinstellungen(intAufrufart As Integer, intPersFZ_ID As Long)

On Error GoTo sprFehler


Dim rst As DAO.Recordset



'Zur Sicherheit noch einmal den Ladezustand prüfen
If isloaded("Anmeldung Menü") = False Then Exit Sub


'Die Dropdownwerte setzen
Forms("Anmeldung Menü").PersFZ_Status_Person_Klartext.Value = Forms("Anmeldung Menü").PersFZ_Status_Person.Value



'Jetzt die Menüeinstellungen laden
Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Menü", 1, intPersFZ_ID, TempVars("Benutzer_ID").Value, intAufrufart)


With rst
     
     If .EOF Then
        Call Erfolgsmeldung(2, "Fehler beim Aufruf der Menüeinstellungen für das Anmeldung Menü", 2, True, False)
        Exit Sub
        End If
     
     
     Select Case .Fields("Aufrufart").Value
              
            Case Is = 0
                 Forms("Anmeldung Menü").Button_Abbrechen.SetFocus
                 Forms("Anmeldung Menü").Button_Abbrechen.Caption = "Zurück"
       
            Case Is = 1
                 Forms("Anmeldung Menü").Button_Übernehmen.SetFocus
                 Forms("Anmeldung Menü").Button_Abbrechen.Caption = "Abbrechen"
       
            End Select
     
     
     
     'Button löschen ein- oder ausblenden
     Forms("Anmeldung Menü").Button_Löschen.visible = CBool(.Fields("Button_löschen").Value)
     Forms("Anmeldung Menü").Button_Übernehmen.visible = CBool(.Fields("Button_Übernehmen").Value)
     
     
     'Das Unterformular für Gruppe einstellen
     If .Fields("Reiter_Gruppe").Value = 1 Then
        Forms("Anmeldung Menü").Reiter_Gruppe.visible = True
        Forms("Anmeldung Menü").Unterformular_ausgewählte_Gruppe.Form.Button_zum_GL_machen.visible = CBool(.Fields("Button_zum_GL_machen").Value)
        Forms("Anmeldung Menü").Unterformular_ausgewählte_Gruppe.Form.Button_Mail_an_GL.visible = CBool(.Fields("Button_Mail_an_GL").Value)
        Else
        Forms("Anmeldung Menü").Reiter_Gruppe.visible = False
        End If

     'Wenn die Freizeit Optionen hat, dann die kleinste aktiv schalten - sonst Reiter ausblenden
     If .Fields("Reiter_Optionen").Value = 1 Then
        Forms("Anmeldung Menü").Reiter_Optionen.visible = True
        Forms("Anmeldung Menü").Unterformular_Optionen.Form.FZO_aktiv.Value = .Fields("FZO_aktiv").Value
        Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.OrderBy = "Res_Sortierung"
        Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.OrderByOn = True
        Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
        Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True
        Else
        Forms("Anmeldung Menü").Reiter_Optionen.visible = False
        End If

     
     'Felder für minderjährige Teilnehmer ein- oder ausblenden
     Forms("Anmeldung Menü").PersFZ_Elternbestätigung.visible = CBool(.Fields("PersFZ_Elternbestätigung").Value)
     Forms("Anmeldung Menü").PersFZ_Elternbestätigung_angefordert_am.visible = CBool(.Fields("PersFZ_Elternbestätigung").Value)
     Forms("Anmeldung Menü").PersFZ_Elternbestätigung_angefordert_am.enabled = CBool(.Fields("PersFZ_Elternbestätigung_angefordert_am").Value)

     'Mitarbeiterfelder ein- oder ausblenden
     Forms("Anmeldung Menü").Reiter_MA_Bestätigungen.visible = CBool(.Fields("Reiter_MA_Bestätigungen").Value)
     Forms("Anmeldung Menü").PersFZ_Freizeitleiter.visible = CBool(.Fields("PersFZ_Freizeitleiter").Value)
     Forms("Anmeldung Menü").PersFZ_Kassierer.visible = CBool(.Fields("PersFZ_Kassierer").Value)
     Forms("Anmeldung Menü").PersFZ_Materialwart.visible = CBool(.Fields("PersFZ_Materialwart").Value)
     Forms("Anmeldung Menü").PersFZ_Küche.visible = CBool(.Fields("PersFZ_Küche").Value)
     
     'Die Mitarbeiterbestätigungen nur dann prüfen, wenn der Reiter überhaupt sichtbar ist
     If CBool(.Fields("Reiter_MA_Bestätigungen").Value) = True Then
        
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_Vorschau.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_Drucken.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_PDF.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_RTF.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_Mail_PDF_oV.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").MA_Elternbestätigung_A_Mail_PDF.visible = CBool(.Fields("MA_Elternbestätigung_A").Value)
        
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_Vorschau.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_Drucken.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_PDF.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_RTF.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_Mail_PDF_oV.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_Mail_PDF.visible = CBool(.Fields("MA_Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").MA_Anmeldebestätigung_S_Mail_BM_PDF.visible = CBool(.Fields("MA_Anmeldebestätigung_S_Mail_BM_PDF").Value)
        
        Forms("Anmeldung Menü").MA_Anmeldung_Vorschau.visible = CBool(.Fields("MA_Anmeldung").Value)
        Forms("Anmeldung Menü").MA_Anmeldung_Drucken.visible = CBool(.Fields("MA_Anmeldung").Value)
        Forms("Anmeldung Menü").MA_Anmeldung_PDF.visible = CBool(.Fields("MA_Anmeldung").Value)
        Forms("Anmeldung Menü").MA_Anmeldung_Mail_PDF_oV.visible = CBool(.Fields("MA_Anmeldung").Value)
        Forms("Anmeldung Menü").MA_Anmeldung_Mail_PDF.visible = CBool(.Fields("MA_Anmeldung").Value)
        
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_Vorschau.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_Drucken.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_PDF.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_RTF.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_Mail_PDF_oV.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").MA_Zahlungserinnerung_Mail_PDF.visible = CBool(.Fields("MA_Zahlungserinnerung").Value)
        
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_Vorschau.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_Drucken.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_PDF.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_RTF.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_Mail_PDF_oV.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").MA_Zahlungsaufforderung_Mail_PDF.visible = CBool(.Fields("MA_Zahlungsaufforderung").Value)
        
        Forms("Anmeldung Menü").MA_Zahlungseingang_Vorschau.visible = CBool(.Fields("MA_Zahlungseingang").Value)
        Forms("Anmeldung Menü").MA_Zahlungseingang_Drucken.visible = CBool(.Fields("MA_Zahlungseingang").Value)
        Forms("Anmeldung Menü").MA_Zahlungseingang_PDF.visible = CBool(.Fields("MA_Zahlungseingang").Value)
        Forms("Anmeldung Menü").MA_Zahlungseingang_Mail_PDF_oV.visible = CBool(.Fields("MA_Zahlungseingang").Value)
        Forms("Anmeldung Menü").MA_Zahlungseingang_Mail_PDF.visible = CBool(.Fields("MA_Zahlungseingang").Value)

        End If
     
     
     
     'Teilnehmerfelder ein- oder ausblenden
     Forms("Anmeldung Menü").Reiter_Bestätigungen.visible = CBool(.Fields("Reiter_Bestätigungen").Value)
     Forms("Anmeldung Menü").Reiter_Finanzbestätigungen.visible = CBool(.Fields("Reiter_Finanzbestätigungen").Value)
     Forms("Anmeldung Menü").PersFZ_Absage.visible = CBool(.Fields("PersFZ_Absage").Value)
     Forms("Anmeldung Menü").PersFZ_Absage_Bez.visible = CBool(.Fields("PersFZ_Absage").Value)
     Forms("Anmeldung Menü").PersFZ_Absage_Datum.visible = CBool(.Fields("PersFZ_Absage_Datum").Value)
     Forms("Anmeldung Menü").PersFZ_Absage_Datum_Bez.visible = CBool(.Fields("PersFZ_Absage_Datum").Value)
     Forms("Anmeldung Menü").PersFZ_Absage_Grund.visible = CBool(.Fields("PersFZ_Absage_Grund").Value)
     Forms("Anmeldung Menü").PersFZ_Absage_Grund_Bez.visible = CBool(.Fields("PersFZ_Absage_Grund").Value)
     Forms("Anmeldung Menü").PersFZ_Stornierung_am.visible = CBool(.Fields("PersFZ_Stornierung_am").Value)
     Forms("Anmeldung Menü").PersFZ_Stornierung_bestätigt_am.visible = CBool(.Fields("PersFZ_Stornierung_bestätigt_am").Value)
     Forms("Anmeldung Menü").PersFZ_Warteliste.visible = CBool(.Fields("PersFZ_Warteliste").Value)
     Forms("Anmeldung Menü").PersFZ_Warteliste_Bez.visible = CBool(.Fields("PersFZ_Warteliste").Value)
     Forms("Anmeldung Menü").PersFZ_Freizeitbrief_verschickt.visible = CBool(.Fields("PersFZ_Freizeitbrief_verschickt").Value)
     Forms("Anmeldung Menü").PersFZ_Freizeitbrief_verschickt_am.visible = CBool(.Fields("PersFZ_Freizeitbrief_verschickt_am").Value)
     Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_PDF_WH.visible = CBool(.Fields("Anmeldebestätigung_S_Mail_PDF_WH").Value)
     Forms("Anmeldung Menü").PersFZ_Freizeitbrief_verschickt.visible = CBool(.Fields("PersFZ_Freizeitbrief_verschickt").Value)
     Forms("Anmeldung Menü").PersFZ_Freizeitbrief_verschickt_am.visible = CBool(.Fields("PersFZ_Freizeitbrief_verschickt_am").Value)

     'Die Buchhaltung ein- oder ausblenden
     Forms("Anmeldung Menü").Reiter_Buchhaltung.visible = CBool(.Fields("Reiter_Buchhaltung").Value)

     'Button zur Anzeige des Logs ein- bzw. ausblenden
     Forms("Anmeldung Menü").Button_Log_Anzeigen.visible = CBool(.Fields("Button_Log_Anzeigen").Value)
     Forms("Anmeldung Menü").Button_Log_Eintragen.visible = CBool(.Fields("Button_Log_Eintragen").Value)
     
     'Button für das Führungszeugnis ein- bzw. ausblenden
     Forms("Anmeldung Menü").Führungszeugnis_Bezeichnungsfeld.visible = CBool(.Fields("Person_Führungszeugnis").Value)
     Forms("Anmeldung Menü").Person_Führungszeugnis_Vorschau.visible = CBool(.Fields("Person_Führungszeugnis").Value)
     Forms("Anmeldung Menü").Person_Führungszeugnis_Drucken.visible = CBool(.Fields("Person_Führungszeugnis").Value)
     Forms("Anmeldung Menü").Person_Führungszeugnis_PDF.visible = CBool(.Fields("Person_Führungszeugnis").Value)
     Forms("Anmeldung Menü").Person_Führungszeugnis_Mail_PDF.visible = CBool(.Fields("Person_Führungszeugnis_Mail_PDF").Value)
     Forms("Anmeldung Menü").Person_Führungszeugnis_manuell_ausloggen.visible = CBool(.Fields("Person_Führungszeugnis_manuell_ausloggen").Value)
     
     If CBool(.Fields("Person_Führungszeugnis").Value) = True Then
        If CBool(.Fields("Führungszeugnis_Popup").Value) = True Then
           Call Erfolgsmeldung(2, "Für diese Maßnahme ist ein Führungszeugnis erforderlich, für den Mitarbeiter liegt aber noch keines vor!", 1, True, False)
           Else
           Call Erfolgsmeldung(2, "Der Mitarbeiter muss noch ein aktuelles Führungszeugnis vorlegen, wurde aber schon angeschrieben.", 1, True, False)
           End If
        End If
     
     
     'Prüfen, ob die Anmeldebestätigung schon per Post verschickt wurde
     If Forms("Anmeldung Menü").PersFZ_Teilnahmebestätigung_per_Post.Value = True Then
        Forms("Anmeldung Menü").PersFZ_Teilnahmebestätigung_Emailrückmeldung.enabled = False
        Else
        Forms("Anmeldung Menü").PersFZ_Teilnahmebestätigung_Emailrückmeldung.enabled = True
        End If
     
     'Infobutton anzeigen, falls Email mit Teilnehmerbestätigung bereits bestätigt
     Forms("Anmeldung Menü").Button_Email_bestätigt.visible = CIntNull(Forms("Anmeldung Menü").PersFZ_Teilnahmebestätigung_Emailrückmeldung.Value)
     
     'Prüfen, ob es sich um eine Stornierung handelt - falls ja, Bezeichnung rot markieren
     Call Feldfarbe_bestimmen(Forms("Anmeldung Menü").PersFZ_Stornierung.Value, Forms("Anmeldung Menü").PersFZ_Stornierung_Bez)
          
     'Prüfen, ob es sich um eine Absage handelt - falls ja, Bezeichnung rot markieren
     Call Feldfarbe_bestimmen(Forms("Anmeldung Menü").PersFZ_Absage.Value, Forms("Anmeldung Menü").PersFZ_Absage_Bez)
          
     'Prüfen, ob es sich um eine Person auf der Warteliste handelt - falls ja, Bezeichnung rot markieren
     Call Feldfarbe_bestimmen(Forms("Anmeldung Menü").PersFZ_Warteliste.Value, Forms("Anmeldung Menü").PersFZ_Warteliste_Bez)
               
     'Die Teilnehmerbestätigungen nur dann prüfen, wenn der Reiter überhaupt sichtbar ist
     If Forms("Anmeldung Menü").Reiter_Bestätigungen.visible = True Then
     
        Forms("Anmeldung Menü").Elternbestätigung_A_Vorschau.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_Drucken.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_PDF.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_RTF.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_Mail_PDF.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_Mail_PDF_oV.visible = CBool(.Fields("Elternbestätigung_A").Value)
        Forms("Anmeldung Menü").Elternbestätigung_A_Mail_GL_PDF.visible = CBool(.Fields("Elternbestätigung_A_Mail_GL_PDF").Value)
        
        Forms("Anmeldung Menü").Elternbestätigung_M_Vorschau.visible = CBool(.Fields("Elternbestätigung_M").Value)
        Forms("Anmeldung Menü").Elternbestätigung_M_Drucken.visible = CBool(.Fields("Elternbestätigung_M").Value)
        Forms("Anmeldung Menü").Elternbestätigung_M_PDF.visible = CBool(.Fields("Elternbestätigung_M").Value)
        Forms("Anmeldung Menü").Elternbestätigung_M_RTF.visible = CBool(.Fields("Elternbestätigung_M").Value)
        Forms("Anmeldung Menü").Elternbestätigung_M_Mail_PDF_oV.visible = CBool(.Fields("Elternbestätigung_M").Value)
        Forms("Anmeldung Menü").Elternbestätigung_M_Mail_PDF.visible = CBool(.Fields("Elternbestätigung_M").Value)
     
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Drucken.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_PDF.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_RTF.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_oV.visible = CBool(.Fields("Anmeldebestätigung_S").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_PDF_WH.visible = CBool(.Fields("Anmeldebestätigung_S_Mail_BM_PDF").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_BM_PDF.visible = CBool(.Fields("Anmeldebestätigung_S_Mail_BM_PDF").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_S_Mail_GL_PDF.visible = CBool(.Fields("Anmeldebestätigung_S_Mail_GL_PDF").Value)
             
        Forms("Anmeldung Menü").Anmeldebestätigung_W_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_W_Drucken.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_W_PDF.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_W_RTF.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_W_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_W_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_W").Value)
         
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_Drucken.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_PDF.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_RTF.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_EE").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EE_Mail_GL_PDF.visible = CBool(.Fields("Anmeldebestätigung_EE_Mail_GL_PDF").Value)
        
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_Drucken.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_PDF.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_RTF.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EB_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_EB").Value)
        
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_Drucken.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_PDF.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_RTF.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EÜ_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_EÜ").Value)
     
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_Drucken.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_PDF.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_RTF.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜ_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_EEÜ").Value)
     
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_Vorschau.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_Drucken.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_PDF.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_RTF.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_Mail_PDF.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
        Forms("Anmeldung Menü").Anmeldebestätigung_EEÜGL_Mail_PDF_oV.visible = CBool(.Fields("Anmeldebestätigung_EEÜGL").Value)
     
        Forms("Anmeldung Menü").Freizeitticket_Vorschau.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Drucken.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_PDF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_RTF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Mail_PDF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Mail_PDF_oV.visible = CBool(.Fields("Freizeitticket").Value)
     
        Forms("Anmeldung Menü").Freizeitticket_Word_PDF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Word_RTF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Word_Mail_PDF.visible = CBool(.Fields("Freizeitticket").Value)
        Forms("Anmeldung Menü").Freizeitticket_Word_Mail_PDF_oV.visible = CBool(.Fields("Freizeitticket").Value)
     
        Forms("Anmeldung Menü").Anmeldung_Vorschau.visible = CBool(.Fields("Anmeldung").Value)
        Forms("Anmeldung Menü").Anmeldung_Drucken.visible = CBool(.Fields("Anmeldung").Value)
        Forms("Anmeldung Menü").Anmeldung_PDF.visible = CBool(.Fields("Anmeldung").Value)
        Forms("Anmeldung Menü").Anmeldung_Mail_PDF.visible = CBool(.Fields("Anmeldung").Value)
        Forms("Anmeldung Menü").Anmeldung_Mail_PDF_oV.visible = CBool(.Fields("Anmeldung").Value)
     
        Forms("Anmeldung Menü").Übersichtsblatt_Vorschau.visible = CBool(.Fields("Übersichtsblatt").Value)
        Forms("Anmeldung Menü").Übersichtsblatt_Drucken.visible = CBool(.Fields("Übersichtsblatt").Value)
        Forms("Anmeldung Menü").Übersichtsblatt_PDF.visible = CBool(.Fields("Übersichtsblatt").Value)
        Forms("Anmeldung Menü").Übersichtsblatt_Drucken_kurz.visible = CBool(.Fields("Übersichtsblatt").Value)
         
        Forms("Anmeldung Menü").Schulungszertifikat_Vorschau.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_Drucken.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_PDF.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_RTF.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_Mail_PDF.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_Mail_PDF_oV.visible = CBool(.Fields("Schulungszertifikat").Value)
        Forms("Anmeldung Menü").Schulungszertifikat_Bez.visible = CBool(.Fields("Schulungszertifikat").Value)
         
        End If
     
     
     'Die Finanzbestätigungen nur dann prüfen, wenn der Reiter überhaupt sichtbar ist
     If Forms("Anmeldung Menü").Reiter_Finanzbestätigungen.visible = True Then
        
        Forms("Anmeldung Menü").Stornierung_OK_Vorschau.visible = CBool(.Fields("Stornierung_OK").Value)
        Forms("Anmeldung Menü").Stornierung_OK_Drucken.visible = CBool(.Fields("Stornierung_OK").Value)
        Forms("Anmeldung Menü").Stornierung_OK_PDF.visible = CBool(.Fields("Stornierung_OK").Value)
        Forms("Anmeldung Menü").Stornierung_OK_RTF.visible = CBool(.Fields("Stornierung_OK").Value)
        Forms("Anmeldung Menü").Stornierung_OK_Mail_PDF_oV.visible = CBool(.Fields("Stornierung_OK").Value)
        Forms("Anmeldung Menü").Stornierung_OK_Mail_PDF.visible = CBool(.Fields("Stornierung_OK").Value)
         
        Forms("Anmeldung Menü").Stornierung_MK_Vorschau.visible = CBool(.Fields("Stornierung_MK").Value)
        Forms("Anmeldung Menü").Stornierung_MK_Drucken.visible = CBool(.Fields("Stornierung_MK").Value)
        Forms("Anmeldung Menü").Stornierung_MK_PDF.visible = CBool(.Fields("Stornierung_MK").Value)
        Forms("Anmeldung Menü").Stornierung_MK_RTF.visible = CBool(.Fields("Stornierung_MK").Value)
        Forms("Anmeldung Menü").Stornierung_MK_Mail_PDF_oV.visible = CBool(.Fields("Stornierung_MK").Value)
        Forms("Anmeldung Menü").Stornierung_MK_Mail_PDF.visible = CBool(.Fields("Stornierung_MK").Value)
         
        Forms("Anmeldung Menü").Anzahlung_Vorschau.visible = CBool(.Fields("Anzahlung").Value)
        Forms("Anmeldung Menü").Anzahlung_Drucken.visible = CBool(.Fields("Anzahlung").Value)
        Forms("Anmeldung Menü").Anzahlung_PDF.visible = CBool(.Fields("Anzahlung").Value)
        Forms("Anmeldung Menü").Anzahlung_RTF.visible = CBool(.Fields("Anzahlung").Value)
        Forms("Anmeldung Menü").Anzahlung_Mail_PDF_oV.visible = CBool(.Fields("Anzahlung").Value)
        Forms("Anmeldung Menü").Anzahlung_Mail_PDF.visible = CBool(.Fields("Anzahlung").Value)
         
        Forms("Anmeldung Menü").Zahlungserinnerung_Vorschau.visible = CBool(.Fields("Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").Zahlungserinnerung_Drucken.visible = CBool(.Fields("Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").Zahlungserinnerung_PDF.visible = CBool(.Fields("Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").Zahlungserinnerung_RTF.visible = CBool(.Fields("Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").Zahlungserinnerung_Mail_PDF_OV.visible = CBool(.Fields("Zahlungserinnerung").Value)
        Forms("Anmeldung Menü").Zahlungserinnerung_Mail_PDF.visible = CBool(.Fields("Zahlungserinnerung").Value)
        
        Forms("Anmeldung Menü").Zahlungsaufforderung_Vorschau.visible = CBool(.Fields("Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").Zahlungsaufforderung_Drucken.visible = CBool(.Fields("Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").Zahlungsaufforderung_PDF.visible = CBool(.Fields("Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").Zahlungsaufforderung_RTF.visible = CBool(.Fields("Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").Zahlungsaufforderung_Mail_PDF_oV.visible = CBool(.Fields("Zahlungsaufforderung").Value)
        Forms("Anmeldung Menü").Zahlungsaufforderung_Mail_PDF.visible = CBool(.Fields("Zahlungsaufforderung").Value)
         
        Forms("Anmeldung Menü").Zahlungseingang_Vorschau.visible = CBool(.Fields("Zahlungseingang").Value)
        Forms("Anmeldung Menü").Zahlungseingang_Drucken.visible = CBool(.Fields("Zahlungseingang").Value)
        Forms("Anmeldung Menü").Zahlungseingang_PDF.visible = CBool(.Fields("Zahlungseingang").Value)
        Forms("Anmeldung Menü").Zahlungseingang_Mail_PDF_oV.visible = CBool(.Fields("Zahlungseingang").Value)
        Forms("Anmeldung Menü").Zahlungseingang_Mail_PDF.visible = CBool(.Fields("Zahlungseingang").Value)
         
        Forms("Anmeldung Menü").Stornierung_N_Vorschau.visible = CBool(.Fields("Stornierung_N").Value)
        Forms("Anmeldung Menü").Stornierung_N_Drucken.visible = CBool(.Fields("Stornierung_N").Value)
        Forms("Anmeldung Menü").Stornierung_N_PDF.visible = CBool(.Fields("Stornierung_N").Value)
        Forms("Anmeldung Menü").Stornierung_N_RTF.visible = CBool(.Fields("Stornierung_N").Value)
        Forms("Anmeldung Menü").Stornierung_N_Mail_PDF_oV.visible = CBool(.Fields("Stornierung_N").Value)
        Forms("Anmeldung Menü").Stornierung_N_Mail_PDF.visible = CBool(.Fields("Stornierung_N").Value)
         
        End If
     
     

     Forms("Anmeldung Menü").PersFZ_Optionsfeld_1_Titel.visible = CBool(.Fields("PersFZ_Optionsfeld_1_Titel").Value)
     Forms("Anmeldung Menü").PersFZ_Optionsfeld_1_Inhalt.visible = CBool(.Fields("PersFZ_Optionsfeld_1_Titel").Value)
     Forms("Anmeldung Menü").PersFZ_Optionsfeld_2_Titel.visible = CBool(.Fields("PersFZ_Optionsfeld_2_Titel").Value)
     Forms("Anmeldung Menü").PersFZ_Optionsfeld_2_Inhalt.visible = CBool(.Fields("PersFZ_Optionsfeld_2_Titel").Value)
     Forms("Anmeldung Menü").PersFZ_Optionsfeld_3_Titel.visible = CBool(.Fields("PersFZ_Optionsfeld_3_Titel").Value)
     Forms("Anmeldung Menü").PersFZ_Optionsfeld_3_Inhalt.visible = CBool(.Fields("PersFZ_Optionsfeld_3_Titel").Value)
     
     .Close
     End With



'Jetzt das Personenmenü aktualisieren
If isloaded("Person Menü") = True Then
   Forms("Person Menü").Person_Unterformular_Freizeiten.Form.Filter = Forms("Person Menü").Person_Unterformular_Freizeiten.Form.Filter
   End If





Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:

Set rst = Nothing


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Anmeldungmenü_Voreinstellungen", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Feldfarbe_bestimmen
' Autor          : Stefan
' Datum          : 19.04.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Feldfarbe_bestimmen(bEinfärben As Boolean, oFormfield As Label)
On Error GoTo sprFehler



If bEinfärben = True Then
   oFormfield.BackColor = 2366701
   oFormfield.ForeColor = 16777215
   oFormfield.BorderStyle = 1
   oFormfield.BorderColor = 0
   Else
   oFormfield.BackColor = 16777215
   oFormfield.ForeColor = -2147483615
   oFormfield.BorderStyle = 0
   oFormfield.BorderColor = -2147483633
   End If

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Anmeldungen_Modul", "Feldfarbe_bestimmen")

End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Freizeitanmeldung_erstellen
' Autor          : Stefan
' Datum          : 26.02.2015
' Beschreibung   : Erstellt eine Freizeitanmeldung für eine Person mit allen vorher nötigen Prüfungen
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Freizeitanmeldung_erstellen(intErfolgsmeldung As Integer, intPers_ID As Integer, _
                                                     intFZ_ID As Integer, intPersFZ_Status_Person As Integer) As Boolean

On Error GoTo sprFehler

Dim intPersFZ_ID As Long
Dim intLogeintrag As Integer
Dim intGeschlechtTNmaxTemp As Integer

Dim rst_Person As DAO.Recordset
Dim rst_Freizeit As DAO.Recordset




Set rst_Person = SPRecordset("Prod_Aufruf_Person", 1, intPers_ID, 1)
Set rst_Freizeit = SPRecordset("Prod_Aufruf_Freizeit", 1, intFZ_ID)



'Prüfen, ob die Person eine Freizeitsperre hat - falls ja, abbrechen
If rst_Person("Pers_Freizeitsperre").Value = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Achtung! Bei der Person ist eine Freizeitsperre eingetragen! " & _
          "Der Importvorgang wird daher abgebrochen. Nähere Infos zur Sperre können dem Hinweistext bei der Person " & _
          "entnommen werden.", 1, True, False)
   GoTo sprAusstieg
   End If


'Warnung ausgeben, wenn schon eine Verknüpfung zwischen Person und Freizeit besteht
intPersFZ_ID = SPAktionsabfrage("Prod_Suche_PersFZ", 1, rst_Person("Pers_ID").Value, rst_Freizeit("FZ_ID").Value)

If intPersFZ_ID > 0 Then
   
   Select Case Meldung("Offensichtlich besteht schon eine Verknüpfung zwischen der Person und der Freizeit!" & vbCrLf & vbCrLf & _
                      "Wollen Sie direkt zu der Anmeldung springen?", vbInformation + vbYesNo, "Anmeldung bereits vorhanden!")
          
          Case vbYes
               
               'Jetzt das Anmeldemenü aufrufen
               If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then
                  Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Aufruf der Freizeitanmeldung im Anmeldung-Menü!", 1, True, False)
                  GoTo sprFehler
                  Else
                  intPersonAufrufart = 1 'Ändern der Person beim Aufruf aus dem Anmeldemenü ermöglichen
                  GoTo sprAusstieg
                  End If
                
          Case vbNo
               GoTo sprAusstieg
                      
          End Select
                      
   End If




'Bei Teilnehmern prüfen, ob zu alt oder zu jung für die Freizeit - falls kein Alter eingetragen wurde, dann erst rückfragen
If intPersFZ_Status_Person < 300 Then
   If IsDate(rst_Person("Pers_Geburtsdatum").Value) = False Then
      Select Case Meldung("Für die Person ist kein Geburtsdatum eingetragen. Daher kann keine Altersprüfung erfolgen. " & _
                         "Soll die Person trotzdem angemeldet werden?", vbQuestion + vbYesNo, "Fehlendes Geburtsdatum")
             Case vbNo
                  GoTo sprAusstieg

             End Select

      Else

      If Funktion_Alter_Freizeitteilnehmer_prüfen(rst_Freizeit("FZ_Alter_min").Value, _
                                                  rst_Freizeit("FZ_Alter_max").Value, _
                                                  rst_Person("Pers_Geburtsdatum").Value, _
                                                  rst_Freizeit("FZ_Beginn").Value) = False Then
         
         GoTo sprAusstieg
         End If
      End If
   End If



'Vor der Erstellung der Freizeitanmeldung den Logeintrag bestimmen
If intPersFZ_Status_Person >= 300 Then
   intLogeintrag = 2
   Else
   intLogeintrag = 1
   End If


'Da offensichtlich noch keine Verknüpfung besteht - diese jetzt erstellen - zuletzt geändert am: 14.10.2020
intPersFZ_ID = SPAktionsabfrage("Prod_Insert_PersFZ", 1, rst_Person("Pers_ID").Value, rst_Freizeit("FZ_ID").Value, intPersFZ_Status_Person, _
                                0, 0, 0, 0, 0, , 0, 0, , , , 0, , 0, 0, , Format(Date, "YYYYMMDD"), Format(Time, "HH:MM:SS"), , , , 0, , _
                                0, , , 0, , , , 0, , , , , , , , , , 0, TempVars("Benutzer_ID").Value, intLogeintrag)


'Prüfen, ob die Anmeldung korrekt eingetragen wurde
If intPersFZ_ID = 0 Then GoTo sprFehler





'Jetzt das Anmeldemenü aufrufen
If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Aufruf der Freizeitanmeldung im Anmeldung-Menü!", 1, True, False)
   GoTo sprFehler
   End If



Select Case intPersFZ_Status_Person

       Case Is < 300

            'Jetzt gleich den Reiter mit den Bestätigungen aktivieren
            Forms("Anmeldung Menü").Controls("Anmeldung_Menü_Register").Pages("Reiter_Bestätigungen").SetFocus
            Forms("Anmeldung Menü").Repaint


            'Frühbucherrabatt eintragen, falls möglich
            If Funktion_Frühbucherrabatt = False Then
               Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Überprüfen, ob ein Frühbucherrabatt vergeben werden kann!", 1, True, False)
               End If


            'Anhand des Geschlechts, die maximale Teilnehmerzahl für dieses Geschlecht herausfinden
            If rst_Person("Pers_Geschlecht").Value = 10 Then
               If Not IsNull(rst_Freizeit("FZ_TN_max_männlich").Value) Then intGeschlechtTNmaxTemp = rst_Freizeit("FZ_TN_max_männlich").Value
               Else
               If Not IsNull(rst_Freizeit("FZ_TN_max_weiblich").Value) Then intGeschlechtTNmaxTemp = rst_Freizeit("FZ_TN_max_weiblich").Value
               End If


            'Prüfen, ob die Freizeit schon voll ist
            If Funktion_Freizeitbelegung_prüfen(intPersFZ_ID, intErfolgsmeldung) = 0 Then Call Erfolgsmeldung(2, "Fehler bei der Prüfung der Warteliste!", 2, True, False)


       Case Is >= 300

            'Jetzt gleich den Reiter mit den Bestätigungen aktivieren
            Forms("Anmeldung Menü").Controls("Anmeldung_Menü_Register").Pages("Reiter_MA_Bestätigungen").SetFocus
            Forms("Anmeldung Menü").Repaint
              
            'Bei einer Mitarbeiteranmeldung prüfen, ob für die Freizeit ein Führungszeugnis benötigt wird und dieses schon vorhanden ist
            If Führungszeugnis_erforderlich(intPersFZ_ID) < 0 Then GoTo sprFehler
              

       End Select



'Jetzt das Freizeit-Verknüpfen Menü einrichten
Call Anmeldungmenü_Voreinstellungen(1, intPersFZ_ID)


'Ändern der Person beim Aufruf aus dem Anmeldemenü ermöglichen
intPersonAufrufart = 1


sprAusstieg:

Set rst_Person = Nothing
Set rst_Freizeit = Nothing

Funktion_Freizeitanmeldung_erstellen = True

On Error GoTo 0
Exit Function


sprFehler:


Set rst_Person = Nothing
Set rst_Freizeit = Nothing

Funktion_Freizeitanmeldung_erstellen = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Funktion_Freizeitanmeldung_erstellen", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Anmeldemenü_aktualisieren
' Autor          : Stefan
' Datum          : 11.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Anmeldemenü_aktualisieren(strReiter As String)


'Fehler abfangen
If strReiter = vbNullString Then Exit Sub
If isloaded("Anmeldung Menü") = False Then Exit Sub





'Den entsprechenden Reiter des Anmeldemenüs aktualisieren
Select Case strReiter

       Case Is = "Optionen"
         
            If Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.Filter = vbNullString Then
               Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
               Else
               Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.Filter = Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.Filter
               End If
              
            If Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = False Then Forms("Anmeldung Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True
                  
                   
       Case Is = "Buchhaltung"
               
            If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter = vbNullString Then
               Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter = "BU_ID>0"
               Else
               Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter = Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter
               End If
                 
            If Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.FilterOn = False Then Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.FilterOn = True
            
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungen_Summe.Form.Requery
            Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungen_Summe.Form.Repaint
                
             
       End Select
     




On Error GoTo sprFehler



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Anmeldungen_Modul", "Anmeldemenü_aktualisieren", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Anmeldung_Änderungen_speichern
' Autor          : Stefan
' Datum          : 26.01.2018
' Beschreibung   : Speichert die Änderungen am Formular
'---------------------------------------------------------------------------------------
'
Public Function Anmeldung_Änderungen_speichern(bMeldung As Boolean) As Boolean

On Error GoTo sprFehler

Dim oForm As Form


If isloaded("Anmeldung Menü") = False Then GoTo sprFehler


Set oForm = Forms("Anmeldung Menü")


'Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
If SPAktionsabfrage("Prod_Update_PersFZ", 1, oForm.PersFZ_ID.Value, oForm.Pers_ID.Value, oForm.FZ_ID.Value, CNullInt(oForm.PersFZ_Status_Person.Value), CInt(oForm.PersFZ_Freizeitleiter.Value), CInt(oForm.PersFZ_Kassierer.Value), CInt(oForm.PersFZ_Materialwart.Value), _
                                             CInt(oForm.PersFZ_Küche.Value), CInt(oForm.PersFZ_Teilnahmebestätigung.Value), SQLDatum(oForm.PersFZ_Teilnahmebestätigung_Datum.Value), CInt(oForm.PersFZ_Teilnahmebestätigung_per_Post.Value), _
                                             CInt(oForm.PersFZ_Teilnahmebestätigung_Emailrückmeldung.Value), Null, Null, Null, CInt(oForm.PersFZ_Freizeitbrief_verschickt.Value), _
                                             SQLDatum(oForm.PersFZ_Freizeitbrief_verschickt_am.Value), CInt(oForm.PersFZ_Warteliste.Value), CInt(oForm.PersFZ_Elternbestätigung.Value), SQLDatum(oForm.PersFZ_Elternbestätigung_angefordert_am.Value), _
                                             SQLDatum(oForm.PersFZ_Anmeldedatum.Value), oForm.PersFZ_Anmeldezeit.Value, Null, SQLDatum(oForm.PersFZ_spätere_Anreise.Value), _
                                             SQLDatum(oForm.PersFZ_frühere_Abreise.Value), CInt(oForm.PersFZ_Zahlung_angemahnt.Value), SQLDatum(oForm.PersFZ_Datum_Mahnung.Value), _
                                             CInt(oForm.PersFZ_Absage.Value), SQLDatum(oForm.PersFZ_Absage_Datum.Value), CNullString(oForm.PersFZ_Absage_Grund.Value), CInt(oForm.PersFZ_Stornierung.Value), _
                                             SQLDatum(oForm.PersFZ_Stornierung_am.Value), SQLDatum(oForm.PersFZ_Stornierung_bestätigt_am.Value), CNullString(oForm.PersFZ_Quelle.Value), _
                                             CInt(oForm.PersFZ_Gruppenanmeldung.Value), Null, CNullString(oForm.PersFZ_Hinweistext.Value), _
                                             CNullInt(oForm.PersFZ_Aufmerksam.Value), Null, TempVars("Benutzer_ID").Value, 2) = 0 Then GoTo sprFehler

      

oForm.Datenänderung.Value = False

If Formular_zurücksetzen(Forms("Anmeldung Menü")) = False Then GoTo sprFehler


If bMeldung = True Then Call Erfolgsmeldung(2, "Die geänderten Daten der Anmeldung wurden gespeichert", 0, True, False)


Anmeldung_Änderungen_speichern = True

Set oForm = Nothing

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Anmeldungen_Modul", "Anmeldung_Änderungen_speichern")
   End If
Call Erfolgsmeldung(2, "Fehler beim Updaten der Anmeldung!", 3, True, False)
Anmeldung_Änderungen_speichern = False
Set oForm = Nothing

Exit Function


End Function


'------------------------------------------------------------------------------------------
' Prozedur        : Anmeldung_via_Email
' Autor           : Stefan
' Datum           : 18.01.2015
' Letzte Änderung :
' Beschreibung    : Verschickt eine Anmeldebestätigung via E-Mail // Text direkt im SQL-Server erzeugt
'------------------------------------------------------------------------------------------
'
Sub Anmeldung_via_Email(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, intID As Long, strAnlage As String, strBestätigungsart As String)

On Error GoTo sprFehler


Dim bMailAnzeigen As Boolean
Dim bMailSenden As Boolean
Dim strLogfilebetreff As String
Dim strLogfiletext As String
Dim rst As DAO.Recordset






'Mailtext holen
Set rst = SPRecordset("Prod_Aufruf_Mailtext", 1, intID, intBericht, vbNullString, vbNullString, vbNullString, vbNullString, strAnlage, TempVars("Benutzer_ID").Value)


With rst

     'Auf Treffer prüfen
     If .EOF Then GoTo sprFehler

     'Prüfen, ob ein Empfänger vorhanden ist
     If IsNull(.Fields("Empfänger").Value) And intAusgabeart <> 9 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Empfänger hat keine gültige E-Mailadresse", 2, True, False, vbExclamation, "Fehlende E-Mailadresse")
        GoTo sprFehlerOhneMeldung
        End If

     
     'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Mailtext").Value) Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
        GoTo sprFehlerOhneMeldung
        End If


     'Entsprechend der Ausgabeart Versandmodus einstellen
     Select Case intAusgabeart

            'Standardausgabe als PDF
            Case 5 To 8
                 bMailAnzeigen = False
                 bMailSenden = True
                 strLogfilebetreff = "Bestätigung per E-Mail verschickt"
                 strLogfiletext = "Verschickt wurde der Bericht " & Chr$(34) & strBestätigungsart & Chr$(34) & _
                                  " an die E-Mailadresse " & .Fields("Empfänger").Value
       
            Case Is = 9
                 bMailAnzeigen = True
                 bMailSenden = False
                 strLogfilebetreff = "E-Mail mit Bestätigung erstellt (manueller Versand)"
                 strLogfiletext = "Erstellt wurde der Bericht " & Chr$(34) & strBestätigungsart & Chr$(34) & _
                                  " - adressiert an die E-Mailadresse " & .Fields("Empfänger").Value
              
            Case Else
                 GoTo sprFehler
              
            End Select
     
     
     
     'Jetzt das Mail versenden - zuletzt überprüft am: 04.03.2020
     If Funktion_Mailversand(CNullString(.Fields("Empfänger").Value), .Fields("EmpfängerCC").Value, "", .Fields("Betreff").Value, _
                             .Fields("Mailtext").Value, bMailAnzeigen, bMailSenden, intErfolgsmeldung, .Fields("Bestätigungsart").Value) = False Then GoTo sprFehlerOhneMeldung
    
     '(((Den Versand der Teilnehmerbestätigung ins Logfile schreiben)))
     If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intID, strLogfilebetreff, intBericht, strLogfiletext, TempVars("Benutzer_ID").Value, 1) = 0 Then
        Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
        End If
              
     End With
     
     

sprFehlerOhneMeldung:



Set rst = Nothing

On Error GoTo 0
Exit Sub


sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
   
   
Call Fehler("Anmeldungen_Modul", "Anmeldung_via_Email", 0, Err.Description)


End Sub






'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Freizeitanmeldung_löschen
' Autor          : Stefan
' Datum          : 16.11.2018
' Beschreibung   : Löscht eine Freizeitanmeldung - Aufruf aus der Liste der TN oder MA im Freizeitmenü
'---------------------------------------------------------------------------------------
'
Function Freizeitanmeldung_löschen(intPersFZ_ID As Long, intErfolgsmeldung As Integer) As Boolean

On Error GoTo sprFehler

Dim intPersFZ_Status_Person As Integer
Dim intPers_Geschlecht As Integer
Dim strName As String
Dim intPers_ID As Integer
Dim intFZ_ID As Long
Dim bAufWarteliste As Boolean

Dim rst As DAO.Recordset





'Wenn bereits eine für die EÜR relevante Freizeitanmeldung gelöscht werden soll, dann vorher aussteigen
If SPCount("BU_ID", "Buchungen", "PersFZ_ID=" & intPersFZ_ID & " AND BUA_ID IN (1, 11, 13, 21, 22, 101, 111, 113)") > 0 Then
   Call Erfolgsmeldung(2, "Die Anmeldung kann nicht gelöscht werden, da mit ihr noch eine für die Buchhaltung / EÜR relevante Buchung verknüpft ist (z.B. ein Geldeingang eines Teilnehmers)", 2, True, False)
   GoTo sprAusstieg
   End If

'Wenn bereits eine gesperrte Buchung gelöscht werden soll, dann aussteigen
If SPCount("BU_ID", "Buchungen", "PersFZ_ID=" & intPersFZ_ID & " AND BU_gesperrt<>0") > 0 Then
   Call Erfolgsmeldung(2, "Die Anmeldung kann nicht gelöscht werden, da mit ihr noch eine gesperrte Buchung verknüpft ist (z.B. ein Geldeingang eines Teilnehmers aus einem Vorjahr)", 2, True, False)
   GoTo sprAusstieg
   End If




'Recordset laden
Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intPersFZ_ID)

With rst
     
     'Vor dem Löschen noch einmal rückfragen
     Select Case Meldung("Soll die Verknüpfung zwischen" & vbCrLf & vbCrLf & _
                        "Vorname:" & vbTab & vbTab & .Fields("Pers_Vorname").Value & vbCrLf & _
                        "Nachname:" & vbTab & .Fields("Pers_Nachname").Value & vbCrLf & _
                        "Geburtsdatum:" & vbTab & .Fields("Pers_Geburtsdatum").Value & vbCrLf & vbCrLf & _
                        "angemeldet als:" & vbTab & .Fields("PersFZ_Status_Person").Value & vbCrLf & _
                        "bei der Freizeit:" & vbCrLf & vbCrLf & _
                        "ID:" & vbTab & vbTab & .Fields("FZ_ID").Value & vbCrLf & _
                        "Titel:" & vbTab & vbTab & .Fields("FZ_Titel").Value & vbCrLf & _
                        "Ort:" & vbTab & vbTab & .Fields("FZ_Ort").Value & vbCrLf & _
                        "Land:" & vbTab & vbTab & .Fields("FZ_Land").Value & vbCrLf & _
                        "Beginn:" & vbTab & vbTab & .Fields("FZ_Beginn").Value & vbCrLf & vbCrLf & _
                        "tatsächlich gelöscht werden?", vbYesNo + vbQuestion, "Freizeitanmeldung löschen")
                 
                 Case vbNo
                      Freizeitanmeldung_löschen = True
                      Exit Function
                 
                 End Select



     'Prüfen, ob die Anmeldung im Rahmen einer Gruppenanmeldung, deren Gruppenleiter die Person ist erfolgte
     If .Fields("GL_ID").Value = .Fields("Pers_ID").Value Then
   
        'Vor dem versehentlichen Löschen der Gruppe warnen
        Select Case Meldung("Achtung!" & vbCrLf & vbCrLf & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value & _
                            " ist der Gruppenleiter der Gruppe " & .Fields("Gruppe_Titel").Value & " (ID: " & .Fields("Gruppe_ID").Value & ")" & vbCrLf & vbCrLf & _
                            "Soll die Freizeitanmeldung trotzdem gelöscht werden?", vbExclamation + vbYesNo, "Gruppenanmeldung - Löschen des Gruppenleiters")
               Case vbNo
                    'Abbruch durch den Benutzer ist kein Fehler
                    Freizeitanmeldung_löschen = True
                    GoTo sprAusstieg
                    
               End Select
   
        End If



     'Variablen befüllen
     intPers_ID = .Fields("Pers_ID").Value
     intFZ_ID = .Fields("FZ_ID").Value
     bAufWarteliste = .Fields("PersFZ_Warteliste").Value
     intPersFZ_Status_Person = .Fields("PersFZ_Status_Person").Value
     strName = .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value
     intPers_Geschlecht = .Fields("Pers_Geschlecht").Value


     End With


'Jetzt die Anmeldung löschen
If SPAktionsabfrage("Prod_Delete_Anmeldung", 1, intPersFZ_ID) = 0 Then GoTo sprFehler


'(((Logfile-Eintrag Freizeitanmeldung)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Freizeitanmeldung durch Benutzer gelöscht", 0, _
                    "Angemeldet war " & strName & " als " & DLookup("Kat_Klartext", "ptProd_Aufruf_Katalogwerte_3", "Kat_Wert=" & intPersFZ_Status_Person) & " für die Freizeit-ID " & intFZ_ID, TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If


'Das Personenmenü aktualisieren
If isloaded("Person Menü") = True Then
   Forms("Person Menü").Person_Unterformular_Freizeiten.Form.Filter = Forms("Person Menü").Person_Unterformular_Freizeiten.Form.Filter
   End If

'Das Freizeitmenü aktualisieren
If isloaded("Freizeit Menü") = True Then
   Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter
   Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter
   End If


'Falls die Person auf der Warteliste stand oder ein Mitarbeiter war, ist keine weiter Prüfung notwendig
If bAufWarteliste = True Or intPersFZ_Status_Person >= 300 Then GoTo sprAusstieg


'Prüfen, ob der frei gewordene Freizeitplatz vergeben werden kann
If Funktion_frei_gewordenen_Freizeitplatz_prüfen(intFZ_ID, intPers_Geschlecht, intErfolgsmeldung) = True Then
   End If
                                                 

sprAusstieg:

Set rst = Nothing

Freizeitanmeldung_löschen = True



On Error GoTo 0
Exit Function

sprFehler:


Set rst = Nothing

Freizeitanmeldung_löschen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Freizeitanmeldung_löschen", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Frühbucherrabatt
' Autor          : Stefan
' Datum          : 02.08.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Funktion_Frühbucherrabatt() As Boolean

Dim dAnmeldedatum As Date
Dim intBU_ID As Long
Dim intBetrag As Integer

On Error GoTo sprFehler


'Prüfen, ob bereits ein Anmeldedatum eingetragen ist, sonst das aktuelle Tagesdatum nehmen
If IsDate(Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_Frühbucherrabatt_Datum.Value) = True Then
   dAnmeldedatum = Forms("Anmeldung Menü").PersFZ_Anmeldedatum.Value
   Else
   dAnmeldedatum = Format(Date, "dd.mm.yyyy")
   End If


'Prüfen, ob bereits ein Frühbucherrabatt eingetragen ist
If SPCount("BU_ID", "Buchungen", "PersFZ_ID=" & Forms("Anmeldung Menü").PersFZ_ID.Value & _
           " AND BUA_ID=153") > 0 Then
   Call Erfolgsmeldung(2, "Bei der Anmeldung Nr. " & Forms("Anmeldung Menü").PersFZ_ID.Value & " ist bereits ein Frühbucherrabatt eintragen", _
                       1, True, False)
   Funktion_Frühbucherrabatt = True
   End If


   
'Prüfen, ob ein Frühbucherrabatt vergeben werden kann
If Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_Frühbucherrabatt.Value = True And Forms("Anmeldung Menü").PersFZ_Status_Person.Value < 300 Then

   'Falls das Anmeldedatum vor dem Datum des Frühbucherrabatts liegt, Rabatt eintragen
   If DateDiff("d", Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_Frühbucherrabatt_Datum.Value, dAnmeldedatum) < 1 Then
      
      intBetrag = Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_Frühbucherrabatt_Preis.Value - Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_Preis.Value
      
      'Erst einmal die Buchung anlegen - zuletzt geändert am: 24.01.2020
      intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, Forms("Anmeldung Menü").Unterformular_Freizeit.Form.FZ_ID.Value, _
                                  Forms("Anmeldung Menü").PersFZ_ID.Value, Forms("Anmeldung Menü").Unterformular_Person.Form.Pers_ID.Value, _
                                  Null, Null, Null, Null, Null, 153, Null, Format(Date, "YYYYMMDD"), intBetrag, "Frühbucherrabatt", "", "", TempVars("Benutzer_ID").Value, 1)

      'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
      If intBU_ID = 0 Then GoTo sprFehler

      '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
      If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, Forms("Anmeldung Menü").PersFZ_ID.Value, "Buchung für Freizeitanmeldung erstellt", 0, _
                          "Automatisch Frühbucherrabatt eingetragen", TempVars("Benutzer_ID").Value, 1) = 0 Then
         Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
         End If
      
      Call Erfolgsmeldung(2, "Aufgrund des Anmeldedatums wurde ein Frühbucherrabatt eingetragen!", 1, True, False)
      
      End If
   
   End If


'Jetzt noch den Reiter mit den Buchungen aktualisieren
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter = Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Filter
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungen_Summe.Form.Requery
Forms("Anmeldung Menü").Unterformular_Buchhaltung.Form.Unterformular_Buchungen_Summe.Form.Repaint


Funktion_Frühbucherrabatt = True


Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Anmeldungen_Modul", "Funktion_Frühbucherrabatt")
   End If

Funktion_Frühbucherrabatt = False



End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Externes_Freizeitticket
' Autor          : Stefan
' Datum          : 04.11.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Externes_Freizeitticket(intAusgabeart As Integer, intErfolgsmeldung As Integer, intPersFZ_ID As Long) As String


Dim intFZ_ID As Long
Dim rst As DAO.Recordset
Dim rst_field As Variant
Dim strSpeicherpfad As String
Dim WordObj As Object
Dim WordDoc As Object
Dim varRange As Variant
Dim varTabelle As Variant
Dim i As Integer

Const wdSaveChanges As Long = -1
Const wdExportFormatPDF As Long = 17


On Error GoTo sprFehler


'Die FZ-ID bestimmen
intFZ_ID = SPLookup("FZ_ID", "PersFZ", "PersFZ_ID=" & intPersFZ_ID)


'Prüfen, ob die Word Vorlage vorhanden ist
If Dir$(Application.CurrentProject.Path & "\Vorlagen\" & "Freizeitticket_" & intFZ_ID & ".dotx") = "" Then
   Call Erfolgsmeldung(2, "Die benötigte Wordvorlage " & Application.CurrentProject.Path & "\Vorlagen\" & "Freizeitticket_" & intFZ_ID & ".dotx " & _
                          "ist nicht vorhanden!", 2, True, False)
   Exit Function
   End If


'Jetzt Winword öffnen
Set WordObj = Word_holen
WordObj.visible = True

'Mit der Vorlage ein neues Dokument erstellen und übernehmen
WordObj.Documents.Add Template:=Application.CurrentProject.Path & "\Vorlagen\" & "Freizeitticket_" & intFZ_ID & ".dotx", NewTemplate:=False
Set WordDoc = WordObj.ActiveDocument


'Den Recordset mit Daten füllen
Set rst = SPRecordset("Prod_Bericht_Anmeldung_Listen", 1, intPersFZ_ID, 201, "Freizeitticket", , TempVars("Benutzer_ID").Value)


'Jetzt alle Datenfelder durchlaufen und die Werte übernehmen
With rst
          
     'Fehler abfangen
     If .EOF Then
        Call Erfolgsmeldung(2, "Fehler beim Zusammenstellen des externen Freizeittickets - keine Daten vorhanden!", 2, True, False)
        GoTo sprAusstieg
        End If
        
        
     .MoveFirst
          
     'Jetzt alle Datenfelder durchlaufen und prüfen, ob in Word entsprechende Formularfelder vorhanden sind
     For Each rst_field In rst.Fields
         
         If Dokument_Feld_existiert(WordDoc, rst_field.Name) = True Then
            WordDoc.FormFields(rst_field.Name).result = CNullString(rst.Fields(rst_field.Name).Value)
            End If
         
         Next rst_field
     
     'Den Speicherpfad festlegen
     strSpeicherpfad = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd") & "_" & Format(Time, "hh.mm") & "_Uhr " & "Freizeitticket Nr. " & .Fields("PersFZ_ID").Value & " - " & .Fields("Pers_Vorname").Value & " " & .Fields("Pers_Nachname").Value
     
     .Close
     
     End With

Set rst = Nothing



'Prüfen, ob in das Worddokument Freizeitoptionen eingefügt werden sollen
If Dokument_Textmarke_existiert(WordDoc, "Freizeitoptionen") = True Then



   'Recordset neu für die Freizeitoptionen aufrufen
   Set rst = SPRecordset("Prod_Bericht_Anmeldung_Listen", 1, intPersFZ_ID, 224, "Freizeitticket", , TempVars("Benutzer_ID").Value)


   'Jetzt alle Datenfelder durchlaufen und die Werte übernehmen
   With rst
          
        'Fehler abfangen
        If .EOF Then GoTo sprWeiter
        
        .MoveLast
        .MoveFirst
        
        'Die Textmarke in Word übernehmen
        Set varRange = WordDoc.Bookmarks("Freizeitoptionen").Range
        
        'Eine Tabelle einfügen
        Set varTabelle = WordDoc.Tables.Add(varRange, .RecordCount + 1, 3, 1, 1)
        
        'Den Rahmen formatieren
        varTabelle.PreferredWidthType = 2
        varTabelle.PreferredWidth = 100
        varTabelle.Borders.InsideLineStyle = 0
        varTabelle.Borders.OutsideLineStyle = 1
        varTabelle.BottomPadding = WordObj.CentimetersToPoints(0.1)
        
        'Die Überschriften setzen
        varTabelle.Rows(1).Range.Bold = True
        varTabelle.Cell(1, 1).Range.text = "Zusatzoption"
        varTabelle.Cell(1, 2).Range.text = "Getroffene Auswahl"
        varTabelle.Cell(1, 3).Range.text = "Kosten"
        
        i = 2
         
        Do Until .EOF
           varTabelle.Cell(i, 1).Range.text = .Fields("FZO_Titel").Value
           varTabelle.Cell(i, 2).Range.text = .Fields("Res_Titel").Value
           If .Fields("Kosten").Value <> 0 Then varTabelle.Cell(i, 3).Range.text = Format(.Fields("Kosten").Value, "#,##0.00 €")
           i = i + 1
           .MoveNext
           Loop
        
        .Close
        
        End With


sprWeiter:

   Set rst = Nothing
   
   End If


'Alle Referenzen erneuern
For i = 1 To WordDoc.Fields.count
     
    If WordDoc.Fields(i).type = 3 Then
       WordDoc.Fields(i).Update
       End If
     
    Next i



'Jetzt das Wordformular abspeichern
WordDoc.SaveAs strSpeicherpfad & ".docx"

If intAusgabeart <> 4 Then
   WordDoc.ExportAsFixedFormat OutputFileName:=strSpeicherpfad & ".pdf", ExportFormat:=wdExportFormatPDF
   End If


'Dokument schließen, wenn es nicht geöffnet bleiben soll
If intAusgabeart <> 0 Then
   WordDoc.Close wdSaveChanges
   
   'Word schließen, falls kein Dokument mehr geöffnet ist
   If WordObj.Documents.count = 0 Then
      WordObj.Quit
      End If
      
   End If


   
'Anhand der Ausgabeart die Rückgabe bestimmen
Select Case intAusgabeart
          
       Case Is = 4
            Externes_Freizeitticket = strSpeicherpfad
            Call Erfolgsmeldung(intErfolgsmeldung, "Bericht erfolgreich unter '" & strSpeicherpfad & ".docx' gespeichert!", , , , vbInformation, "Bericht gespeichert", strSpeicherpfad & ".docx")
       
       Case Else
            Externes_Freizeitticket = strSpeicherpfad
            Call Erfolgsmeldung(intErfolgsmeldung, "Bericht erfolgreich unter '" & strSpeicherpfad & ".pdf' gespeichert!", , , , vbInformation, "Bericht gespeichert", strSpeicherpfad & ".pdf")
       
       End Select
          

   
sprAusstieg:
   
   
Set rst = Nothing
Set WordObj = Nothing
Set WordDoc = Nothing


On Error GoTo 0
Exit Function



sprFehler:

Set rst = Nothing
Set WordObj = Nothing
Set WordDoc = Nothing

Externes_Freizeitticket = vbNullString


Call Fehler("Anmeldungen_Modul", "Externes_Freizeitticket", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Anmeldung_Übernahme_aus_Freizeit
' Autor          : Stefan
' Datum          : 12.03.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Anmeldung_Übernahme_aus_Freizeit(intAufrufart As Integer, intFZ_ID_Quelle As Long, intFZ_ID_Ziel As Long) As Boolean

On Error GoTo sprFehler


Dim intPersFZ_ID As Long
Dim intAnzahl_Übernommene As Integer
Dim intAufruf_TN_oder_MA As Integer
Dim intLogeintrag As Integer
Dim intPersFZ_Status_Person As Integer
Dim rst As DAO.Recordset



Select Case intAufrufart
       
       Case Is = 1
            intPersFZ_Status_Person = 100
            intAufruf_TN_oder_MA = 1
            intLogeintrag = 4
       
       Case Is = 2
            intPersFZ_Status_Person = 100
            intAufruf_TN_oder_MA = 2
            intLogeintrag = 4
              
       Case Is = 3
            intPersFZ_Status_Person = 300
            intAufruf_TN_oder_MA = 1
            intLogeintrag = 5
       
       Case Is = 4
            intPersFZ_Status_Person = 300
            intAufruf_TN_oder_MA = 2
            intLogeintrag = 5
              
       End Select




Set rst = SPRecordset("Prod_Aufruf_Anmeldungen", 1, intAufruf_TN_oder_MA, intFZ_ID_Quelle)


With rst
     
     If .EOF = True Then
        Call Erfolgsmeldung(2, "Die Quellfreizeit hat keine relevanten Anmeldungen entsprechend der Auswahl!", 2, True, False)
        GoTo sprAusstieg
        End If
             
     'Mauszeiger auf beschäftigt schalten
     DoCmd.Hourglass True
             
     .MoveFirst
        
     Do Until .EOF
        
        'Prüfen, ob bereits eine Verknüpfung zur Person besteht - falls ja, dann überspringen
        If SPCount("PersFZ_ID", "PersFZ", "Pers_ID=" & .Fields("Pers_ID").Value & " AND FZ_ID=" & intFZ_ID_Ziel) > 0 Then GoTo sprWeiter
        
        'Da offensichtlich noch keine Verknüpfung besteht - diese jetzt erstellen - zuletzt geändert am: 14.10.2020
        intPersFZ_ID = SPAktionsabfrage("Prod_Insert_PersFZ", 1, .Fields("Pers_ID").Value, intFZ_ID_Ziel, intPersFZ_Status_Person, _
                                        0, 0, 0, 0, 0, , 0, 0, , , , 0, , 0, 0, , Format(Date, "YYYYMMDD"), Format(Time, "HH:MM:SS"), , , , 0, , _
                                        0, , , 0, , , "Übernahme der Anmeldungen aus FZ " & intFZ_ID_Quelle, 0, , , , , , , , , , 0, TempVars("Benutzer_ID").Value, intLogeintrag)
        
         
         If intPersFZ_ID > 0 Then intAnzahl_Übernommene = intAnzahl_Übernommene + 1
         
sprWeiter:
         
        .MoveNext
        Loop
        
     .Close
                        
     End With


'Das Freizeitmenü aktualisieren, falls es geöffnet ist
If isloaded("Freizeit Menü") = True Then
   Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Mitarbeiter.Form.Filter
   Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter
   End If


'Das Formular mit der Datenübernahme schließen, wenn es noch offen ist
If isloaded("FZ Datenübernahme") = True Then
   DoCmd.Close acForm, "FZ Datenübernahme", acSaveNo
   End If


'Zum Schluss noch die abschließende Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurden insgesamt " & intAnzahl_Übernommene & " Anmeldungen aus der Freizeit ID " & intFZ_ID_Quelle & " übernommen.", 0, True, False)



sprAusstieg:

'Mauszeiger zurücksetzen
DoCmd.Hourglass False


Set rst = Nothing

Anmeldung_Übernahme_aus_Freizeit = True

On Error GoTo 0
Exit Function

sprFehler:

'Mauszeiger zurücksetzen
DoCmd.Hourglass False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Anmeldung_Übernahme_aus_Freizeit", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Bestätigungslink_eintragen
' Autor           : Stefan
' Datum           : 05.05.2015
' Letzte Änderung : 17.05.2021
' Beschreibung    : Berechnet den Bestätigungslink und trägt ihn in der Datenbank ein
'---------------------------------------------------------------------------------------
'
Public Function Bestätigungslink_eintragen(intPersFZ_ID As Long, strNachname As String, strVorname As String) As String
                              
On Error GoTo sprFehler


Dim strParameter As String
Dim strAB_ZC As Variant
      



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_PersFZ_Link_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Anmeldebestätigungen online einzutragen", 3, True, False)
   Exit Function
   End If




'Ggf. bereits bestehenden Zugangscode holen
strAB_ZC = SPLookup("PersFZ_Link_ZC", "PersFZ", "PersFZ_ID=" & intPersFZ_ID)


'Prüfen, ob für die Freizeitanmeldung schon ein Code eingetragen ist - sonst neu erstellen
If Leer(strAB_ZC) = True Then
   
   'Jetzt einen zufälligen Zugangscode für den Link erzeugen
   strAB_ZC = Zufallscode(20)
   
   'Zugangscode in Datenbank eintragen - zuletzt geändert am: 14.10.2020
   If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , strAB_ZC, , , , , , , , , , , , , _
                       , , , , , , , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler
   
   'Wenn das Anmeldung geöffnet ist, Daten erneuern
   If isloaded("Anmeldung Menü") = True Then
      Forms("Anmeldung Menü").Requery
      End If
   
   End If






strParameter = vbNullString
strParameter = strParameter & "PersFZ_ID=" & intPersFZ_ID & "&"
strParameter = strParameter & "AB_ZC=" & strAB_ZC & "&"
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")


'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
If Onlineschnittstelle(TempVars("DE_PersFZ_Link_URL").Value, 1, strParameter, "Anmeldebestaetigung") < 0 Then
   Call Erfolgsmeldung(2, "Fehler! Die Anmeldebestätigung für die Freizeitanmeldung Nr. " & intPersFZ_ID & " konnte nicht online eingetragen werden!", 2, True, False)
   Bestätigungslink_eintragen = vbNullString
   Else
   Bestätigungslink_eintragen = strAB_ZC
   End If


  


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Bestätigungslink_eintragen", 0, Err.Description)



End Function



Sub Test_Anmeldungen_erstellen()

'541
If Schulungsdatenbank_Anmeldungen_erstellen(59, 100, 10) < 0 Then
   Stop
   End If

End Sub




'---------------------------------------------------------------------------------------
' Prozedur        : Schulungsdatenbank_Anmeldungen_erstellen
' Autor           : Stefan
' Datum           : 06.06.2021
' Letzte Änderung : 06.06.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Schulungsdatenbank_Anmeldungen_erstellen(intFZ_ID As Long, intPersFZ_Status_Person As Integer, intAnzahl_Anmeldungen As Integer) As Integer

On Error GoTo sprFehler


Dim strPers_Geschlecht As String
Dim intGesamtzahl As Long
Dim intSchrittweite As Long
Dim i As Integer
Dim strLinkaufruf As String
Dim varParameter(11) As Variant
Dim rst As DAO.Recordset
Dim oInternetExplorer As Object
Dim oDropdownfelder As Variant
Dim oDropdown As Variant


Set rst = SPRecordset("Prod_Aufruf_Freizeit", 1, intFZ_ID)

If rst.EOF = True Then
   Schulungsdatenbank_Anmeldungen_erstellen = -1
   Call Erfolgsmeldung(2, "Mit der übergebenen Freizeit-ID wurde keine Freizeit gefunden!", 2, True)
   GoTo sprAusstieg
   End If


'Link für Anmeldung abrufen
strLinkaufruf = rst.Fields("FZ_online_URL").Value

'Alter festlegen
varParameter(0) = SQLDatum(DateAdd("yyyy", (CInt(rst.Fields("FZ_Alter_min").Value) * -1), Format(Date, "dd.mm.yyyy")))
varParameter(1) = SQLDatum(DateAdd("d", 1, DateAdd("yyyy", ((CInt(rst.Fields("FZ_Alter_max").Value) + 1) * -1), Format(Date, "dd.mm.yyyy"))))

'Exclusive Freizeit-ID
varParameter(3) = intFZ_ID

'Aufrufart übergeben - nach Person gruppiert mit Adressen
varParameter(11) = 2


rst.Close
Set rst = Nothing



'Jetzt die Suche starten
Set rst = SPRecordset("Prod_Suche_Newsletter", 1, varParameter)

If rst.EOF = True Then
   Schulungsdatenbank_Anmeldungen_erstellen = -2
   Call Erfolgsmeldung(2, "Mit der übergebenen Freizeit-ID wurde keine passende Person gefunden!", 2, True)
   GoTo sprAusstieg
   End If

With rst
      
     .MoveLast
     .MoveFirst
     
     i = 0
     intGesamtzahl = .RecordCount
     intSchrittweite = Int(intGesamtzahl / intAnzahl_Anmeldungen)
     
     Set oInternetExplorer = CreateObject("InternetExplorer.Application")
     oInternetExplorer.visible = True
     
     
     
     
     Do Until .EOF
        
sprBeginn:
        
        If i > intSchrittweite Then i = 0
        
        If Leer(.Fields("Email_Adresse").Value) = True Or _
           Leer(.Fields("Adr_Straße").Value) = True Or _
           Leer(.Fields("Adr_Nr_von").Value) = True Or _
           Leer(.Fields("Adr_PLZ").Value) = True Or _
           Leer(.Fields("Adr_Ort").Value) = True Then
           .MoveNext
           GoTo sprBeginn
           End If
        
        'Immer im Abstand der Schrittweite weitermachen
        i = i + 1

        If i < intSchrittweite Then
           GoTo sprWeiter
           End If
           
        i = 0
        
        'Klartext des Geschlechts bestimmen
        If .Fields("Pers_Geschlecht").Value = 10 Then strPers_Geschlecht = "männlich"
        If .Fields("Pers_Geschlecht").Value = 20 Then strPers_Geschlecht = "weiblich"
        
        
        oInternetExplorer.navigate strLinkaufruf & "&PNN=" & .Fields("Pers_Nachname").Value & _
                                                   "&PVN=" & .Fields("Pers_Vorname").Value & _
                                                   "&PGS=" & strPers_Geschlecht & _
                                                   "&PGT=" & Format(.Fields("Pers_Geburtsdatum").Value, "yyyymmdd") & _
                                                   "&AST=" & .Fields("Adr_Straße").Value & _
                                                   "&ANR=" & .Fields("Adr_Nr_von").Value & _
                                                   "&ABS=" & .Fields("Adr_Buchstabe").Value & _
                                                   "&APL=" & .Fields("Adr_PLZ").Value & _
                                                   "&AOR=" & .Fields("Adr_Ort").Value & _
                                                   "&EMA=" & .Fields("Email_Adresse").Value

        
        Do While oInternetExplorer.ReadyState <> 4
           
           Loop
        
        oInternetExplorer.Document.all("submit").Click
        
        
        Do While oInternetExplorer.ReadyState <> 4
           
           Loop
        
        
        Sleep 200
        
        
        'Falls es keine Zusatzoptionen gibt, dann gleich weitermachen
        If oInternetExplorer.Document.all("Webseite").Value = "zusatzoption.php" Then
          
           Set oDropdownfelder = oInternetExplorer.Document.getElementsByTagName("select")

           For Each oDropdown In oDropdownfelder
               oDropdown.selectedindex = 1
               Next oDropdown
           
           'Formular abschicken
           oInternetExplorer.Document.all("submit").Click
           
           Do While oInternetExplorer.ReadyState <> 4
              Loop
        
           Sleep 200
           
           End If
        
        
        
        
        'Falls es keine Zusatzoptionen gibt, dann gleich weitermachen
        If oInternetExplorer.Document.all("Webseite").Value = "datenueberpruefung.php" Then
           
           'Checkbox aktivieren
           oInternetExplorer.Document.all("bedingungen[]").Checked = True
           
           'Formular abschicken
           oInternetExplorer.Document.all("submit").Click
           
           GoTo sprWeiter
           End If
        
        
        
        
        
        
        
        
        Stop
        
        
        
'        oInternetExplorer.Document.all("UserId").Value = "name"
'        oInternetExplorer.Document.all("submit").Value = "pass" 'innerText
'        oInternetExplorer.Document.all.SignInForm.submit
        
        
sprWeiter:
        
        .MoveNext
        Loop
     
     .Close
     
     End With




sprAusstieg:
    
Set rst = Nothing
oInternetExplorer.Quit
Set oInternetExplorer = Nothing

On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Anmeldungen_Modul", "Schulungsdatenbank_Anmeldungen_erstellen", 0, Err.Description)



End Function