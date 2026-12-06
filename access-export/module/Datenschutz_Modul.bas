Option Compare Database



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Datenschutzmenü
' Autor          : Stefan
' Datum          : 11.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Aufruf_Datenschutzmenü()
On Error GoTo sprFehler



'Zuerst einmal die Datengrundlage schaffen
If SPRecordsource("Prod_Aufruf_Datenschutz", "_AP", 1, SQLDatum(CDate("31.12." & Format(Date, "yyyy") - 10))) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Datenschutz", "_HT", 2, SQLDatum(CDate(Format(Date, "yyyy-mm-dd")) - 90)) = "" Then Exit Sub


DoCmd.OpenForm "Datenschutzmenü", acNormal, , , acFormEdit, acHidden

'Sortierung und Filter einstellen
Forms("Datenschutzmenü").Unterformular_Personen.Form.Filter = "Pers_ID>0"
Forms("Datenschutzmenü").Unterformular_Personen.Form.FilterOn = True
Forms("Datenschutzmenü").Unterformular_Hinweistexte.Form.Filter = "PersFZ_ID>0"
Forms("Datenschutzmenü").Unterformular_Hinweistexte.Form.FilterOn = True


'Datumswert eintragen
Forms("Datenschutzmenü").Unterformular_Personen.Form.Unverändert_seit.Value = CDate("31.12." & Format(Date, "yyyy") - 10)

'Und noch sortieren
Forms("Datenschutzmenü").Unterformular_Personen.Form.OrderBy = "Pers_Nachname, Pers_Vorname"
Forms("Datenschutzmenü").Unterformular_Personen.Form.OrderByOn = True

'Sichtbar schalten
Forms("Datenschutzmenü").visible = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenschutz_Modul", "Aufruf_Datenschutzmenü")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Datenschutz_Infobrief_Aussonderung
' Autor          : Stefan
' Datum          : 19.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Datenschutz_Infobrief_Aussonderung(intPers_ID As Long) As Boolean

On Error GoTo sprFehler


'Den Bericht als PDF erstellen
If Berichterstellung(307, 2, 2, intPers_ID, "Anschreiben vor Datenschutz-Aussonderung", "Anschreiben vor Datenschutz-Aussonderung", "") = False Then GoTo sprFehler

'Das Logfile schreiben
If Logfile_schreiben(intPers_ID, Null, Null, Null, Null, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, 307, Null, _
   Null, Null, Null, "PDF mit Anschreiben aus Datenschutz-Menü heraus erstellt") = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Schreiben des Logeintrags zum Anschreiben vor der Datenschutz-Aussonderung", 3, True, False)
   End If



Datenschutz_Infobrief_Aussonderung = True

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Datenschutz_Infobrief_Aussonderung", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Datenschutz_Person_anonymisieren
' Autor          : Stefan
' Datum          : 22.10.2018
' Beschreibung   : Anonymisiert eine Person
'---------------------------------------------------------------------------------------
'
Public Function Datenschutz_Person_anonymisieren(intPers_ID As Long) As Boolean

On Error GoTo sprFehler


'Sicherheitsfrage vor dem Anonymisiervorgang
Select Case Meldung("Achtung! " & vbCrLf & vbCrLf & "Sie haben ausgewählt dass die Person anonymisiert werden soll. Dies bedeutet, dass alle personenbezogene Daten gelöscht werden." & _
                    vbCrLf & vbCrLf & "Dieser Prozess kann nicht mehr rückgängig gemacht werden - alle anonymisierten Daten sind unwiderbringlich verloren!!" & vbCrLf & vbCrLf & _
                    "Wollen Sie den Prozess jetzt wirklich starten?", vbCritical + vbYesNo, "Sicherheitsfrage vor Datenverlust")
       Case vbNo
            Datenschutz_Person_anonymisieren = True
            Exit Function
            
       End Select
                    
                   

'Jetzt die Anonymisierung durchführen
If SPAktionsabfrage("Prod_Delete_Person_anonymisieren", 1, intPers_ID, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value) = 0 Then
   Call Erfolgsmeldung(2, "Fehler bei der Durchführung der Anonymisierung!", 2, True, False)
   Datenschutz_Person_anonymisieren = True
   Exit Function
   End If



'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Die Anonymisierung wurde erfolgreich durchgeführt.", 1, True, False)


Datenschutz_Person_anonymisieren = True




On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Datenschutz_Person_anonymisieren", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Datenschutz_Person_Auskunft
' Autor          : Stefan
' Datum          : 22.01.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Datenschutz_Person_Auskunft(Optional intPers_ID As Long = 0) As Boolean

