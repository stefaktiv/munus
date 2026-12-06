Option Compare Database
Option Explicit


'Jugendring-Variablen
Public strSucheJUR_Art As Variant
Public strSucheJUR_Ort As Variant
Public strSucheJUR_Bezirk As Variant
Public strSucheJURName As String
Public strSucheJURHomepage As String
Public strSucheJURZusatz As String

Public intJurAufrufart As Integer




'---------------------------------------------------------------------------------------
' Prozedur       : JUR_suchen
' Autor          : Stefan Bauer
' Datum          : 10.12.2014
' Beschreibung   : Sucht einen Jugendring
'---------------------------------------------------------------------------------------
'
Public Function JUR_suchen(varZielformular As Variant, strEinfachtreffer As Variant, strMehrfachtreffer As String, _
                           intAufrufart As Integer, intErfolgsmeldung As Integer, _
                           Optional strJUR_Art As Variant, _
                           Optional strJUR_Ort As Variant, _
                           Optional strJUR_Bezirk As Variant) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset



'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(strJUR_Art) And IsNull(strJUR_Ort) And IsNull(strJUR_Bezirk) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein Suchkriterium ausgewählt sein!", 1, True, False)
   GoTo sprAusstieg
   End If



'Jetzt die Suchabfrage starten
If SPRecordsource("Prod_Suche_JUR", "_" & CStr(intErfolgsmeldung), strJUR_Art, strJUR_Ort, strJUR_Bezirk, TempVars("Benutzer_ID").Value, intAufrufart) = "" Then GoTo sprFehler

'Suchergebnis abrufen
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_JUR" & "_" & CStr(intErfolgsmeldung), dbOpenDynaset)



With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If rst.EOF Then
        
        Select Case intErfolgsmeldung
               
               Case Is = 42, 82
                    Call Erfolgsmeldung(intErfolgsmeldung, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
               
               Case Is = 211
                    Call Erfolgsmeldung(22, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
                    Forms("Hauptmenü").Hauptmenü_Seite_JUR.SetFocus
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
                                   
                           Case Is = 42, 82
                                Call Erfolgsmeldung(intErfolgsmeldung, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
               
                           Case Is = 211
                                Call Erfolgsmeldung(22, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
                           
                           End Select
                    
                    
            
               'Es wurden mehrere Treffer gefunden
               Case Is > 1
                    
                    'Falls Hauptmenü, dann Trefferseite einblenden
                    If intErfolgsmeldung = 211 Then
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                       Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                       End If
                    
                    
                    'Zielformular einstellen
                    varZielformular.SourceObject = strMehrfachtreffer
                    If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                 
                    If .Fields("Alternativtreffer").Value = 0 Then
                       Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere Jugendring gefunden. Bitte wählen Sie den zutreffenden mit 'übernehmen' aus der Liste aus.", 0, True, False)
                       Else
                       Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde kein Jugendring gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 1, True, False)
                       End If
            
               Case Is = 1
                    
                    'Keine Alternativtreffer
                    If .Fields("Alternativtreffer").Value = 0 Then
                       
                       'Das Jugendring-Menü soll aufgerufen werden
                       If strEinfachtreffer = "Jugendring Menü" Then
                          
                          If intAufrufart > 0 Then intJurAufrufart = 1
                          
                          JUR_suchen = Aufruf_JUR_Menü(rst.Fields("JUR_ID").Value, intAufrufart)
                          
                          If .Fields("JUR_ID_neu").Value > 0 Then
                             Call Erfolgsmeldung(11, "Der Jugendring wurde nicht gefunden und daher neu angelegt", 1, True, False)
                             Else
                             Call Erfolgsmeldung(11, "Mit den Suchkriterien wurde ein Jugendring gefunden und direkt aufgerufen", 0, False, False)
                             End If
                          
                          
                          Else
                          
                          If intErfolgsmeldung = 211 Then
                             Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                             Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                             Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                             End If
                          
                          varZielformular.SourceObject = strMehrfachtreffer
                          If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                          Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden ein Jugendring gefunden. Falls es sich um den zutreffenden handelt, wählen Sie diese mit 'übernehmen' aus der Liste aus.", 0, True, False)
                          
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
                       
                       Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde genau ein Alternativtreffer gefunden - falls es sich nicht um den gesuchten Jugendring " & _
                                           "handelt, bitte auf 'Neu' klicken um einen neuen Jugendring zu erstellen!", 1, True, False)
                       
                       End If
 
               End Select
               
        End If
     
     End With




sprAusstieg:


Set rst = Nothing

JUR_suchen = True


On Error GoTo 0
Exit Function

sprFehler:

JUR_suchen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Jugendring_Modul", "JUR_suchen", 0, Err.Description)


End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_JUR_Menü
' Autor          : Stefan Bauer
' Datum          : 10.12.2014
' Beschreibung   : Ruft das Jugendring-Menü auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_JUR_Menü(intJUR_ID As Long, intAufrufart As Integer) As Boolean


On Error GoTo sprFehler

'Die Unterformulare lesen die Aufrufart beim Laden noch aus der globalen Variable,
'weil der Merker im Menü erst nach dem Öffnen gesetzt wird (siehe Aufrufart_Menü)
intJurAufrufart = intAufrufart

'Fehler abfangen
If intJUR_ID = 0 Then GoTo sprFehler


'Die Datengrundlage für die Unterformulare laden
If SPRecordsource("Prod_Aufruf_JUR_Mitarbeiter", "_HA", intJUR_ID, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_JUR_Mitarbeiter", "_VER", intJUR_ID, 2) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersAdr", "_JUR", intJUR_ID, , 4) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_JUR", intJUR_ID, , 4) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_JUR", intJUR_ID, , 4) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersJUR", "_JUR", intJUR_ID, 3) = "" Then GoTo sprFehler

'Die Katalogwerte für die Mitarbeiterart laden
If SPRecordsource("Prod_Aufruf_Katalogwerte", "_39", 1, 39) = "" Then GoTo sprFehler


'Das JUR_Menü versteckt öffnen
DoCmd.OpenForm "Jugendring Menü", acNormal, , , acFormEdit, acHidden

'Die Aufrufart übergeben
Forms("Jugendring Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Jugendring Menü"), "Prod_Aufruf_JUR", intJUR_ID) = False Then Exit Function

