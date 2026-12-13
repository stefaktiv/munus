Option Compare Database
Option Explicit





Public Function FktTaste(ByVal strTaste As String) As Boolean
    
Dim strText As String
    

On Error GoTo sprFehler

If strTaste = "F12" Then
   strText = Eingabe("Barcode einlesen:", "Manuelle Eingabe eines Barcodes")
   
   If strText = vbNullString Then Exit Function
   
   Call Barcode_verarbeiten(strText)
   End If
    
    
    
FktTaste = True
    

On Error GoTo 0
Exit Function


sprFehler:

FktTaste = False

Call Fehler("Barcode_Modul", "FktTaste", 0, "")
    
End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Barcode_verarbeiten
' Autor          : Stefan
' Datum          : 27.07.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Barcode_verarbeiten(strBarcode As String)

Dim strBefehlscode As String
Dim strZiffernfolge As String

Dim intPersFZ_ID As Long
Dim intFZ_ID As Integer
Dim strFZ_Titel As String
Dim varFZ_Geschlecht As Variant
Dim strFZ_Ort As String


On Error GoTo sprFehler



'Den eingelesenen Barcode in Befehlscode und Ziffernfolge teilen
strBefehlscode = Mid$(strBarcode, 1, 3)
strZiffernfolge = Trim(Mid$(strBarcode, 4))

'Prüfen, ob die Ziffernfolge eine Zahl ist
If IsNumeric(strZiffernfolge) = False Then
   Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Ziffernfolge nach dem Befehlscode erwartet!", 2, True, False)
   Exit Sub
   End If



