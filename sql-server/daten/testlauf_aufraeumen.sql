/*****************************************************************************
 * Munus - Testlauf: Datensätze aus den Aktionen (Stufe 3) entfernen
 *
 * Die Aktionen des Testlaufs legen Datensätze mit dem Namen "Testlauf ..." an
 * und löschen sie am Ende wieder. Bricht ein Lauf vorher ab, bleiben sie stehen;
 * dieses Skript entfernt sie über die Löschprozeduren von Munus. Vor einem
 * neuen Lauf ausführen. Andere Daten werden nicht verändert.
 * Kann mehrfach ausgeführt werden.
 *****************************************************************************/
USE [Munus]
GO
SET NOCOUNT ON

DECLARE @intID int
DECLARE @intPers_ID int
DECLARE @intVER_ID int

-- Online-Anmeldungen "Testlauf" (aus dem Webformular des Testlaufs eingelesen); zuerst,
-- weil sie auf Person, Anschrift, E-Mail, Rufnummern und Anmeldung verweisen
DELETE FROM dbo.[XML] WHERE XML_Nachname = N'Testlauf'

-- Führungszeugnisse und Qualifikationen mit Hinweistext "Testlauf" (auch in der Zentraldatei)
WHILE EXISTS (SELECT 1 FROM dbo.Führungszeugnisse WHERE FÜZ_Hinweistext = N'Testlauf')
	BEGIN
	SELECT TOP 1 @intID = FÜZ_ID, @intPers_ID = Pers_ID, @intVER_ID = VER_ID FROM dbo.Führungszeugnisse WHERE FÜZ_Hinweistext = N'Testlauf'
	EXEC dbo.Prod_Delete_Führungszeugnis @intID, @intPers_ID, @intVER_ID
	IF EXISTS (SELECT 1 FROM dbo.Führungszeugnisse WHERE FÜZ_ID = @intID) BREAK
	END

WHILE EXISTS (SELECT 1 FROM dbo.Qualifikationen WHERE QF_Hinweistext = N'Testlauf')
	BEGIN
	SELECT TOP 1 @intID = QF_ID FROM dbo.Qualifikationen WHERE QF_Hinweistext = N'Testlauf'
	EXEC dbo.Prod_Delete_Qualifikation @intID
	IF EXISTS (SELECT 1 FROM dbo.Qualifikationen WHERE QF_ID = @intID) BREAK
	END

-- Testdokumente (Dateiauswahl im Testlauf)
WHILE EXISTS (SELECT 1 FROM dbo.Dokumentenspeicher WHERE DS_Dateiname = N'Testdokument')
	BEGIN
	SELECT TOP 1 @intID = DS_ID FROM dbo.Dokumentenspeicher WHERE DS_Dateiname = N'Testdokument'
	EXEC dbo.Prod_Delete_Dokument @intID
	IF EXISTS (SELECT 1 FROM dbo.Dokumentenspeicher WHERE DS_ID = @intID) BREAK
	END

-- Personen "Testlauf"
WHILE EXISTS (SELECT 1 FROM dbo.Personen WHERE Pers_Nachname = N'Testlauf')
	BEGIN
	SELECT TOP 1 @intID = Pers_ID FROM dbo.Personen WHERE Pers_Nachname = N'Testlauf'
	EXEC dbo.Prod_Delete_Person @intID, 1, 2
	IF EXISTS (SELECT 1 FROM dbo.Personen WHERE Pers_ID = @intID) BREAK
	END

-- Gemeinden "Testlauf ..."
WHILE EXISTS (SELECT 1 FROM dbo.Gemeinden WHERE Gmd_Name LIKE N'Testlauf%')
	BEGIN
	SELECT TOP 1 @intID = Gmd_ID FROM dbo.Gemeinden WHERE Gmd_Name LIKE N'Testlauf%'
	EXEC dbo.Prod_Delete_Gemeinde @intID
	IF EXISTS (SELECT 1 FROM dbo.Gemeinden WHERE Gmd_ID = @intID) BREAK
	END

-- Kalendereinträge "Testlauf ..."
WHILE EXISTS (SELECT 1 FROM dbo.Kalender WHERE Kal_Titel LIKE N'Testlauf%')
	BEGIN
	SELECT TOP 1 @intID = Kal_ID FROM dbo.Kalender WHERE Kal_Titel LIKE N'Testlauf%'
	EXEC dbo.Prod_Delete_Kalender @intID
	IF EXISTS (SELECT 1 FROM dbo.Kalender WHERE Kal_ID = @intID) BREAK
	END

-- Geburtstag von Alex Beispiel (4002) wieder aus der Terminliste nehmen (Testlauf Kalender)
IF COL_LENGTH(N'dbo.Personen', N'Pers_Geburtstag_Kalender') IS NOT NULL
	EXEC (N'UPDATE dbo.Personen SET Pers_Geburtstag_Kalender = 0 WHERE Pers_ID = 4002')

-- Verbände "Testlauf ..."
WHILE EXISTS (SELECT 1 FROM dbo.Verbände WHERE VER_Name LIKE N'Testlauf%')
	BEGIN
	SELECT TOP 1 @intID = VER_ID FROM dbo.Verbände WHERE VER_Name LIKE N'Testlauf%'
	EXEC dbo.Prod_Delete_VER @intID
	IF EXISTS (SELECT 1 FROM dbo.Verbände WHERE VER_ID = @intID) BREAK
	END

SELECT	(SELECT COUNT(*) FROM dbo.Personen WHERE Pers_Nachname = N'Testlauf') AS Personen,
		(SELECT COUNT(*) FROM dbo.Gemeinden WHERE Gmd_Name LIKE N'Testlauf%') AS Gemeinden,
		(SELECT COUNT(*) FROM dbo.Kalender WHERE Kal_Titel LIKE N'Testlauf%') AS Kalender,
		(SELECT COUNT(*) FROM dbo.Verbände WHERE VER_Name LIKE N'Testlauf%') AS Verbände,
		(SELECT COUNT(*) FROM dbo.[XML] WHERE XML_Nachname = N'Testlauf') AS Anmeldungen,
		(SELECT COUNT(*) FROM dbo.Dokumentenspeicher WHERE DS_Dateiname = N'Testdokument') AS Dokumente,
		(SELECT COUNT(*) FROM dbo.Führungszeugnisse WHERE FÜZ_Hinweistext = N'Testlauf') AS Führungszeugnisse,
		(SELECT COUNT(*) FROM dbo.Qualifikationen WHERE QF_Hinweistext = N'Testlauf') AS Qualifikationen
GO