'Die Beschriftung der Unterformulare anpassen
If UFO_nach_Aufrufart("Jugendring Menü", "JUR_Unterformular_Adressen", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Jugendring Menü", "JUR_Unterformular_Email", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Jugendring Menü", "JUR_Unterformular_Telefon", intAufrufart) = False Then Exit Function


'Die Datengrundlage für die verknüpften Entitäten setzen
Forms("Jugendring Menü").JUR_Unterformular_Adressen.Form.RecordSource = "ptProd_Aufruf_PersAdr_JUR"
Forms("Jugendring Menü").JUR_Unterformular_Email.Form.RecordSource = "ptProd_Aufruf_PersEmail_JUR"
Forms("Jugendring Menü").JUR_Unterformular_Telefon.Form.RecordSource = "ptProd_Aufruf_PersTel_JUR"


'Voreinstellungen für Bezirks- und Landesjugendring
If Forms("Jugendring Menü").JUR_Art.Value = "Bezirksjugendring" Or Forms("Jugendring Menü").JUR_Art.Value = "Landesjugendring" Then Forms("Jugendring Menü").JUR_Ort.enabled = False
If Forms("Jugendring Menü").JUR_Art.Value = "Landesjugendring" Then Forms("Jugendring Menü").JUR_Bezirk.enabled = False


Select Case intAufrufart

       Case Is = 0
            If Formular_Felder_sperren(Forms("Jugendring Menü")) = False Then GoTo sprFehler
            If Formular_Buttons_sperren(Forms("Jugendring Menü")) = False Then GoTo sprFehler
            
       Case Is = 1
       
            'Bei Bezirks- und Landesjugendring Ort und Bezirk sperren
            If Forms("Jugendring Menü").JUR_Art.Value = "Bezirksjugendring" Then
               Forms("Jugendring Menü").JUR_Ort.Value = ""
               Forms("Jugendring Menü").JUR_Ort.enabled = False
               Forms("Jugendring Menü").JUR_Bezirk.enabled = True
               Else
      
               If Forms("Jugendring Menü").JUR_Art.Value = "Landesjugendring" Then
                  Forms("Jugendring Menü").JUR_Ort.enabled = False
                  Forms("Jugendring Menü").JUR_Bezirk.enabled = False
                  Forms("Jugendring Menü").JUR_Bezirk.Value = ""
                  Else
                  Forms("Jugendring Menü").JUR_Ort.enabled = True
                  Forms("Jugendring Menü").JUR_Bezirk.enabled = True
                  End If
               End If
       
       End Select
       


'Jetzt das Formular anzeigen
Forms("Jugendring Menü").visible = True



'Funktion erfolgreich durchlaufen
Aufruf_JUR_Menü = True



On Error GoTo 0
Exit Function


sprFehler:

Aufruf_JUR_Menü = False


