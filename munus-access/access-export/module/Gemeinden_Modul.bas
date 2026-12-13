Option Compare Database
Option Explicit

'Gemeindevariablen
Public strGemeindeLöschenID As String
Public strIDPersZurGemeinde As String
Public strIDGemeinde As String
Public strPrüfGemeindeID As String

Public intSucheGmd_ID As Variant
Public strSucheGmd_Name As Variant
Public strSucheGmd_Ort As Variant
Public strSucheGmd_Konfession As Variant
Public strSucheGmd_Erwachsenenverband As Variant
Public strSucheGmd_Bezirk As Variant

Public strSucheGmdHomepage As String
Public strSucheGmdZusatz As String

Public bGemeindeOhneMitglieder As Boolean

'Aufrufart einer Gemeinde - 0 = ansehen // 1 = ändern // 2 = neu erstellen
Public intGemeindeAufrufart As Integer

Public intGemeindeverknüpfungen As Integer
'
'
'





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Gemeindemenü
' Autor          : Stefan Bauer
' Datum          : 09.12.2014
' Beschreibung   : Ruft das Gemeindemenü auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Gemeindemenü(intGmd_ID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler

'Die Unterformulare lesen die Aufrufart beim Laden noch aus der globalen Variable,
'weil der Merker im Menü erst nach dem Öffnen gesetzt wird (siehe Aufrufart_Menü)
intGemeindeAufrufart = intAufrufart




'Fehler abfangen
If SPCount("Gmd_ID", "Gemeinden", "Gmd_ID=" & intGmd_ID) = 0 Or intGmd_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler! es wurde keine gültige ID der Gemeinde übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
   Aufruf_Gemeindemenü = True
   Exit Function
   End If


'Die Datengrundlage für die Unterformulare laden
If SPRecordsource("Prod_Aufruf_Gemeinde_Mitarbeiter", "", intGmd_ID, 0) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Gemeinde_Mitglieder", "", intGmd_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Gemeinde_Mitglieder_Eckdaten", "", intGmd_ID) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersAdr", "_Gmd", intGmd_ID, , 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersJUR", "_Gmd", intGmd_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_Gmd", intGmd_ID, , 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersKto", "_Gmd", intGmd_ID, , 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_Gmd", intGmd_ID, , 2) = "" Then GoTo sprFehler


'Datengrundlage für die Gemeindemitarbeiter erstellen
If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_36") = False Then
   If SPRecordsource("Prod_Aufruf_Katalogwerte", "_36", 1, 36) = "" Then GoTo sprFehler
   End If


'Falls der Benutzer Buchaltungsdaten sehen darf, dann diese jetzt laden
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = -1 Then
   If SPRecordsource("Prod_Aufruf_Gemeinde_Buchungen", "", 1, intGmd_ID, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
   End If


'Das Gemeindemenü versteckt öffnen
DoCmd.OpenForm "Gemeinde Menü", acNormal, , , acFormEdit, acHidden

'Die Aufrufart übergeben
Forms("Gemeinde Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Gemeinde Menü"), "Prod_Aufruf_Gemeinde", intGmd_ID) = False Then Exit Function


'Jetzt die Unterformulare einstellen
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Gemeinde Menü", "Gemeinde_Unterformular_Adressen", "Adresse Mehrfachtreffer", "ptProd_Aufruf_PersAdr_", False, intAufrufart, "PersAdr_inaktuell") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Gemeinde Menü", "Gemeinde_Unterformular_Email", "Email Mehrfachtreffer", "ptProd_Aufruf_PersEmail_", False, intAufrufart, "PersEmail_inaktuell") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Gemeinde Menü", "Gemeinde_Unterformular_Konto", "Konto Mehrfachtreffer", "ptProd_Aufruf_PersKto_", False, intAufrufart, "PersKto_inaktuell") = False Then Exit Function
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Gemeinde Menü", "Gemeinde_Unterformular_Telefon", "Rufnummer Mehrfachtreffer", "ptProd_Aufruf_PersTel_", False, intAufrufart, "PersTel_inaktuell") = False Then Exit Function

'Jetzt das Gemeindemenü anpassen
Forms("Gemeinde Menü").Gmd_Name.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Ort.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Konfession.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Erwachsenenverband.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Bezirk.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Brüdergemeinde.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Homepage.enabled = True
Forms("Gemeinde Menü").Gmd_Zusatz.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Name.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Ort.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Konfession.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Erwachsenenverband.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Bezirk.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Brüdergemeinde.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Homepage.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Gmd_Zusatz.Locked = Not CBool(intAufrufart)
Forms("Gemeinde Menü").Button_Abbrechen.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Button_Löschen.enabled = CBool(intAufrufart)
Forms("Gemeinde Menü").Button_Abbrechen.visible = CBool(intAufrufart)
Forms("Gemeinde Menü").Button_Löschen.visible = CBool(intAufrufart)

