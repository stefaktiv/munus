Option Compare Database
Option Explicit




Public Sub Aufruf_QS_Menü()
On Error GoTo sprFehler



'Zuerst einmal die Datengrundlage schaffen
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DA", 1) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DE", 2) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DR", 3) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DAV", 7) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DEV", 8) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DRV", 9) = "" Then Exit Sub
If SPRecordsource("Prod_Aufruf_Qualitätssicherung", "_DGD", 10) = "" Then Exit Sub



'Jetzt das QS-Menü öffnen
DoCmd.OpenForm "QS Menü", acNormal, , , acFormEdit, acWindowNormal

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Qualitätssicherung", "Aufruf_QS_Menü")

End Sub



Sub Funktion_Datensätze_umschreiben(strPersTabelle As String, strPersVereinen As String, _
                                    strPersLöschen As String, strBezeichner As String, strIDBezeichner As String)
On Error GoTo sprFehler



Dim conn As ADODB.Connection
Dim rst As ADODB.Recordset

Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


'Prüfen, ob es überhaupt einen Datensatz gibt
If SPCount("Pers_ID", strPersTabelle, "Pers_ID=" & strPersLöschen) = 0 Then
   Debug.Print "Kein Datensatz in Tabelle " & strPersTabelle & " mit der Person ID Nr. " & strPersLöschen & " vorhanden"
   Exit Sub
   End If



With rst
     
     'Die Verknüpfungstabelle öffnen und auf die zu löschende ID einschränken
     .Open "Select * From " & strPersTabelle & " where Pers_ID = " & strPersLöschen, conn, adOpenKeyset, adLockOptimistic
     
     
     'Durchlaufschleife für alle Datensätze
     Do Until .EOF
        
        'Prüfen, ob der Datensatz schon für die zu verknüpfende Person existiert
        If SPCount(strIDBezeichner, strPersTabelle, "Pers_ID=" & strPersVereinen & " AND " & strBezeichner & _
                  "=" & .Fields(strBezeichner).Value) > 0 Then
           
           Debug.Print "Der Datensatz ist für die zu verknüpfende Person schon vorhanden und wird daher gelöscht"
           
           'Den Datensatz löschen
           .Delete
           .Update
           
           GoTo sprWeiter
                      
           Else
           
           'Die ID der neuen Person eintragen
           .Fields("Pers_ID").Value = strPersVereinen
           .Update
           
           End If
        
       
sprWeiter:
        
        .MoveNext
        
        Loop
     
     
     .Close
     
     End With



Set rst = Nothing
Set conn = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Qualitätssicherung", "Funktion_Datensätze_umschreiben")

End Sub



Sub Zahlungen_ändern()
On Error GoTo sprFehler


Dim conn As ADODB.Connection
Dim rst As ADODB.Recordset

Set conn = CurrentProject.Connection
Set rst = New ADODB.Recordset


With rst
     
     'Die Verknüpfungstabelle öffnen und auf die zu löschende ID einschränken
     .Open "Select * From PersFZ where PersFZ_Reduzierter_Preis<>0 AND PersFZ_Reduzierter_Preis is not null AND FZ_ID<83", conn, adOpenKeyset, adLockOptimistic
     .MoveFirst

     Do Until .EOF
        .Fields("PersFZ_Rabattberechtigt").Value = True
        .Update
        .MoveNext
        Loop
     
     .Close
     End With



Set rst = Nothing
Set conn = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Qualitätssicherung", "Zahlungen_ändern")

End Sub