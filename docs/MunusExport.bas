Attribute VB_Name = "MunusExport"
'***************************************************************************
' Export der Access-Datenbank als Textdateien (fuer die Versionsverwaltung)
'
' Aufruf im Direktfenster (Strg+G):   Munus_Export_Alles
'
' Schreibt in den Ordner "access-export" neben der Datenbankdatei:
'   module\      Standard- und Klassenmodule (*.bas)
'   formulare\   Formulare mit ihrem Code (*.form.txt)
'   berichte\    Berichte mit ihrem Code (*.report.txt)
'   makros\      Makros (*.macro.txt)
'   abfragen\    SQL der Abfragen (*.sql)
'   tabellen.txt Struktur der Tabellen (Felder, Typen) - KEINE DATEN
'   export-protokoll.txt  Uebersicht und eventuelle Fehler
'
' Es werden keine Datensaetze exportiert. Verbindungszeichenfolgen von
' verknuepften Tabellen und Pass-Through-Abfragen (Server, Benutzer,
' Passwort) werden NICHT mitgeschrieben.
'
' ACHTUNG: Code in Modulen und Formularen kann trotzdem Zugangsdaten
' enthalten (z.B. Passwoerter, Schluessel, Serveradressen). Den Ordner
' deshalb nicht selbst veroeffentlichen, sondern erst pruefen lassen.
'
' Hinweis: Formular- und Berichtsexporte enthalten Druckereinstellungen als
' lange Hex-Bloecke (PrtDevMode u.a.). Das ist normal und unkritisch.
'
' Dieses Modul nutzt nur Access-Standardfunktionen (SaveAsText, DAO). Es
' wurde nach bestem Wissen geschrieben, aber nicht in Access getestet.
'***************************************************************************
Option Compare Database
Option Explicit

Private Const AC_FORM As Long = 2
Private Const AC_REPORT As Long = 3
Private Const AC_MACRO As Long = 4
Private Const AC_MODULE As Long = 5
Private Const QUERY_PASSTHROUGH As Long = 112

Private mProtokoll As String
Private mFehler As Long