On Error GoTo sprFehler

Dim strEingabe As String
Dim strAusgabepfad As String
Dim strName As String



If intPers_ID = 0 Then

   strEingabe = Eingabe("Bitte geben Sie die ID der Person ein, für die eine Datenschutzauskunft erzeugt werden soll:", "Personen-ID eingeben")

   If strEingabe = vbNullString Then
      Call Erfolgsmeldung(2, "Abbruch durch den Benutzer", 1, True, False)
      GoTo sprEnde
      End If

   If IsNumeric(strEingabe) = False Then
      Call Erfolgsmeldung(2, "Es wurde keine Zahl eingegeben!", 2, True, False)
      GoTo sprEnde
      Else
      intPers_ID = CLng(strEingabe)
      End If

   If SPCount("Pers_ID", "Personen", "Pers_ID=" & intPers_ID) = 0 Then
      Call Erfolgsmeldung(2, "Mit der eingegebenen ID gibt es keine Person!", 2, True, False)
      GoTo sprEnde
      End If

   End If



'Die Personalien feststellen
strName = SPAktionsabfrage_str("Prod_Aufruf_Person_Eckdaten", 1, intPers_ID, 4)
strAusgabepfad = TempVars("Benutzer_Speicherpfad").Value & Format(Date, "yyyy-mm-dd ") & "Datenschutzauskunft " & strName


'Hinweisfenster auf lange Laufzeit
Select Case Meldung("Hinweis: die Erstellung der Tabellen für die Datenschutzauskunft kann einige Minuten in Anspruch nehmen. " & _
                   "Die Tabellen und das Anschreiben werden in folgenden Pfad abgelegt:" & vbCrLf & vbCrLf & TempVars("Benutzer_Speicherpfad").Value & vbCrLf & vbCrLf & _
                   "Soll die Datenschutzauskunft für " & strName & " jetzt erstellt werden?", vbYesNo + vbQuestion, "Rückfrage vor Erstellung der Datenschutzauskunft")
                   
       Case vbNo
            GoTo sprEnde
       
       End Select


'Den Mauszeiger umstellen
DoCmd.Hourglass True


'Jetzt die Datentabellen erstellen
Call Datenschutz_Person_Auskunft_Tabelle(1, intPers_ID, strAusgabepfad, "Personen", "Pers_ID")

Call Datenschutz_Person_Auskunft_Tabelle(2, intPers_ID, strAusgabepfad, "PersAdr", "PersAdr_ID")
Call Datenschutz_Person_Auskunft_Tabelle(3, intPers_ID, strAusgabepfad, "PersJUR", "PersJUR_ID")
Call Datenschutz_Person_Auskunft_Tabelle(4, intPers_ID, strAusgabepfad, "PersEmail", "PersEmail_ID")
Call Datenschutz_Person_Auskunft_Tabelle(5, intPers_ID, strAusgabepfad, "PersFZ", "PersFZ_ID")
Call Datenschutz_Person_Auskunft_Tabelle(6, intPers_ID, strAusgabepfad, "PersVER", "PersVER_ID")

Call Datenschutz_Person_Auskunft_Tabelle(8, intPers_ID, strAusgabepfad, "PersGmd", "PersGmd_ID")
Call Datenschutz_Person_Auskunft_Tabelle(9, intPers_ID, strAusgabepfad, "PersKto", "PersKto_ID")
Call Datenschutz_Person_Auskunft_Tabelle(10, intPers_ID, strAusgabepfad, "PersTel", "PersTel_ID")
Call Datenschutz_Person_Auskunft_Tabelle(11, intPers_ID, strAusgabepfad, "Qualifikationen", "QF_ID")
Call Datenschutz_Person_Auskunft_Tabelle(12, intPers_ID, strAusgabepfad, "Buchungen", "BU_ID")
Call Datenschutz_Person_Auskunft_Tabelle(13, intPers_ID, strAusgabepfad, "Führungszeugnisse", "FÜZ_ID")
Call Datenschutz_Person_Auskunft_Tabelle(14, intPers_ID, strAusgabepfad, "Logfile", "Log_ID")
Call Datenschutz_Person_Auskunft_Tabelle(15, intPers_ID, strAusgabepfad, "LogFüz", "LogFüz_ID")
Call Datenschutz_Person_Auskunft_Tabelle(16, intPers_ID, strAusgabepfad, "OrgVerknüpfung", "OrgVer_ID")
Call Datenschutz_Person_Auskunft_Tabelle(17, intPers_ID, strAusgabepfad, "Ressourcen", "Res_ID")

