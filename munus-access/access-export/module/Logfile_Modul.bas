Option Compare Database
Option Explicit



'---------------------------------------------------------------------------------------
' Prozedur        : Logfile_schreiben
' Autor           : Stefan
' Datum           : 22.10.2018
' Letzte Änderung : 11.10.2021
' Beschreibung    : Schreibt einen Wert ins zentrale Logfile
'---------------------------------------------------------------------------------------
'
Public Function Logfile_schreiben(intPers_ID As Variant, _
                                  intFZ_ID As Variant, _
                                  intPersFZ_ID As Variant, _
                                  intBU_ID As Variant, _
                                  intFÜZ_ID As Variant, _
                                  intVER_ID As Variant, _
                                  intBenutzer_ID As Variant, _
                                  intLog_Art As Variant, _
                                  strLog_Art_Klartext As Variant, _
                                  bLog_Wert_1 As Variant, _
                                  intLog_Wert_2 As Variant, _
                                  intLog_Wert_3 As Variant, _
                                  strLog_Logtext As Variant) As Integer


On Error GoTo sprFehler

Logfile_schreiben = 0


If SPAktionsabfrage("Prod_Insert_Logfile", 1, intPers_ID, intFZ_ID, intPersFZ_ID, intBU_ID, intFÜZ_ID, intVER_ID, _
                    intBenutzer_ID, intLog_Art, strLog_Art_Klartext, bLog_Wert_1, intLog_Wert_2, intLog_Wert_3, strLog_Logtext) = 0 Then GoTo sprAusstieg




sprAusstieg:

Logfile_schreiben = 1

On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Logfile_Modul", "Logfile_schreiben", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Logfile_aufrufen
' Autor          : Stefan
' Datum          : 22.10.2018
' Beschreibung   : Ruft das zentrale Log mit bestimmten Parametern auf
'---------------------------------------------------------------------------------------
'
Public Function Logfile_aufrufen(intLog_ID As Variant, _
                                 intPers_ID As Variant, _
                                 intFZ_ID As Variant, _
                                 intPersFZ_ID As Variant, _
                                 intBU_ID As Variant, _
                                 intFÜZ_ID As Variant, _
                                 intVER_ID As Variant, _
                                 intBenutzer_ID As Variant, _
                                 intLog_Art As Variant, _
                                 strLog_Art_Klartext As Variant, _
                                 bLog_Wert_1 As Variant, _
                                 intLog_Wert_2 As Variant, _
                                 intLog_Wert_3 As Variant, _
                                 strLog_Logtext As Variant, _
                                 dLog_Datum_von As Variant, _
                                 dLog_Datum_bis As Variant, _
                                 dLog_Zeit_von As Variant, _
                                 dLog_Zeit_bis As Variant) As Integer
                                 
On Error GoTo sprFehler

Logfile_aufrufen = 0


Dim strÜberschrift As String


Select Case intLog_Art
       
       Case Is = 307
            strÜberschrift = "Logeinträge i.S. Datenschutz - " & SPAktionsabfrage_str("Prod_Aufruf_Person", 1, intPers_ID, 3) & " (Pers_ID " & intPers_ID & ")"
              
       End Select



'Den Berichtskopf generieren
If SPRecordsource("Prod_Bericht_VER_Übersicht", "_BK", TempVars("VER_ID").Value, strÜberschrift) = "" Then GoTo sprFehler


'Die Berichtsdaten generieren
If SPRecordsource("Prod_Aufruf_Logfile", "", intLog_ID, intPers_ID, intFZ_ID, intPersFZ_ID, intBU_ID, intFÜZ_ID, intVER_ID, _
                  intBenutzer_ID, intLog_Art, strLog_Art_Klartext, bLog_Wert_1, intLog_Wert_2, intLog_Wert_3, strLog_Logtext, _
                  dLog_Datum_von, dLog_Datum_bis, dLog_Zeit_von, dLog_Zeit_bis, 2) = "" Then
   Call Erfolgsmeldung(2, "Fehler beim Aufruf des Logfiles mit den übergebenen Parametern!", 2, True, False)
   GoTo sprAusstieg
   End If


'Prüfen, ob Einträge vorhanden sind
If DCount("Log_ID", "ptProd_Aufruf_Logfile") = 0 Then
   Call Erfolgsmeldung(2, "Es gibt keine Logeinträge!", 1, True, False)
   GoTo sprAusstieg
   End If


'Jetzt den Bericht in der Vorschau öffnen
DoCmd.OpenReport "Bericht Logfile", acViewReport, , , acWindowNormal




sprAusstieg:

Logfile_aufrufen = 1

On Error GoTo 0
Exit Function

sprFehler:

Logfile_aufrufen = 0

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Logfile_Modul", "Logfile_aufrufen", 0, Err.Description)


End Function