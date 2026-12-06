
Option Compare Database
Option Explicit



Public intSuchePers_ID As Variant
Public strSuchePers_Vorname As Variant
Public strSuchePers_Nachname As Variant
Public dSuchePers_Geburtsdatum As Variant
Public intSuchePers_Geschlecht As Variant

'Aufrufart einer Person - 0 = ansehen // 1 = ändern // 2 = neu erstellen
Public intPersonAufrufart As Integer




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Personenmenü
' Autor          : Stefan
' Datum          : 17.05.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Personenmenü(intPers_ID As Long, intAufrufart As Integer) As Boolean


On Error GoTo sprFehler

'Die Unterformulare lesen die Aufrufart beim Laden noch aus der globalen Variable,
'weil der Merker im Menü erst nach dem Öffnen gesetzt wird (siehe Aufrufart_Menü)
intPersonAufrufart = intAufrufart

'Fehler abfangen
If SPCount("Pers_ID", "Personen", "Pers_ID=" & intPers_ID) = 0 Or intPers_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler! es wurde keine gültige ID der Person übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
   Aufruf_Personenmenü = True
   Exit Function
   End If


'Gelöschte oder gesperrte Personen abfangen
If SPCount("Pers_ID", "Personen", "Pers_ID=" & intPers_ID & " AND Pers_Status < 100") = 0 Then
   Call Erfolgsmeldung(2, "Die Person wurde bereits aus Datenschutzgründen gelöscht oder für die Bearbeitung gesperrt", 1, True, False)
   Aufruf_Personenmenü = True
   Exit Function
   End If



'Das ggf. bereits noch geladene Personenmenü schließen
If isloaded("Person Menü") = True Then
   DoCmd.Close acForm, "Person Menü", acSaveYes
   End If


'Die Datensätze zur Person laden
If SPRecordsource("Prod_Aufruf_PersAdr", "_Pers", intPers_ID, , 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_Pers", intPers_ID, , 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersFZ", "", intPers_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersGmd", "", intPers_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersVER", "_VER", intPers_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersKto", "_Pers", intPers_ID, , 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersQF", "", intPers_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersPers", "_Pers", intPers_ID, , 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_Pers", intPers_ID, , 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Suche_Kalendereinträge", "_Pers", 1, Null, Null, Null, Null, Null, Null, intPers_ID) = "" Then GoTo sprFehler


If TempVars("DE_JUR_anzeigen").Value = -1 Then
   If SPRecordsource("Prod_Aufruf_PersJUR", "_Pers", intPers_ID, 1) = "" Then GoTo sprFehler
   End If


If TempVars("Benutzer_Führungszeugnis_sehen").Value = -1 Then
   If SPRecordsource("Prod_Aufruf_PersFÜZ", "", intPers_ID) = "" Then GoTo sprFehler
   End If

If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = -1 Then
   If SPRecordsource("Prod_Aufruf_Person_Buchungen", "", intPers_ID, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
   If SPRecordsource("Prod_Aufruf_Person_Buchungen_Summe", "", intPers_ID) = "" Then GoTo sprFehler
   End If


'Das Personenmenü versteckt öffnen
DoCmd.OpenForm "Person Menü", acNormal, , , acFormEdit, acHidden

'Die Aufrufart übergeben
Forms("Person Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Person Menü"), "Prod_Aufruf_Person", intPers_ID, 1) = False Then Exit Function

'Jetzt die Unterformulare einstellen
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Person Menü", "Person_Unterformular_Adressen", "Adresse Mehrfachtreffer", "ptProd_Aufruf_PersAdr_", False, intAufrufart, "PersAdr_inaktuell", vbNullString, "Aktuellste_Adresse DESC, Adr_Straße, Adr_Ort") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Person Menü", "Person_Unterformular_Beziehung", "PersPers Mehrfachtreffer", "ptProd_Aufruf_PersPers_", False, intAufrufart, "PersPers_inaktuell") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Person Menü", "Person_Unterformular_Email", "Email Mehrfachtreffer", "ptProd_Aufruf_PersEmail_", False, intAufrufart, "PersEmail_inaktuell", vbNullString, "Aktuellste_Adresse DESC, Email_Adresse") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Person Menü", "Person_Unterformular_Konto", "Konto Mehrfachtreffer", "ptProd_Aufruf_PersKto_", False, intAufrufart, "PersKto_inaktuell") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Person Menü", "Person_Unterformular_Telefon", "Rufnummer Mehrfachtreffer", "ptProd_Aufruf_PersTel_", False, intAufrufart, "PersTel_inaktuell") = False Then Exit Function