Call Datenschutz_Person_Auskunft_Tabelle(19, intPers_ID, strAusgabepfad, "Adressen", "Adr_ID")
Call Datenschutz_Person_Auskunft_Tabelle(20, intPers_ID, strAusgabepfad, "Jugendringe", "JUR_ID")
Call Datenschutz_Person_Auskunft_Tabelle(21, intPers_ID, strAusgabepfad, "Emailadressen", "Email_ID")
Call Datenschutz_Person_Auskunft_Tabelle(22, intPers_ID, strAusgabepfad, "EmailNL", "EmailNL_ID")
Call Datenschutz_Person_Auskunft_Tabelle(23, intPers_ID, strAusgabepfad, "Emailversand", "Versand_ID")
Call Datenschutz_Person_Auskunft_Tabelle(24, intPers_ID, strAusgabepfad, "Freizeiten", "FZ_ID")
Call Datenschutz_Person_Auskunft_Tabelle(25, intPers_ID, strAusgabepfad, "Gemeinden", "Gmd_ID")
Call Datenschutz_Person_Auskunft_Tabelle(26, intPers_ID, strAusgabepfad, "Verband", "VER_ID")
Call Datenschutz_Person_Auskunft_Tabelle(27, intPers_ID, strAusgabepfad, "Konten", "Kto_ID")
Call Datenschutz_Person_Auskunft_Tabelle(28, intPers_ID, strAusgabepfad, "LogPersFZ", "LogPersFZ_ID")
Call Datenschutz_Person_Auskunft_Tabelle(29, intPers_ID, strAusgabepfad, "Organisationen", "Org_ID")
Call Datenschutz_Person_Auskunft_Tabelle(30, intPers_ID, strAusgabepfad, "Rufnummern", "Tel_ID")
Call Datenschutz_Person_Auskunft_Tabelle(31, intPers_ID, strAusgabepfad, "KalVerknüpfung", "KalPers_ID")
Call Datenschutz_Person_Auskunft_Tabelle(32, intPers_ID, strAusgabepfad, "Kalender", "Kal_ID")


'Den Bericht als PDF erstellen
If Berichterstellung(308, 2, 2, intPers_ID, "Datenschutzauskunft", "Datenschutzauskunft", "") = False Then GoTo sprFehler

'Das Logfile schreiben
If Logfile_schreiben(intPers_ID, Null, Null, Null, Null, TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, 308, Null, _
   Null, Null, Null, "Vollständige Datenschutzauskunft aus Datenschutz-Menü heraus erstellt") = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Schreiben des Logeintrags zum Anschreiben zur Datenschutzauskunft", 3, True, False)
   End If

'Den Mauszeiger ausstellen
DoCmd.Hourglass False

'Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Die Tabellen der Datenschutzauskunft wurden erfolgreich erstellt.", 1, True, False)



sprEnde:

Datenschutz_Person_Auskunft = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Datenschutz_Person_Auskunft", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Datenschutz_Person_Auskunft_Tabelle
' Autor          : Stefan
' Datum          : 23.01.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Private Sub Datenschutz_Person_Auskunft_Tabelle(intAufrufart As Integer, intPers_ID As Long, strAusgabepfad As String, strTabelle As String, strID As String)

On Error GoTo sprFehler


If SPRecordsource("Prod_Aufruf_Datenschutzanfrage", "", intAufrufart, TempVars("Benutzer_ID").Value, intPers_ID) = "" Then Exit Sub

If DCount(strID, "ptProd_Aufruf_Datenschutzanfrage") = 0 Then Exit Sub

If Excelexport("ptProd_Aufruf_Datenschutzanfrage", strAusgabepfad & " - Tabelle " & strTabelle & ".xlsx", 0, True) = False Then GoTo sprFehler


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Datenschutz_Person_Auskunft_Tabelle", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Anmeldung_Hinweistext_löschen
' Autor           : Stefan
' Datum           : 19.07.2020
' Letzte Änderung : 19.07.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Anmeldung_Hinweistext_löschen(intPersFZ_ID As Long, bErfolgsmeldung As Boolean) As Boolean


On Error GoTo sprFehler


'Löscht den Hinweistext der Freizeitanmeldung - Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , Null, , , TempVars("Benutzer_ID").Value, 3) = 0 Then GoTo sprFehler