If intAufrufart = 0 Then
   Forms("Gemeinde Menü").Button_Übernehmen.Caption = "Schließen"
   Else
   Forms("Gemeinde Menü").Button_Übernehmen.Caption = "Übernehmen"
   End If



'Den Reiter Jugendring ausblenden, falls die Funktion deaktiviert wurde
If TempVars("DE_JUR_anzeigen").Value = 0 Then Forms("Gemeinde Menü").Gemeinde_Seite_JUR.visible = False

'Den Reiter für die Buchhaltung ausblenden, falls der Benutzer nicht das nötige Recht dazu hat
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = -1 Then
   Forms("Gemeinde Menü").Gemeinde_Unterformular_Buchhaltung.Form.Filter = "BUA_ID>0"
   Forms("Gemeinde Menü").Gemeinde_Unterformular_Buchhaltung.Form.FilterOn = True
   Forms("Gemeinde Menü").Gemeinde_Seite_Buchhaltung.visible = True
   Else
   Forms("Gemeinde Menü").Gemeinde_Seite_Buchhaltung.visible = False
   End If



'Jetzt das Formular anzeigen
Forms("Gemeinde Menü").visible = True



'Funktion erfolgreich durchlaufen
Aufruf_Gemeindemenü = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeinden_Modul", "Aufruf_Gemeindemenü", 0, Err.Description)


End Function


'---------------------------------------------------------------------------------------
' Prozedur        : Gemeinde_Suchen
' Autor           : Stefan Bauer
' Datum           : 09.12.2014
' Letzte Änderung : 17.02.2021
' Beschreibung    : Sucht eine Gemeinde und zeigt gefundene Treffer an
'---------------------------------------------------------------------------------------
'
Public Function Gemeinde_Suchen(varZielformular As Variant, strEinfachtreffer As Variant, strMehrfachtreffer As String, _
                                intAufrufart As Integer, intErfolgsmeldung As Integer, _
                                Optional intGmd_ID As Variant, _
                                Optional strGmd_Name As Variant, _
                                Optional strGmd_Ort As Variant, _
                                Optional strGmd_Konfession As Variant, _
                                Optional strGmd_Erwachsenenverband As Variant, _
                                Optional strGmd_Bezirk As Variant, _
                                Optional bGmd_inkl_inaktuelle As Variant) As Boolean


Dim rst As DAO.Recordset


On Error GoTo sprFehler


'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intGmd_ID) And IsNull(strGmd_Name) And IsNull(strGmd_Ort) And IsNull(strGmd_Konfession) And IsNull(strGmd_Erwachsenenverband) And IsNull(strGmd_Bezirk) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein Suchkriterium ausgewählt sein!", 1, True, False)
   GoTo sprAusstieg
   End If





'Jetzt die Suchabfrage starten - letzte Änderung: 17.02.2021
If SPRecordsource("Prod_Suche_Gemeinden", "_" & CStr(intErfolgsmeldung), intGmd_ID, strGmd_Name, strGmd_Ort, strGmd_Konfession, _
                   strGmd_Erwachsenenverband, strGmd_Bezirk, bGmd_inkl_inaktuelle, TempVars("Benutzer_ID").Value, intAufrufart) = "" Then GoTo sprFehler

'Suchergebnis abrufen
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Gemeinden" & "_" & CStr(intErfolgsmeldung), dbOpenDynaset)


