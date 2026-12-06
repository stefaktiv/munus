Attribute VB_Name = "MunusImport"
'***************************************************************************
' Munus - alle Objekte der Access-Datenbank aus dem Importpaket einlesen
'
' Liest alle Module, Formulare, Berichte, Makros und Pass-Through-Abfragen
' aus dem Importpaket mit Application.LoadFromText ein. Vorhandene Objekte
' gleichen Namens werden ersetzt. Vorher unbedingt eine Kopie der .accdb
' anlegen. Eigene Aenderungen in Access, die nicht im Repository stehen,
' gehen dabei verloren.
'
' Die Dateien muessen in den Kodierungen vorliegen, die Access erwartet
' (Module: Windows-1252, Formulare und Berichte: UTF-16). Das ist der Fall
' im Importpaket und in einem "git clone" des Repositorys - NICHT beim
' ZIP-Download von GitHub.
'
' Der Import liest nur ein. Er loescht nichts und oeffnet keine Entwuerfe:
' - Veraltete Objekte (Liste VERALTET) werden nur gemeldet und von Hand geloescht.
' - Ein eigenes Logo (Feld FE_Logo der lokalen Tabelle Frontendeinstellungen)
'   setzt Access beim naechsten Start fuer Entwickler wieder ein.
'
' Aufruf im Direktfenster (Strg+G):
'   Munus_Import "C:\Munus\munus_access_update"
'***************************************************************************
Option Compare Database
Option Explicit

Private Const ORDNER_MODULE As String = "module\"
Private Const ORDNER_FORMULARE As String = "formulare\"
Private Const ORDNER_BERICHTE As String = "berichte\"
Private Const ORDNER_MAKROS As String = "makros\"
Private Const ORDNER_ABFRAGEN As String = "abfragen\"

'Objekte, die es im Paket nicht mehr gibt; sie werden nach dem Einlesen gemeldet
'(M = Modul, F = Formular, B = Bericht, A = Abfrage)
Private Const VERALTET As String = "M:clsCrypt|M:Clipboard"

Public Sub Munus_Import(ByVal ordner As String)
    Dim datei As Variant, objekt As String, anzahl As Long

    If Right$(ordner, 1) <> "\" Then ordner = ordner & "\"

    'Erst pruefen, ob alle Unterordner da sind - sonst nichts aendern
    If Dateien(ordner & ORDNER_MODULE, ".bas").Count = 0 Or _
       Dateien(ordner & ORDNER_FORMULARE, ".form.txt").Count = 0 Then
        MsgBox "Im Ordner " & ordner & " fehlen die Unterordner module\ und formulare\." & _
               vbCrLf & vbCrLf & "Es wurde nichts geaendert.", vbExclamation, "Munus"
        Exit Sub
    End If

    On Error GoTo Fehler

    'Offene Formulare und Berichte schliessen
    Do While Forms.Count > 0
        DoCmd.Close acForm, Forms(0).Name, acSaveNo
    Loop
    Do While Reports.Count > 0
        DoCmd.Close acReport, Reports(0).Name, acSaveNo
    Loop

    For Each datei In Dateien(ordner & ORDNER_MODULE, ".bas")
        objekt = Left$(datei, Len(datei) - 4)
        Application.LoadFromText acModule, objekt, ordner & ORDNER_MODULE & datei
        anzahl = anzahl + 1
    Next datei

    For Each datei In Dateien(ordner & ORDNER_FORMULARE, ".form.txt")
        objekt = Left$(datei, Len(datei) - 9)
        Application.LoadFromText acForm, objekt, ordner & ORDNER_FORMULARE & datei
        anzahl = anzahl + 1
    Next datei

    For Each datei In Dateien(ordner & ORDNER_BERICHTE, ".report.txt")
        objekt = Left$(datei, Len(datei) - 11)
        Application.LoadFromText acReport, objekt, ordner & ORDNER_BERICHTE & datei
        anzahl = anzahl + 1
    Next datei

    For Each datei In Dateien(ordner & ORDNER_MAKROS, ".macro.txt")
        objekt = Left$(datei, Len(datei) - 10)
        Application.LoadFromText acMacro, objekt, ordner & ORDNER_MAKROS & datei
        anzahl = anzahl + 1
    Next datei

    For Each datei In Dateien(ordner & ORDNER_ABFRAGEN, ".sql")
        objekt = Left$(datei, Len(datei) - 4)
        Abfrage_einlesen objekt, ordner & ORDNER_ABFRAGEN & datei
        anzahl = anzahl + 1
    Next datei

    'Eigenes Logo beim naechsten Start wieder einsetzen lassen
    Logo_vormerken

    Debug.Print anzahl & " Objekte eingelesen. Jetzt im VBA-Editor Debuggen -> Kompilieren und Access neu starten."
    MsgBox anzahl & " Objekte eingelesen." & Veraltete_melden() & vbCrLf & vbCrLf & _
           "Bitte jetzt im VBA-Editor 'Debuggen -> Kompilieren' ausfuehren und Access danach neu starten.", _
           vbInformation, "Munus"
    Exit Sub