'(((Logfile-Eintrag Freizeitanmeldung)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Hinweistext gelöscht", 4, _
                    "Datenschutzprüfung nach Freizeitende", TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(5, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If


'Jetzt noch die Erfolgsmeldung ausgeben, falls gewünscht
If bErfolgsmeldung = True Then
   Call Erfolgsmeldung(2, "Der Hinweistext der Freizeitanmeldung " & intPersFZ_ID & " wurde erfolgreich gelöscht.", 0, True)
   End If



Anmeldung_Hinweistext_löschen = True


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Anmeldung_Hinweistext_löschen", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Anmeldung_Hinweistext_in_Logfile
' Autor           : Stefan
' Datum           : 20.07.2020
' Letzte Änderung : 20.07.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Anmeldung_Hinweistext_in_Logfile(intPersFZ_ID As Long, strHinweistext As String, bErfolgsmeldung As Boolean) As Boolean


On Error GoTo sprFehler


'Der vorherige Hinweistext wird in das Logfile geschrieben
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Hinweistext in Logfile geschrieben", 5, _
                    strHinweistext, TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 2, True, False)
   End If


'Löscht den Hinweistext der Freizeitanmeldung - Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , Null, , , TempVars("Benutzer_ID").Value, 3) = 0 Then GoTo sprFehler

   

'Jetzt noch die Erfolgsmeldung ausgeben, falls gewünscht
If bErfolgsmeldung = True Then
   Call Erfolgsmeldung(2, "Der Hinweistext der Freizeitanmeldung " & intPersFZ_ID & " wurde erfolgreich in das Logfile übertragen.", 0, True)
   End If
    
    

Anmeldung_Hinweistext_in_Logfile = True
    


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Anmeldung_Hinweistext_in_Logfile", 0, Err.Description)


End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Alle_Hinweistexte_löschen
' Autor           : Stefan
' Datum           : 20.07.2020
' Letzte Änderung : 20.07.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Alle_Hinweistexte_löschen()


On Error GoTo sprFehler

Dim rst As DAO.Recordset
Dim intAnzahl As Long



'Die zugehörige Datengrundlage laden
Set rst = SPRecordset("Prod_Aufruf_Datenschutz", 1, 2, SQLDatum(CDate(Format(Date, "yyyy-mm-dd")) - 90))


With rst
     
     If .EOF Then GoTo sprAusstieg

     .MoveFirst
     
     
     Do Until .EOF
               
        'Löscht den Hinweistext der Freizeitanmeldung - Code zuletzt geändert am: 14.10.2020 (durch: Stefan)
        If SPAktionsabfrage("Prod_Update_PersFZ", 1, .Fields("PersFZ_ID").Value, , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , , Null, , , TempVars("Benutzer_ID").Value, 3) = 0 Then GoTo sprFehler
        
        
        '(((Logfile-Eintrag Freizeitanmeldung)))
        If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, .Fields("PersFZ_ID").Value, "Hinweistext gelöscht", 4, _
                            "Datenschutzprüfung nach Freizeitende", TempVars("Benutzer_ID").Value, 1) = 0 Then
           Call Erfolgsmeldung(5, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
           End If
        
        
        intAnzahl = intAnzahl + 1
        
        .MoveNext
        Loop
     
     .Close
     End With
    
    
    
    
    
    
sprAusstieg:

Set rst = Nothing


If intAnzahl > 0 Then
    
   'Das Datenschutzmenü filtern
   If isloaded("Datenschutzmenü") = True Then
      Forms("Datenschutzmenü").Unterformular_Hinweistexte.Form.Filter = Forms("Datenschutzmenü").Unterformular_Hinweistexte.Form.Filter
      End If
   
   'Erfolgsmeldung ausgeben
   Call Erfolgsmeldung(2, "Alle Hinweistexte vergangener Freizeiten wurden erfolgreich gelöscht (Insgesamt bei: " & intAnzahl & " Anmeldungen.", 1, True)
    
   'Trägt die Durchführung der Datenlöschung noch in das System-Logfile ein
   If SPAktionsabfrage("Prod_Insert_LogSys", 1, 10, "Systemrelevante Datenlöschung", TempVars("VER_ID").Value, TempVars("Benutzer_ID").Value, Benutzername, "Es wurden alle Hinweistexte von vergangenen Freizeitanmeldungen gelöscht.") = 0 Then
      End If
    
   End If



On Error GoTo 0
Exit Sub


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenschutz_Modul", "Alle_Hinweistexte_löschen", 0, Err.Description)


End Sub