Public Sub Munus_Export_Alles()
    Dim fso As Object, ziel As String
    Dim nModule As Long, nFormulare As Long, nBerichte As Long, nMakros As Long, nAbfragen As Long, nTabellen As Long

    Set fso = CreateObject("Scripting.FileSystemObject")
    ziel = CurrentProject.Path & "\access-export"

    If fso.FolderExists(ziel) Then
        If MsgBox("Der Ordner" & vbCrLf & ziel & vbCrLf & "existiert bereits und wird geleert. Fortfahren?", _
                  vbYesNo + vbQuestion, "Munus-Export") <> vbYes Then Exit Sub
        fso.DeleteFolder ziel, True
    End If
    fso.CreateFolder ziel
    fso.CreateFolder ziel & "\module"
    fso.CreateFolder ziel & "\formulare"
    fso.CreateFolder ziel & "\berichte"
    fso.CreateFolder ziel & "\makros"
    fso.CreateFolder ziel & "\abfragen"

    mProtokoll = "Export von " & CurrentProject.Name & " am " & Format$(Now, "dd.mm.yyyy hh:nn") & vbCrLf & vbCrLf
    mFehler = 0

    nModule = ExportObjekte(CurrentProject.AllModules, AC_MODULE, ziel & "\module\", ".bas")
    nFormulare = ExportObjekte(CurrentProject.AllForms, AC_FORM, ziel & "\formulare\", ".form.txt")
    nBerichte = ExportObjekte(CurrentProject.AllReports, AC_REPORT, ziel & "\berichte\", ".report.txt")
    nMakros = ExportObjekte(CurrentProject.AllMacros, AC_MACRO, ziel & "\makros\", ".macro.txt")
    nAbfragen = ExportAbfragen(ziel & "\abfragen\")
    nTabellen = ExportTabellen(ziel & "\tabellen.txt")

    mProtokoll = mProtokoll & vbCrLf & "Module: " & nModule & vbCrLf & "Formulare: " & nFormulare & vbCrLf _
               & "Berichte: " & nBerichte & vbCrLf & "Makros: " & nMakros & vbCrLf _
               & "Abfragen: " & nAbfragen & vbCrLf & "Tabellen: " & nTabellen & vbCrLf _
               & "Fehler: " & mFehler & vbCrLf
    TextSchreiben ziel & "\export-protokoll.txt", mProtokoll

    MsgBox "Export abgeschlossen:" & vbCrLf & vbCrLf _
         & nModule & " Module, " & nFormulare & " Formulare, " & nBerichte & " Berichte," & vbCrLf _
         & nMakros & " Makros, " & nAbfragen & " Abfragen, " & nTabellen & " Tabellen" & vbCrLf _
         & mFehler & " Fehler (siehe export-protokoll.txt)" & vbCrLf & vbCrLf _
         & "Bitte den Ordner" & vbCrLf & ziel & vbCrLf _
         & "als ZIP-Datei packen und im Chat hochladen - nicht die .accdb selbst.", _
           vbInformation, "Munus-Export"
End Sub


'Formulare, Berichte, Makros oder Module mit SaveAsText exportieren
Private Function ExportObjekte(objekte As Object, ByVal art As Long, ByVal ordner As String, ByVal endung As String) As Long
    Dim obj As Object, anzahl As Long
    For Each obj In objekte
        If Not Ueberspringen(obj.Name) Then
            On Error Resume Next
            Application.SaveAsText art, obj.Name, ordner & Dateiname(obj.Name) & endung
            If Err.Number <> 0 Then
                Protokoll "FEHLER bei " & obj.Name & ": " & Err.Description
                Err.Clear
            Else
                anzahl = anzahl + 1
            End If
            On Error GoTo 0
        End If
    Next obj
    ExportObjekte = anzahl
End Function


'SQL aller gespeicherten Abfragen (ohne Daten, ohne Verbindungszeichenfolgen)
Private Function ExportAbfragen(ByVal ordner As String) As Long
    Dim db As Object, qd As Object, text As String, anzahl As Long
    Set db = CurrentDb
    For Each qd In db.QueryDefs
        If Not Ueberspringen(qd.Name) Then
            On Error Resume Next
            text = "-- Abfrage: " & qd.Name & vbCrLf
            If qd.Type = QUERY_PASSTHROUGH Then
                text = text & "-- Pass-Through-Abfrage (Verbindungszeichenfolge nicht exportiert)" & vbCrLf
            End If
            text = text & qd.SQL & vbCrLf
            If Err.Number <> 0 Then
                Protokoll "FEHLER bei Abfrage " & qd.Name & ": " & Err.Description
                Err.Clear
            Else
                TextSchreiben ordner & Dateiname(qd.Name) & ".sql", text
                anzahl = anzahl + 1
            End If
            On Error GoTo 0
        End If
    Next qd
    ExportAbfragen = anzahl
End Function


'Struktur der Tabellen: Name, Herkunft, Felder mit Typ und Groesse - keine Daten
Private Function ExportTabellen(ByVal datei As String) As Long
    Dim db As Object, td As Object, fld As Object, text As String, anzahl As Long, herkunft As String
    Set db = CurrentDb
    For Each td In db.TableDefs
        If Not Ueberspringen(td.Name) Then
            On Error Resume Next
            If td.Connect = "" Then
                herkunft = "lokale Tabelle"
            ElseIf UCase$(Left$(td.Connect, 5)) = "ODBC;" Then
                herkunft = "verknuepft (ODBC) mit " & td.SourceTableName
            Else
                herkunft = "verknuepft (Datei) mit " & td.SourceTableName
            End If
            text = text & "[" & td.Name & "]  " & herkunft & vbCrLf
            For Each fld In td.Fields
                text = text & "    " & fld.Name & "  " & Feldtyp(fld.Type) & IIf(fld.Type = 10, "(" & fld.Size & ")", "") & vbCrLf
            Next fld
            text = text & vbCrLf
            If Err.Number <> 0 Then
                Protokoll "FEHLER bei Tabelle " & td.Name & ": " & Err.Description
                Err.Clear
            End If
            On Error GoTo 0
            anzahl = anzahl + 1
        End If
    Next td
    TextSchreiben datei, text
    ExportTabellen = anzahl
End Function


'Systemobjekte und temporaere Objekte auslassen
Private Function Ueberspringen(ByVal name As String) As Boolean
    Ueberspringen = (Left$(name, 4) = "MSys") Or (Left$(name, 1) = "~") Or (Left$(name, 4) = "USys")
End Function


'Objektname als gueltiger Dateiname
Private Function Dateiname(ByVal name As String) As String
    Dim zeichen As Variant
    For Each zeichen In Array("\", "/", ":", "*", "?", """", "<", ">", "|")
        name = Replace(name, zeichen, "_")
    Next zeichen
    Dateiname = name
End Function


'Bezeichnung eines DAO-Feldtyps
Private Function Feldtyp(ByVal typ As Long) As String
    Select Case typ
        Case 1: Feldtyp = "Ja/Nein"
        Case 2: Feldtyp = "Byte"
        Case 3: Feldtyp = "Integer"
        Case 4: Feldtyp = "Long"
        Case 5: Feldtyp = "Waehrung"
        Case 6: Feldtyp = "Single"
        Case 7: Feldtyp = "Double"
        Case 8: Feldtyp = "Datum/Zeit"
        Case 10: Feldtyp = "Text"
        Case 11: Feldtyp = "OLE-Objekt"
        Case 12: Feldtyp = "Memo"
        Case 15: Feldtyp = "GUID"
        Case 16: Feldtyp = "BigInt"
        Case 20: Feldtyp = "Decimal"
        Case 101: Feldtyp = "Anlage"
        Case 109: Feldtyp = "Mehrwertig (Text)"
        Case Else: Feldtyp = "Typ " & typ
    End Select
End Function


Private Sub Protokoll(ByVal zeile As String)
    mProtokoll = mProtokoll & zeile & vbCrLf
    mFehler = mFehler + 1
End Sub


'Text als UTF-8 speichern (Umlaute bleiben erhalten)
Private Sub TextSchreiben(ByVal datei As String, ByVal text As String)
    Dim stream As Object
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2
    stream.Charset = "utf-8"
    stream.Open
    stream.WriteText text
    stream.SaveToFile datei, 2      '2 = ueberschreiben
    stream.Close
End Sub