'Aufgrund des Befehlscode weitere Schritte starten
Select Case strBefehlscode
 
       'Person im Personenmenü öffnen - zuletzt geändert am: 02.08.2018
       Case Is = "PEO"
            If Aufruf_Personenmenü(CInt(strZiffernfolge), 1) = True Then Exit Sub
 
       'Freizeitanmeldung öffnen - zuletzt geändert am: 02.08.2018
       Case Is = "ANO"
            If Aufruf_Anmeldemenü(CInt(strZiffernfolge), 1) = True Then Exit Sub

       'Der Befehlscode zeigt an, dass die Elternbestätigung eingegangen ist - zuletzt geändert am: 02.08.2018
       Case Is = "ANE"
            
            'Jetzt die entsprechende Funktion aufrufen
            If SPCount("PersFZ_ID", "PersFZ", "PersFZ_ID=" & strZiffernfolge) > 0 Then
                  
               'Prüfen, ob die Anmeldung ggf. gerade geöffnet ist
               If isloaded("Anmeldung Menü") = True Then
                  If Forms("Anmeldung Menü").PersFZ_ID.Value = CInt(strZiffernfolge) Then
                     Forms("Anmeldung Menü").PersFZ_Elternbestätigung = True
                     Call Formular_Datenänderung(Forms("Anmeldung Menü"), "PersFZ_Elternbestätigung", 2)
                     Call Erfolgsmeldung(2, "Der Eingang der unterschriebenen Elternbestätigung wurde im Anmeldemenü eingetragen.", 0, True, False)
                     Exit Sub
                     End If
                  End If
                  
                  
               'Offensichtlich war die Anmeldung nicht geöffnet - dann per Befehl den Eingang der Unterschrift eintragen
               If SPLookup("PersFZ_Elternbestätigung", "PersFZ", "PersFZ_ID=" & strZiffernfolge) = False Then
                  If Barcode_Elternbestätigung(CInt(strZiffernfolge), 2) = False Then
                     Debug.Print "Fehler beim Eintrag der Elternbestätigung aufgrund eines Barcode-Aufrufs!"
                     End If
                     
                  Exit Sub
                  Else
                  Call Erfolgsmeldung(2, "Der Erhalt der unterschriebenen Elternbestätigung war bereits bei der Freizeitanmeldung eingetragen! " & _
                                         "Es waren keine Änderungen nötig!", 0, True, False)
                  Exit Sub
                  End If
                  
                  'Es handelt sich zwar um eine Zahl, für diese existiert aber keine Anmeldung
               Else
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Die ID der Freizeitanmeldung existiert nicht!", 2, True, False)
               Exit Sub
               End If
       
       
       'Der Befehlscode zeigt an, dass das Freizeitmenü geöffnet werden soll - zuletzt geändert am: 02.08.2018
       Case Is = "FZA"
            If Aufruf_Freizeitmenü(CInt(strZiffernfolge), 1) = True Then Exit Sub
       
       
       'Der Befehlscode zeigt an, dass eine neue Freizeitverknüpfung erstellt werden soll - zuletzt geändert am: 02.08.2018
       Case Is = "PFN"
            
            'Prüfen, ob es sich bei der Ziffernfolge um eine Nummer handelt
            If IsNumeric(strZiffernfolge) Then
            
               'Prüfen, ob das Personenmenü geöffnet ist - sonst aussteigen
               If isloaded("Person Menü") = False Then
                  Call Erfolgsmeldung(2, "Fehler! Bitte rufen Sie die Person auf, für die eine neue Freizeitanmeldung erstellt werden soll!", 2, True)
                  Exit Sub
                  End If
                      
                      
               'Prüfen, ob bereits eine Anmeldung zwischen der Person und der Freizeit besteht
               If SPCount("PersFZ_ID", "PersFZ", "Pers_ID=" & Forms("Person Menü").Pers_ID.Value & _
                         " AND FZ_ID=" & strZiffernfolge) > 0 Then
                  
                  Select Case Meldung("Die Person ist bereits auf der Freizeit angemeldet!" & vbCrLf & vbCrLf & _
                                     "Soll zur betreffenden Freizeitanmeldung gewechselt werden?", _
                                     vbQuestion + vbYesNo, "Freizeitanmeldung besteht bereits!")
                         Case vbYes
                              
                              intPersFZ_ID = SPLookup("PersFZ_ID", "PersFZ", "Pers_ID=" & Forms("Person Menü").Pers_ID.Value & _
                                                     " AND FZ_ID=" & strZiffernfolge)
                              
                              If Aufruf_Anmeldemenü(intPersFZ_ID, 1) = False Then
                                 Call Erfolgsmeldung(2, "Fehler beim Aufruf des Anmeldemenüs!", 2, True)
                                 End If
                                 
                              Exit Sub
                              
                         Case vbNo
                              Exit Sub
                              
                         End Select
                                     
                                     
                  'Die Person ist noch nicht auf der Freizeit angemeldet
                  Else
                  
                  'Notwendigen Eckdaten der Freizeit für die Rückfrage holen
                  intFZ_ID = CLng(strZiffernfolge)
                  strFZ_Titel = SPLookup("FZ_Titel", "Freizeiten", "FZ_ID=" & intFZ_ID)
                  strFZ_Ort = SPLookup("FZ_Ort", "Freizeiten", "FZ_ID=" & intFZ_ID)
                  varFZ_Geschlecht = SPLookup("FZ_Titel_Geschlecht", "Freizeiten", "FZ_ID=" & intFZ_ID)
                  
                  If varFZ_Geschlecht = "die" Then
                     varFZ_Geschlecht = "der"
                     Else
                     varFZ_Geschlecht = "dem"
                     End If
                  
                  'Rückfragen, ob tatsächlich die entsprechende Anmeldung erstellt werden soll, ggf. aussteigen
                  Select Case Meldung("Soll " & Forms("Person Menü").Pers_Vorname.Value & " " & _
                                     Forms("Person Menü").Pers_Nachname.Value & " wirklich auf " & varFZ_Geschlecht & " " & _
                                     strFZ_Titel & " in " & strFZ_Ort & " angemeldet werden?", vbQuestion + vbYesNo, _
                                     "Neue Freizeitanmeldung erstellen")
                         Case vbNo
                              Exit Sub
                              
                         End Select
                                     
                                     
                  'Jetzt die Freizeitanmeldung mit der zentralen Funktion erstellen
                  If Funktion_Freizeitanmeldung_erstellen(2, Forms("Person Menü").Pers_ID.Value, intFZ_ID, 100) = False Then GoTo sprFehler
                                                       
                  End If
                      
                      
                
               'Fehlermeldung, das die Ziffernfolge keine Zahl ist
               Else
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Ziffernfolge nach dem Befehlscode erwartet!", 2, True, True)
               Exit Sub
               End If
                
                        
       'Der Befehlscode zeigt an, dass der Freizeitpreis voll bezahlt wurde (mit Hinweisfenster)
       Case Is = "BEZ"
                           
            'Prüfen, ob es sich bei der Ziffernfolge um eine Nummer handelt
            If IsNumeric(strZiffernfolge) = False Then
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Die ID der Freizeitanmeldung existiert nicht!", 2, True, False)
               Else
               
               If Barcode_Bezahlung_eintragen(CInt(strZiffernfolge), True) = False Then
                  Call Erfolgsmeldung(2, "Fehler beim Eintragen der offenen Zahlung zur Anmeldung!", 2, True, False)
                  End If
               End If

               Exit Sub


       'Der Befehlscode zeigt an, dass der Freizeitpreis voll bezahlt wurde (ohne Hinweisfenster)
       Case Is = "BEO"
            
            'Prüfen, ob es sich bei der Ziffernfolge um eine Nummer handelt
            If IsNumeric(strZiffernfolge) = False Then
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Die ID der Freizeitanmeldung existiert nicht!", 2, True, False)
               Else
               
               If Barcode_Bezahlung_eintragen(CInt(strZiffernfolge), False) = False Then
                  Call Erfolgsmeldung(2, "Fehler beim Eintragen der offenen Zahlung zur Anmeldung!", 2, True, False)
                  End If
               End If

               Exit Sub
            
            
       'Der Befehlscode zeigt an, dass der Teilnehmer anwesend ist (mit Hinweisfenster)
       Case Is = "ANW"
            
            'Prüfen, ob es sich bei der Ziffernfolge um eine Nummer handelt
            If IsNumeric(strZiffernfolge) = False Then
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Die ID der Freizeitanmeldung existiert nicht!", 2, True, False)
               Else
                
               If Barcode_Status_anwesend(CInt(strZiffernfolge), True) = False Then
                  Call Erfolgsmeldung(2, "Fehler beim Eintragen der Anwesenheit der Person!", 2, True, False)
                  End If
                  
               End If
                             
             Exit Sub
            
            
       'Der Befehlscode zeigt an, dass der Teilnehmer anwesend ist (ohne Hinweisfenster)
       Case Is = "AWO"
            
            'Prüfen, ob es sich bei der Ziffernfolge um eine Nummer handelt
            If IsNumeric(strZiffernfolge) = False Then
               Call Erfolgsmeldung(2, "Der eingelesene Barcode ist fehlerhaft! Die ID der Freizeitanmeldung existiert nicht!", 2, True, False)
               Else
                
               If Barcode_Status_anwesend(CInt(strZiffernfolge), False) = False Then
                  Call Erfolgsmeldung(2, "Fehler beim Eintragen der Anwesenheit der Person!", 2, True, False)
                  End If
                  
               End If
                             
             Exit Sub
            
      
       
       Case Else
            Meldung "Der eingelesene Barcode konnte nicht verarbeitet werden!", vbExclamation
       
       End Select
       