With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If rst.EOF Then
        
        Select Case intErfolgsmeldung
               
               Case Is = 46
                    Call Erfolgsmeldung(intErfolgsmeldung, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
               
               Case Is = 211
                    Call Erfolgsmeldung(24, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
                    Forms("Hauptmenü").Hauptmenü_Seite_Gemeinden.SetFocus
                    Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = False
        
               End Select
        
        
        'Es wurden Treffer gefunden - auswerten
        Else
     
        .MoveLast
        .MoveFirst
     
        'Die Treffer auswerten
        Select Case .RecordCount

               'Es wurden über 100 Treffer gefunden - aussteigen
               Case Is > 100

                    Select Case intErfolgsmeldung
                                   
                           Case Is = 46
                                Call Erfolgsmeldung(intErfolgsmeldung, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
               
                           Case Is = 211
                                Call Erfolgsmeldung(24, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
                           
                           End Select
            
               'Es wurden mehrere Treffer gefunden
               Case Is > 1
                    
                    If intErfolgsmeldung = 211 Then
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                       End If

                    'Zielformular einstellen
                    varZielformular.SourceObject = strMehrfachtreffer
                    If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                 
                    If .Fields("Alternativtreffer").Value = 0 Then
                       Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere Gemeinden gefunden. Bitte wählen Sie die zutreffende mit 'übernehmen' aus der Liste aus.", 0, True, False)
                       Else
                       Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Gemeinde gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 1, True, False)
                       End If
            
               Case Is = 1
                    
                    'Keine Alternativtreffer
                    If .Fields("Alternativtreffer").Value = 0 Then
                       
                       'Das Gemeinde-Menü soll aufgerufen werden
                       If strEinfachtreffer = "Gemeinde Menü" Then
                          
                          Gemeinde_Suchen = Aufruf_Gemeindemenü(rst.Fields("Gmd_ID").Value, intAufrufart)
                          
                          If .Fields("Gmd_ID_neu").Value > 0 Then
                             Call Erfolgsmeldung(8, "Die Gemeinde wurde nicht gefunden und daher neu angelegt", 1, True, False)
                             Else
                             Call Erfolgsmeldung(8, "Mit den Suchkriterien wurde eine Gemeinde gefunden und direkt aufgerufen", 0, False, False)
                             End If
                          
                          
                          Else
                          
                          varZielformular.SourceObject = strMehrfachtreffer
                          If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                          Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden eine Gemeinde gefunden. Falls es sich um die zutreffende handelt, wählen Sie diese mit 'übernehmen' aus der Liste aus.", 0, True, False)
                          
                          End If
                       
                       
                       'Es handelt sich um einen Alternativtreffer
                       Else
                       
                       If intErfolgsmeldung = 211 Then
                          Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                          Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                          Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                          End If
                       
                       'Zielformular einstellen
                       varZielformular.SourceObject = strMehrfachtreffer
                       If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                       
                       Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde genau ein Alternativtreffer gefunden - falls es sich nicht um die gesuchte Gemeinde " & _
                                           "handelt, bitte auf 'Neu' klicken, um eine neue Gemeinde zu erstellen!", 1, True, False)
                       
                       End If
 
               End Select
               
        End If
     
     End With




sprAusstieg:


Set rst = Nothing

Gemeinde_Suchen = True


On Error GoTo 0
Exit Function


sprFehler:

Gemeinde_Suchen = False

Call Fehler("Gemeinden_Modul", "Gemeinde_Suchen", 0, Err.Description)

End Function









Function Funktionen_Gemeindeverknüpfung_Hash_hinzufügen(intPersGmd As Integer) As Boolean

Dim conn As ADODB.Connection
Dim rst As ADODB.Recordset

On Error GoTo sprFehler

Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset



'Datensätze öffnen, die noch keinen Hash haben
With rst

     .Open "Select * FROM [PersGmd] WHERE PersGmd_ID=" & intPersGmd, conn, adOpenKeyset, adLockOptimistic
     .MoveFirst

     'Den Recordset durchlaufen und alle Datensätze ergänzen
     Do Until .EOF
   
        .Fields("PersGmd_Link_ZC").Value = Zufallscode(40)
   
        Debug.Print "Person mit ID " & .Fields("Pers_ID").Value & " Zugangscode berechnet: " & .Fields("PersGmd_Link_ZC").Value
        .Update
        .MoveNext
        Loop

     'Schließen und Variablen zurücksetzen
     .Close
     
     End With



Set rst = Nothing
Set conn = Nothing


Funktionen_Gemeindeverknüpfung_Hash_hinzufügen = True


Exit Function



sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Gemeinden_Modul", "Funktionen_Gemeindeverknüpfung_Hash_hinzufügen")
Debug.Print Err.Number & vbTab & Err.Description

Funktionen_Gemeindeverknüpfung_Hash_hinzufügen = False

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Alle_Gemeindelisten_ausgeben
' Autor          : Stefan
' Datum          : 21.04.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Alle_Gemeindelisten_ausgeben(intBericht As Integer, intAusgabeart As Integer, strDateiname As String, strÜberschrift As String)

On Error GoTo sprFehler


Dim rst As DAO.Recordset
Dim i As Integer


'Die Liste mit allen Gemeinden laden
Set rst = SPRecordset("Prod_Suche_Gemeinden", 1, Null, "*")


With rst

     .MoveFirst

     Do Until .EOF
        If Berichterstellung(intBericht, intAusgabeart, 0, .Fields("Gmd_ID").Value, strDateiname, strÜberschrift, "Pers_Nachname, Pers_Vorname") = False Then Exit Sub
        
        'Sonderbehandlung für Vorschau
        If intAusgabeart = 0 Then
           Call Erfolgsmeldung(2, "Eine Gemeindeliste wurde als Muster in der Vorschau geöffnet.", 0, True, False)
           Exit Sub
           End If
                
                
        i = i + 1
        .MoveNext
        Loop
        
     .Close
     
     End With


Call Erfolgsmeldung(2, "Insgesamt wurden " & i & " Gemeindelisten (" & strÜberschrift & ") erfolgreich ausgegeben", 0, True, False)


Set rst = Nothing



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Gemeinden_Modul", "Alle_Gemeindelisten_ausgeben", 0, Err.Description)


End Sub