'Im Lesemodus die Eingabefelder sperren
Select Case intAufrufart

       Case Is = 0
            If Formular_Felder_sperren(Forms("Person Menü")) = False Then GoTo sprFehler
       
       End Select



'Jetzt die Voreinstellungen des Formulars anwenden
Call Personenmenü_Voreinstellungen(intAufrufart, intPers_ID)


'Jetzt das Formular anzeigen
Forms("Person Menü").visible = True



Aufruf_Personenmenü = True

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Personen_Modul", "Aufruf_Personenmenü")
   End If
Aufruf_Personenmenü = False

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Personenliste_via_Email
' Autor          : Stefan
' Datum          : 21.01.2015
' Beschreibung   : Schickt einer Person eine Ausgabe / einen Bericht zu
'---------------------------------------------------------------------------------------
'
Sub Personenliste_via_Email(intBericht As Integer, intAusgabeart As Integer, intErfolgsmeldung As Integer, intID As Long, _
                            strAnlage As String, Optional strBetreff As String = vbNullString)

On Error GoTo sprFehler


Dim bMailAnzeigen As Boolean
Dim bMailSenden As Boolean


Dim rst As DAO.Recordset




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



'Mailtext holen
Set rst = SPRecordset("Prod_Aufruf_Mailtext", 1, intID, intBericht, strBetreff, "", "", "", strAnlage, TempVars("Benutzer_ID").Value)