On Error GoTo 0
Exit Sub


sprFehler:

Call Fehler("Barcode_Modul", "Barcode_verarbeiten", 0, Err.Description)

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Barcode_Elternbestätigung
' Autor          : Stefan
' Datum          : 27.07.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Private Function Barcode_Elternbestätigung(intPersFZ_ID As Long, intErfolgsmeldung As Integer) As Boolean

On Error GoTo sprFehler



If intPersFZ_ID = 0 Then GoTo sprAusstieg


'Die erledigte Elternbestätigung hier eintragen - zuletzt geändert am: 14.10.2020
If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , , , , , _
                                             , , -1, , , , , , , , , , , , , _
                                             , , , , , , , , TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler



'(((Logfile-Eintrag mit den Änderungen der Freizeitanmeldung erstellen)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Elternbestätigung eingetragen", 0, _
                    "Die Elternbestätigung wurde unterschrieben zurückgesandt - automatisch mit Barcode eingelesen", TempVars("Benutzer_ID").Value, 1) = False Then
   Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If




sprAusstieg:

Barcode_Elternbestätigung = True


'Hinweisfenster ausgeben, falls entsprechend eingestellt
Call Erfolgsmeldung(intErfolgsmeldung, "Letzte Aktion des Barcode-Scanners: die Elternunterschrift der Freizeitanmeldung Nr. " & _
                    intPersFZ_ID & " wurde als vorhanden eingetragen!", 1, True, False)
  


On Error GoTo 0
Exit Function

sprFehler:

Barcode_Elternbestätigung = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Barcode_Modul", "Barcode_Elternbestätigung", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Barcode_Bezahlung_eintragen
' Autor          : Stefan
' Datum          : 03.08.2018 - zuletzt geändert am: 23.05.2019
' Beschreibung   : Trägt die noch offene Restzahlung als bezahlt ein
'---------------------------------------------------------------------------------------
'
Private Function Barcode_Bezahlung_eintragen(intPersFZ_ID As Long, bHinweistext As Boolean) As Boolean


On Error GoTo sprFehler

Dim intBU_ID As Long
Dim rst As DAO.Recordset


On Error GoTo sprFehler


'Eckdaten bzgl. der Geldzahlungen holen
Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Bezahldaten", 1, intPersFZ_ID, 1)