Call Fehler("Jugendring_Modul", "Aufruf_JUR_Menü", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : PersJUR_Voreinstellungen
' Autor          : Stefan
' Datum          : 02.03.2015
' Beschreibung   : Voreinstellungen zwischen Person und Jugendring setzen
'---------------------------------------------------------------------------------------
'
Public Sub PersJUR_Voreinstellungen(objFormular As Variant, bWerteÄndern As Boolean)
On Error GoTo sprFehler



'Formularfelder für den Verband abschalten, falls es sich um einen Hauptamtlichen des Jugendrings handelt
If objFormular.PersJUR_Hauptamtlich.Value = True Then
   objFormular.PersJUR_Funktion.enabled = True
   objFormular.PersJUR_aktuell.enabled = False
   objFormular.PersJUR_Vertreter_seit.enabled = False
   objFormular.PersJUR_Vertreter_bis.enabled = False
   
   'Ggf. noch vorhandene Werte bereinigen
   If bWerteÄndern = True Then
      If objFormular.PersJUR_VER_Vertreter.Value = True Then objFormular.PersJUR_VER_Vertreter.Value = False
      If objFormular.PersJUR_aktuell.Value = True Then objFormular.PersJUR_aktuell.Value = False
      If objFormular.PersJUR_Vertreter_seit.Value <> vbNullString Then objFormular.PersJUR_Vertreter_seit.Value = vbNullString
      If objFormular.PersJUR_Vertreter_bis.Value <> vbNullString Then objFormular.PersJUR_Vertreter_bis.Value = vbNullString
      End If
   
   
   'Es handelt sich um keinen Hauptamtlichen des Jugendrings
   Else
   
   'Jugendring-Felder deaktivieren, Verbands-Felder aktivieren
   objFormular.PersJUR_Funktion.enabled = False
   objFormular.PersJUR_VER_Vertreter.enabled = True
   
   'Ggf noch vorhandene Werte bereinigen
   If bWerteÄndern = True Then
      If objFormular.PersJUR_Funktion.Value <> vbNullString Then objFormular.PersJUR_Funktion.Value = vbNullString
      End If
      
   End If
   
      
      
'Es handelt sich um einen Vertreter des Verbands - entsprechend Felder aktivieren
If objFormular.PersJUR_VER_Vertreter.Value = True Then
   objFormular.PersJUR_Vertreter_seit.enabled = True
   objFormular.PersJUR_aktuell.enabled = True
      
   'Es handelt sich jedoch um keinen aktuellen Vertreter des Verbands - entsprechend Felder aktiveren
   If objFormular.PersJUR_aktuell.Value = False Then
      objFormular.PersJUR_Vertreter_bis.enabled = True
      
      'Falls es sich um einen aktuellen Vertreter des Verbands handelt, Feld deaktivieren
      Else
      objFormular.PersJUR_Vertreter_bis.enabled = False
      
      'Ggf. noch vorhandene Werte löschen
      If bWerteÄndern = True And objFormular.PersJUR_Vertreter_bis.Value <> vbNullString Then
         objFormular.PersJUR_Vertreter_bis.Value = vbNullString
         End If
      End If
   
   
   'Felder deaktivieren
   Else
   objFormular.PersJUR_aktuell.enabled = False
   objFormular.PersJUR_Vertreter_seit.enabled = False
   objFormular.PersJUR_Vertreter_bis.enabled = False
   
   'Ggf. Werte ändern
   If bWerteÄndern = True Then
      If objFormular.PersJUR_aktuell.Value = True Then objFormular.PersJUR_aktuell.Value = False
      If objFormular.PersJUR_Vertreter_seit.Value <> vbNullString Then objFormular.PersJUR_Vertreter_seit.Value = vbNullString
      If objFormular.PersJUR_Vertreter_bis.Value <> vbNullString Then objFormular.PersJUR_Vertreter_bis.Value = vbNullString
      End If
   
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Jugendring_Modul", "PersJUR_Voreinstellungen")

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : GmdJUR_Voreinstellungen
' Autor          : Stefan
' Datum          : 02.03.2015
' Beschreibung   : Voreinstellungen für eine Verknüpfung zwischen Jugendring und Gemeinde
'---------------------------------------------------------------------------------------
'
Public Sub GmdJUR_Voreinstellungen(objFormular As Variant)
On Error GoTo sprFehler




If objFormular.GmdJUR_ist_Mitglied.Value = True Then
   objFormular.GmdJUR_ist_Mitglied_seit.enabled = True
   Else
   objFormular.GmdJUR_ist_Mitglied_seit.enabled = False
   End If

If objFormular.GmdJUR_Mitgliedschaft_beendet.Value = True Then
   objFormular.GmdJUR_Mitgliedschaft_beendet_seit.enabled = True
   Else
   objFormular.GmdJUR_Mitgliedschaft_beendet_seit.enabled = False
   End If


If objFormular.GmdJUR_alleiniger_Vertreter.Value = True Then
   objFormular.GmdJUR_weiterere_Vertreter.enabled = True
   Else
   objFormular.GmdJUR_weiterere_Vertreter.enabled = False
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Jugendring_Modul", "GmdJUR_Voreinstellungen")

End Sub