Fehler:
    MsgBox "Fehler beim Einlesen von " & objekt & ":" & vbCrLf & Err.Description & vbCrLf & vbCrLf & _
           "Bereits eingelesen: " & anzahl & " Objekte. Bitte die Kopie der Datenbank verwenden.", vbCritical, "Munus"
End Sub

'Pass-Through-Abfrage anlegen oder aktualisieren. Die Exportdatei enthaelt keine
'Verbindungszeichenfolge: eine vorhandene Abfrage behaelt ihre, eine neue bekommt
'die aktuelle Verbindung der Datenbank.
Private Sub Abfrage_einlesen(ByVal objekt As String, ByVal pfad As String)
    Dim db As DAO.Database, qdf As DAO.QueryDef, sqltext As String, zeile As Variant

    For Each zeile In Split(Textdatei_utf8(pfad), vbLf)
        zeile = Replace(zeile, vbCr, "")
        If Left$(LTrim$(zeile), 2) <> "--" Then sqltext = sqltext & zeile & vbCrLf
    Next zeile
    sqltext = Trim$(sqltext)
    Do While Right$(sqltext, 2) = vbCrLf
        sqltext = Left$(sqltext, Len(sqltext) - 2)
    Loop

    Set db = CurrentDb
    If Abfrage_vorhanden(db, objekt) Then
        db.QueryDefs(objekt).SQL = sqltext
    Else
        Set qdf = db.CreateQueryDef(objekt)
        qdf.Connect = Funktion_Connection_String("ODBC", "", "")
        qdf.SQL = sqltext
    End If
End Sub

Private Function Abfrage_vorhanden(db As DAO.Database, ByVal objekt As String) As Boolean
    Dim qdf As DAO.QueryDef
    For Each qdf In db.QueryDefs
        If qdf.Name = objekt Then Abfrage_vorhanden = True: Exit Function
    Next qdf
End Function

'Textdatei in UTF-8 lesen (die Abfragen enthalten Umlaute)
Private Function Textdatei_utf8(ByVal pfad As String) As String
    Dim st As Object
    Set st = CreateObject("ADODB.Stream")
    st.Type = 2                 'adTypeText
    st.Charset = "utf-8"
    st.Open
    st.LoadFromFile pfad
    Textdatei_utf8 = st.ReadText
    st.Close
    If Left$(Textdatei_utf8, 1) = ChrW(65279) Then Textdatei_utf8 = Mid$(Textdatei_utf8, 2)
End Function

'Alle Dateien eines Ordners mit der angegebenen Endung (ohne Pfad)
Private Function Dateien(ByVal ordner As String, ByVal endung As String) As Collection
    Dim c As New Collection, d As String
    d = Dir$(ordner & "*" & endung)
    Do While d <> ""
        If LCase$(Right$(d, Len(endung))) = LCase$(endung) Then c.Add d
        d = Dir$()
    Loop
    Set Dateien = c
End Function

'Ein eigenes Logo fuer den naechsten Start vormerken (Datenbankeigenschaft
'Munus_Logo_einsetzen). Access setzt es dann nach dem Kompilieren wieder ein.
Private Sub Logo_vormerken()
    Dim pfad As String, db As DAO.Database
    On Error Resume Next
    pfad = Nz(DLookup("FE_Logo", "Frontendeinstellungen", "FE_ID=1"), "")
    If pfad = "" Then Exit Sub
    Set db = CurrentDb
    db.Properties("Munus_Logo_einsetzen") = True
    If Err.Number <> 0 Then
        Err.Clear
        db.Properties.Append db.CreateProperty("Munus_Logo_einsetzen", dbBoolean, True)
    End If
    Debug.Print "Eigenes Logo wird beim naechsten Start wieder eingesetzt: " & pfad
End Sub

'Veraltete Objekte, die noch vorhanden sind, als Hinweistext (leer, wenn keine)
Private Function Veraltete_melden() As String
    Dim eintrag As Variant, objekt As String, liste As String, gefunden As Boolean
    For Each eintrag In Split(VERALTET, "|")
        objekt = Mid$(eintrag, 3)
        gefunden = False
        Select Case Left$(eintrag, 1)
            Case "M": gefunden = Objekt_vorhanden(CurrentProject.AllModules, objekt)
            Case "F": gefunden = Objekt_vorhanden(CurrentProject.AllForms, objekt)
            Case "B": gefunden = Objekt_vorhanden(CurrentProject.AllReports, objekt)
            Case "A": gefunden = Abfrage_vorhanden(CurrentDb, objekt)
        End Select
        If gefunden Then liste = liste & vbCrLf & "  - " & objekt
    Next eintrag
    If liste <> "" Then
        Veraltete_melden = vbCrLf & vbCrLf & "Bitte diese veralteten Objekte im Navigationsbereich loeschen " & _
                           "(rechte Maustaste -> Loeschen):" & liste
        Debug.Print "Veraltete Objekte:" & Replace(liste, vbCrLf, " ")
    End If
End Function

Private Function Objekt_vorhanden(sammlung As Object, ByVal objekt As String) As Boolean
    Dim obj As Object
    For Each obj In sammlung
        If obj.Name = objekt Then Objekt_vorhanden = True: Exit Function
    Next obj
End Function