'Jetzt feststellen, ob überhaupt noch ein Geldbetrag zu bezahlen ist
If rst.Fields("Offene_Restzahlung").Value = 0 Then
   If bHinweistext = True Then
      Call Erfolgsmeldung(2, "Der fällige Betrag ist laut Datenbankeintrag bereits vollständig bezahlt! " & _
                          "Es wurden daher keine Änderungen bei der Bezahlung eingetragen!", 1, True, False)
      End If
   GoTo sprEnde
   End If


'Zuerst die Buchung erstellen und ID übernehmen - zuletzt geändert am: 24.01.2020
intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, rst.Fields("FZ_ID").Value, intPersFZ_ID, rst.Fields("Pers_ID").Value, _
                            Null, Null, Null, Null, Null, 11, Null, Format(Date, "YYYYMMDD"), rst.Fields("Offene_Restzahlung").Value, _
                            "Teilnehmergebühren Geldeingang", "", "Automatisch eingetragen", TempVars("Benutzer_ID").Value, 1)

If intBU_ID = 0 Then
   If bHinweistext = True Then Call Erfolgsmeldung(2, "Fehler beim Erzeugen der Buchung!", 2, True, False)
   GoTo sprEnde
   End If

     
'(((Logfile-Eintrag Freizeitanmeldung)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Restzahlung eingetragen", 0, _
                    "Automatisch nach Aufruf des Barcodes wurde eingetragen: " & _
                    rst.Fields("Offene_Restzahlung").Value & " Euro", TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If
     
     
    
sprEnde:
    
Barcode_Bezahlung_eintragen = True

Set rst = Nothing

    


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Barcode_Modul", "Barcode_Bezahlung_eintragen", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Barcode_Status_anwesend
' Autor          : Stefan
' Datum          : 02.08.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Private Function Barcode_Status_anwesend(intPersFZ_ID As Long, bHinweisfenster As Boolean) As Boolean


On Error GoTo sprFehler

Dim rst As DAO.Recordset


'Prüfen, ob es die ID überhaupt gibt
If SPCount("PersFZ_ID", "PersFZ", "PersFZ_ID=" & intPersFZ_ID) = 0 Then
   Call Erfolgsmeldung(2, "Fehler! Mit der übergebenen ID " & intPersFZ_ID & " wurde keine Anmeldung gefunden!", 2, True, False)
   Barcode_Status_anwesend = True
   Exit Function
   End If


'Prüfen, ob der Teilnehmer oder Mitarbeiter bereits als anwesend markiert ist
If SPLookup("PersFZ_TN_anwesend", "PersFZ", "PersFZ_ID=" & intPersFZ_ID) <> 0 Then
   Call Erfolgsmeldung(2, "Die Anmeldung mit der ID " & intPersFZ_ID & " war bereits als 'anwesend' markiert!", 1, True, False)
   Barcode_Status_anwesend = True
   Exit Function
   End If


'Auf anwesend umschalten - zuletzt geändert am: 14.10.2020
If SPAktionsabfrage("Prod_Update_PersFZ", 1, intPersFZ_ID, , , , , , , , , , , , , , , , , , , , , , , , , , , , , _
                    , , , , , , , , , -1, TempVars("Benutzer_ID").Value, 1) = 0 Then GoTo sprFehler


'(((Logfile-Eintrag Freizeitanmeldung)))
If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Status der Anwesenheit des Teilnehmers geändert", 0, _
                    "Teilnehmer ist anwesend", TempVars("Benutzer_ID").Value, 1) = 0 Then
   Call Erfolgsmeldung(1, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
   End If


'Folgeaktionen für Hinweisfenster
If bHinweisfenster = True Then

   'Recordset mit den Eckdaten zur Anmeldung laden
   Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Eckdaten", 1, intPersFZ_ID)

   'Erfolgsmeldung ausgeben
   If Not rst.EOF Then Call Erfolgsmeldung(2, "Der Teilnehmer " & rst.Fields("Pers_Vorname").Value & " " & rst.Fields("Pers_Nachname").Value & " wurde auf 'anwesend' geschalten", 0, True, False)

   'Recordset wieder schließen
   rst.Close
   Set rst = Nothing
   
   End If

            
'Freizeitmenü aktualisieren
If isloaded("Freizeit Menü") = True Then
   Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter = Forms("Freizeit Menü").Freizeit_Unterformular_Teilnehmer.Form.Filter
   End If
      
      
Barcode_Status_anwesend = True


On Error GoTo 0
Exit Function

sprFehler:


Barcode_Status_anwesend = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Barcode_Modul", "Barcode_Status_anwesend", 0, Err.Description)


End Function