With rst

     'Auf Treffer prüfen
     If .EOF Then GoTo sprFehler
     
     'Prüfen, ob ein Empfänger vorhanden ist
     If isEmail(.Fields("Empfänger").Value) = False Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Empfänger hat keine gültige E-Mailadresse: " & CNullString(.Fields("Empfänger").Value), 2, True, False, vbExclamation, "Fehlende E-Mailadresse")
        GoTo sprFehlerOhneMeldung
        End If


     'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Mailtext").Value) Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
        GoTo sprFehlerOhneMeldung
        End If


     'Jetzt das Mail versenden - zuletzt überprüft am: 04.03.2020
     If Funktion_Mailversand(.Fields("Empfänger").Value, .Fields("EmpfängerCC").Value, vbNullString, .Fields("Betreff").Value, _
                             .Fields("Mailtext").Value, bMailAnzeigen, bMailSenden, intErfolgsmeldung, .Fields("Bestätigungsart").Value) = False Then
        GoTo sprFehlerOhneMeldung
        Else
        
        
        'Entsprechend der Ausgabeart Logeintrag einstellen
        Select Case intAusgabeart
               
               'Standardausgaben
               Case 5 To 8
                    If SPAktionsabfrage("Prod_Insert_Emailversand", 1, .Fields("Email_ID").Value, .Fields("Betreff").Value, intBericht, TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
  
               'Mit Anzeige der E-Mail
               Case Is = 9
                    If SPAktionsabfrage("Prod_Insert_Emailversand", 1, .Fields("Email_ID").Value, .Fields("Betreff").Value & " (Anzeige und manueller Versand)", intBericht, TempVars("Benutzer_ID").Value) = 0 Then GoTo sprFehler
               
               End Select
        
        End If

     End With
     

sprFehlerOhneMeldung:


Set rst = Nothing


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing


Call Fehler("Personen_Modul", "Personenliste_via_Email", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Person_suchen
' Autor          : Stefan Bauer
' Datum          : 19.05.2018
' Beschreibung   : Führt die Suchfunktion nach einer Person aus
'---------------------------------------------------------------------------------------
'
Public Function Person_Suchen(varZielformular As Variant, _
                              strEinfachtreffer As Variant, _
                              strMehrfachtreffer As String, _
                              intAufrufart As Integer, _
                              Optional intPers_ID As Variant, _
                              Optional strPerson_Vorname As Variant, _
                              Optional strPerson_Nachname As Variant, _
                              Optional dPers_Geburtsdatum As Variant, _
                              Optional intPers_Geschlecht As Variant) As Integer


On Error GoTo sprFehler


Dim rst As DAO.Recordset



'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intPers_ID) And IsNull(strPerson_Vorname) And IsNull(strPerson_Nachname) And _
   IsNull(dPers_Geburtsdatum) And IsNull(intPers_Geschlecht) Then
   Call Erfolgsmeldung(2, "Es muss mindestens ein Suchkriterium ausgewählt sein!", 1, True, False)
   GoTo sprAusstieg
   End If


'Datum bereinigen
If IsDate(dPers_Geburtsdatum) = True Then
   dPers_Geburtsdatum = Format(dPers_Geburtsdatum, "yyyy-mm-dd")
   End If



'Suchfunktion ausführen
If SPRecordsource("Prod_Suche_Personen", "", intPers_ID, strPerson_Vorname, strPerson_Nachname, dPers_Geburtsdatum, intPers_Geschlecht, _
                  Null, TempVars("Benutzer_ID").Value, intAufrufart) = "" Then GoTo sprFehler


'Jetzt den Recordset laden
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Personen", dbOpenDynaset)


With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If rst.EOF Then
         
        Call Erfolgsmeldung(2, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
         
        'Es wurden Treffer gefunden - auswerten
        Else
     
        .MoveLast
        .MoveFirst
     
        'Die Treffer auswerten
        Select Case .RecordCount
                 
               'Es wurden über 100 Treffer gefunden - aussteigen
               Case Is > 100
                    Call Erfolgsmeldung(2, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
               
               'Es wurden mehrere Treffer gefunden
               Case Is > 1
                      
                    'Trefferformulare vorbereiten
                    Select Case varZielformular.Name
                           
                           'Treffer im Hauptmenü
                           Case Is = "Hauptmenü_Unterformular_Suchtreffer"
                                Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                                Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                                Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                           
                           'Treffer im Importmenü
                           Case Is = "Datenimport_Unterformular_Person"
                                Call Datenimport_Importmenü_einstellen(True, True, False, True, False, False, False, False, False, False, True, True, True, False, True, False, True)
                                Forms("Import Menü").Datenimport_Seite_Person.SetFocus
                           
                           End Select
                       
            
                    'Zielformular einstellen
                    varZielformular.SourceObject = strMehrfachtreffer
                    If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                 
                    If .Fields("Alternativtreffer").Value = 0 Then
                       Call Erfolgsmeldung(2, "Es wurden mehrere Personen gefunden. Bitte wählen Sie die zutreffende Person mit 'übernehmen' aus der Liste aus.", 0, True, False)
                       Else
                       Call Erfolgsmeldung(2, "Mit den ausgewählten Suchkriterien wurde keine Person gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 1, True, False)
                       End If
            
            
            
               Case Is = 1
                    
                    'Keine Alternativtreffer
                    If .Fields("Alternativtreffer").Value = 0 Then
                       
                       'Verhalten je nach Zielformular
                       Select Case strEinfachtreffer
                       
                              'Das Personenmenü soll aufgerufen werden
                              Case Is = "Person Menü"
                          
                                   If .Fields("Pers_ID_neu").Value > 0 Then
                                      Person_Suchen = Aufruf_Personenmenü(rst.Fields("Pers_ID").Value, 1)
                                      Call Erfolgsmeldung(2, "Die Person wurde nicht gefunden und daher neu angelegt", 1, True, False)
                                      Else
                                      Person_Suchen = Aufruf_Personenmenü(rst.Fields("Pers_ID").Value, intAufrufart)
                                      Call Erfolgsmeldung(2, "Mit den Suchkriterien wurde eine Person gefunden und direkt aufgerufen", 0, False, False)
                                      End If
                          
                              'Verhalten bei der Import-Abarbeitung
                              Case Is = "Import Menü"
                                   Forms("Import Menü").Pers_ID.Value = .Fields("Pers_ID").Value
                                   Call Datenimport_Farbe_Person_einstellen(6750105)
                                   If Funktion_Datenimport_Importmenü(Forms("Import Menü").XML_ID.Value) = False Then Exit Function
                                   GoTo sprEndeDatenimport
                              
                              Case Else
                                   varZielformular.SourceObject = strMehrfachtreffer
                                   If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                                   Call Erfolgsmeldung(2, "Es wurden eine Person gefunden. Falls es sich um die zutreffende Person handelt, wählen Sie diese mit 'übernehmen' aus der Liste aus.", 0, True, False)
                          
                              End Select
                       
                       
                       'Es handelt sich um einen einzelnen Alternativtreffer
                       Else
                       
                       'Trefferformulare vorbereiten
                       Select Case varZielformular.Name
                           
                              'Treffer im Hauptmenü
                              Case Is = "Hauptmenü_Unterformular_Suchtreffer"
                                   Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                                   Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                                   Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                              
                              
                              'Treffer im Importmenü
                              Case Is = "Datenimport_Unterformular_Person"
                                   Call Datenimport_Importmenü_einstellen(True, True, False, True, False, False, False, False, False, False, True, True, True, False, True, False, True)
                                   Forms("Import Menü").Datenimport_Seite_Person.SetFocus
                           
                              End Select
                       
                       
                       'Zielformular einstellen
                       varZielformular.SourceObject = strMehrfachtreffer
                       If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                       
                       Call Erfolgsmeldung(2, "Es wurde genau ein Alternativtreffer gefunden - falls es sich nicht um die gesuchte Person " & _
                                           "handelt, bitte auf 'Neu' klicken um eine neue Person zu erstellen!", 1, True, False)
                       
                       End If
 
               End Select
               
        End If
     
     .Close
     
     End With
   
   
   
sprAusstieg:

Set rst = Nothing

Person_Suchen = 2



On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprEndeDatenimport:

rst.Close
Set rst = Nothing

Person_Suchen = 3


Exit Function

sprFehler:


Person_Suchen = 0

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Personen_Modul", "Person_Suchen", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Personenmenü_Plausibilitätsprüfung
' Autor          : Stefan
' Datum          : 27.03.2019
' Beschreibung   : Prüft vor der Datenspeicherung, ob die Angaben im Personenmenü plausibel sind
'---------------------------------------------------------------------------------------
'
Function Personenmenü_Plausibilitätsprüfung() As Boolean
On Error GoTo sprFehler



'Zuerst prüfen, ob das Personenmenü überhaupt geöffnet ist
If isloaded("Person Menü") = False Then Exit Function



'Prüfen, ob eine Freizeitsperre, aber kein Hinweistext eingetragen ist
If Forms("Person Menü").Pers_Freizeitsperre.Value = True Then
   If Forms("Person Menü").Pers_Hinweistext.Value = "" Or IsNull(Forms("Person Menü").Pers_Hinweistext.Value) = True Then
      Call Erfolgsmeldung(2, "Sie haben die Freizeitsperre der Person eingeschalten, aber im Hinweistext keine Begründung eingetagen", 2, True, False)
      Exit Function
      End If
   End If

'Prüfen, ob ein Geschlecht ausgewählt wurde - sonst warnen und aussteigen
If IsNull(Forms("Person Menü").Pers_Geschlecht.Value) Or Forms("Person Menü").Pers_Geschlecht.Value = "" Then
   Call Erfolgsmeldung(2, "Sie müssen ein Geschlecht für die Person auswählen (falls nicht ermittelbar >>unbekannt<<)", 2, True, False)
   Exit Function
   End If

'Prüfen, ob ein Name oder Vorname eingetragen wurde - sonst warnen und aussteigen
If (IsNull(Forms("Person Menü").Pers_Vorname.Value) Or Forms("Person Menü").Pers_Vorname.Value = "") And (IsNull(Forms("Person Menü").Pers_Nachname.Value) Or Forms("Person Menü").Pers_Nachname.Value = "") Then
   Call Erfolgsmeldung(2, "Sie müssen zumindest einen Vornamen oder Nachnamen für die Person eintragen", 2, True, False)
   Exit Function
   End If
   
'Prüfen, ob die maximale Zeichenzahl überschritten wurde
If Len(Forms("Person Menü").Pers_Hinweistext.Value) > 500 Then
   Call Erfolgsmeldung(2, "Die Länge des Hinweisfeldes ist auf 500 Zeichen beschränkt. Diese wurden überschritten!", 2, True, False)
   Exit Function
   End If



Personenmenü_Plausibilitätsprüfung = True

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Personenmenü_Plausibilitätsprüfung = False
Call Fehler("Personen_Modul", "Personenmenü_Plausibilitätsprüfung")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Person_aktualisieren
' Autor          : Stefan
' Datum          : 10.04.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Person_aktualisieren(oFormular As Form) As Boolean

On Error GoTo sprFehler


'*** Falls etwas geändert wurde, die Änderungen zurückschreiben ***
If oFormular.Datenänderung.Value = True Then
   
   'Code zuletzt geändert am: 24.10.2018
   If SPAktionsabfrage("Prod_Update_Person", 1, oFormular.Pers_ID.Value, 1, CNullString(oFormular.Pers_Nachname.Value), CNullString(oFormular.Pers_Geburtsname.Value), CNullString(oFormular.Pers_Vorname.Value), _
                       CNullString(oFormular.Pers_Vorname_Weitere.Value), CNullString(oFormular.Pers_Nickname.Value), SQLDatum(oFormular.Pers_Geburtsdatum.Value), CNullString(oFormular.Pers_Geburtsort.Value), CNullLong(oFormular.Pers_Geburtsland.Value), _
                       CNullString(oFormular.Pers_Geschlecht.Value), CNullLong(oFormular.Pers_Religion.Value), CNullString(oFormular.Pers_Krankheiten.Value), CNullLong(oFormular.Pers_Profil.Value), _
                       CInt(oFormular.Pers_Freizeitsperre.Value), CInt(oFormular.Pers_Zwilling.Value), _
                       CNullString(oFormular.Pers_Hinweistext.Value), TempVars("Benutzer_ID").Value, 2, Null, _
                       CInt(Nz(oFormular.Pers_Geburtstag_Kalender.Value, 0))) = 0 Then
      Call Erfolgsmeldung(2, "Fehler beim Updaten der Person!", 3, True, False)
      Exit Function
      End If
   
   
   If Formular_zurücksetzen(oFormular) = False Then GoTo sprFehler

   'Terminlisten erneuern (Geburtstag "in Kalender" kann sich geändert haben)
   Call Kalenderlisten_aktualisieren
   
   End If



Person_aktualisieren = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Personen_Modul", "Person_aktualisieren", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Personenmenü_Änderungsprüfung
' Autor          : Stefan
' Datum          : 10.04.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Function Personenmenü_Änderungsprüfung() As Boolean

On Error GoTo sprFehler



If Forms("Person Menü").Person_Unterformular_Adressen.Form.Datenänderung.Value = True Then
   Call Erfolgsmeldung(2, "Im Reiter Adressen der Person wurde eine Adresse geändert aber noch nicht geschlossen!", 2, True, False)
   GoTo sprAbbruch
   End If

If Forms("Person Menü").Person_Unterformular_Email.Form.Datenänderung.Value = True Then
   Call Erfolgsmeldung(2, "Im Reiter E-Mail der Person wurde eine E-Mailadresse geändert aber noch nicht geschlossen!", 2, True, False)
   GoTo sprAbbruch
   End If

If Forms("Person Menü").Person_Unterformular_Konto.Form.Datenänderung.Value = True Then
   Call Erfolgsmeldung(2, "Im Reiter Konto der Person wurde ein Konto geändert aber noch nicht geschlossen!", 2, True, False)
   GoTo sprAbbruch
   End If

If Forms("Person Menü").Person_Unterformular_Telefon.Form.Datenänderung.Value = True Then
   Call Erfolgsmeldung(2, "Im Reiter Telefon der Person wurde eine Rufnummer geändert aber noch nicht geschlossen!", 2, True, False)
   GoTo sprAbbruch
   End If



Personenmenü_Änderungsprüfung = True

Exit Function

sprAbbruch:
Personenmenü_Änderungsprüfung = False

On Error GoTo 0
Exit Function

sprFehler:


Personenmenü_Änderungsprüfung = False

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Personen_Modul", "Personenmenü_Änderungsprüfung", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Pers_Name_zu_ID
' Autor          : Stefan Bauer
' Datum          : 14.08.2014
' Beschreibung   : Sucht den Namen zur ID einer Person
'---------------------------------------------------------------------------------------
'
Public Function Pers_Name_zu_ID(intPers_ID As Long) As String

Dim rst As DAO.Recordset
Dim strName As String

On Error GoTo sprFehler


'Vorname holen
Set rst = SPRecordset("Prod_Dlookup", 1, "Pers_Vorname", "dbo", "Personen", "Pers_ID=" & intPers_ID)

strName = CStr(rst.Fields(0))


If strName <> "" Then

   'Nachname holen
   Set rst = SPRecordset("Prod_Dlookup", 1, "Pers_Nachname", "dbo", "Personen", "Pers_ID=" & intPers_ID)

   strName = strName & " " & CStr(rst.Fields(0))
   
   End If


Pers_Name_zu_ID = Trim(strName)

Set rst = Nothing



On Error GoTo 0
Exit Function


sprFehler:

Call Fehler("Personen_Modul", "Pers_Name_zu_ID", 0, Err.Description)

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Prüfung_Personenstatus
' Autor          : Stefan
' Datum          : 01.02.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Prüfung_Personenstatus(intAufrufart As Integer, intPers_Status As Integer) As Integer
On Error GoTo sprFehler



Select Case intPers_Status

       Case Is = 1
            Prüfung_Personenstatus = 1
            
       Case Is = 300
            Prüfung_Personenstatus = -1
            
            If intAufrufart = 1 Then Call Erfolgsmeldung(2, "Die Person wurde bereits aus Datenschutzgründen gelöscht oder für die Bearbeitung gesperrt", 1, True, False)
               
            If intAufrufart = 2 Then Call Erfolgsmeldung(2, "Die Anmeldung eines anonymisierten Teilnehmers kann nicht aufgerufen werden!", 2, True, False)
               
            If intAufrufart = 3 Then Call Erfolgsmeldung(2, "Die Anmeldung eines anonymisierten Mitarbeiters kann nicht aufgerufen werden!", 2, True, False)
               
       End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Personen_Modul", "Prüfung_Personenstatus")

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Personenmenü_Voreinstellungen
' Autor           : Stefan
' Datum           : 31.07.2019
' Letzte Änderung : 31.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Personenmenü_Voreinstellungen(intAufrufart As Integer, intPers_ID As Long)

On Error GoTo sprFehler


Dim strFeldauswerter() As String
Dim i As Integer
Dim rst As DAO.Recordset



'Zur Sicherheit noch einmal den Ladezustand prüfen
If isloaded("Person Menü") = False Then Exit Sub


'Die Dropdownwerte setzen Profil / Geschlecht / Geburtsland / Religion
Forms("Person Menü").Pers_Profil_Klartext.Value = Forms("Person Menü").Pers_Profil.Value
Forms("Person Menü").Pers_Geschlecht_Klartext.Value = Forms("Person Menü").Pers_Geschlecht.Value
Forms("Person Menü").Pers_Geburtsland_Klartext.Value = Forms("Person Menü").Pers_Geburtsland.Value
Forms("Person Menü").Pers_Religion_Klartext.Value = Forms("Person Menü").Pers_Religion.Value



'Jetzt die Menüeinstellungen laden
Set rst = SPRecordset("Prod_Aufruf_Person_Menü", 1, intPers_ID, TempVars("Benutzer_ID").Value, intAufrufart)


With rst
     
     If .EOF Then
        Call Erfolgsmeldung(2, "Fehler beim Aufruf der Menüeinstellungen für das Personenmenü", 2, True, False)
        Exit Sub
        End If
       
       
     'Durchlaufschleife für die Felder
     For i = 0 To .Fields.count - 1
         
         Erase strFeldauswerter
         
         strFeldauswerter = Split(.Fields(i).Name, "#")
         
         If UBound(strFeldauswerter) = 0 Then
            
            
            'Auswertung von Datenfeldern ohne Zusatz
            Select Case .Fields(i).Name
                  
                   Case Is = "Aufrufart"
                        GoTo sprWeiter
                        
                   Case Is = "Button_Buchhaltung_Datenänderung"
                        If .Fields("Reiter_Buchhaltung#visible").Value = 0 Then GoTo sprWeiter
                        If CBool(.Fields(i).Value) = False Then Forms("Person Menü").Person_Unterformular_Buchhaltung.Form.Button_Jahr_ändern.SetFocus
                        Forms("Person Menü").Person_Unterformular_Buchhaltung.Form.Button_Ändern.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Unterformular_Buchhaltung.Form.Button_Löschen.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Unterformular_Buchhaltung.Form.Button_Neu.visible = CBool(.Fields(i).Value)
                        
                        
                        GoTo sprWeiter
                        
                        
                   Case Is = "Benutzer_Datenschutz"
                        Forms("Person Menü").Datenschutzauskunft_Bez.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Datenschutzauskunft_Excel_DE.visible = CBool(.Fields(i).Value)
                        GoTo sprWeiter
                        
                        
                   Case Is = "Benutzer_Führungszeugnis_sehen"
                        Forms("Person Menü").Person_Führungszeugnis_Vorschau.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Führungszeugnis_Drucken.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Führungszeugnis_PDF.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Führungszeugnis_Bez.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Beglaubigung_Vorschau.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Beglaubigung_Drucken.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Beglaubigung_PDF.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Beglaubigung_Bez.visible = CBool(.Fields(i).Value)
                        
                        GoTo sprWeiter
                        

                   Case Is = "Benutzer_Führungszeugnis_email"
                        Forms("Person Menü").Person_Führungszeugnis_Mail_PDF.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Person_Führungszeugnis_Mail_PDF_oV.visible = CBool(.Fields(i).Value)
                        GoTo sprWeiter
                        

                   Case Is = "Benutzer_Buchhaltungsdaten_sehen"
                        Forms("Person Menü").SQ_Vorschau.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").SQ_Drucken.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").SQ_PDF.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").SQ_Mail_PDF.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").SQ_Mail_PDF_oV.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").SQ_Bez.visible = CBool(.Fields(i).Value)
                        Forms("Person Menü").Jahr_SQ.visible = CBool(.Fields(i).Value)
                        If CBool(.Fields(i).Value) = True Then Forms("Person Menü").Jahr_SQ.Value = Format(Date, "yyyy")
                        GoTo sprWeiter
                        
                        
                   Case Else
                        Stop
                
                   End Select
        
         
            End If
         
         
         'Hier einzelne Reiter oder Buttons unsichtbar schalten oder deaktivieren
         Select Case strFeldauswerter(1)
         
                Case Is = "visible"
                     Forms("Person Menü").Controls(strFeldauswerter(0)).visible = CBool(.Fields(i).Value)
                     GoTo sprWeiter
                       
                Case Is = "enabled"
                     GoTo sprWeiter
                     
                Case Is = "caption"
                     Forms("Person Menü").Controls(strFeldauswerter(0)).Caption = CNullString(.Fields(i).Value)
                
                Case Else
                     GoTo sprWeiter
                
                End Select
         
         


sprWeiter:
         
         Next i
     
     
                         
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


   
Call Fehler("Personen_Modul", "Personenmenü_Voreinstellungen", 0, Err.Description)


End Sub