USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersFZ_Statusänderung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_PersFZ_Statusänderung]

	@intPersFZ_ID				int				= 0,
	@intÄnderungsart			int				= 0,
	@intBenutzer_ID				int				= 0
	


AS

SET NOCOUNT ON

DECLARE @intBU_ID				int
DECLARE	@intBUA_ID				int
DECLARE	@intFZ_Preis			money
DECLARE	@intFZ_ID				int
DECLARE	@intPers_ID				int
DECLARE @dDatum					datetime
DECLARE	@intLogPersFZ_ID		int	
DECLARE @strLogPersFZ_Hinweis	nvarchar(255)
DECLARE	@intStatus_der_Person	int
DECLARE	@strText				nvarchar(255)


-- Fehler abfangen
IF 	@intPersFZ_ID = 0 OR @intÄnderungsart = 0
	RETURN


-- Erst die anderen Werte holen
SELECT	@intFZ_ID				= FZ_ID, 
		@intPers_ID				= Pers_ID,
		@intStatus_der_Person	= PersFZ_Status_Person
FROM	PersFZ 
WHERE	PersFZ_ID = @intPersFZ_ID

IF	@intStatus_der_Person		< 200
	SET	@strText				= 'Teilnehmer'

IF	@intStatus_der_Person		BETWEEN 200 AND 299
	SET	@strText				= 'Teilnehmer'

IF	@intStatus_der_Person		>= 300
	SET	@strText				= 'Mitarbeiter'


-- Tagesdatum holen
SET	@dDatum = CONVERT(DATE, GETDATE())





-- Der Status der Person wurde von Mitarbeiter auf Teilnehmer geändert
-- Der Status der Person wurde auf "Nicht auf Warteliste" geändert
IF	@intÄnderungsart = 1

	BEGIN

	-- Freizeitoptionen mit Kosten werden umgetragen
	UPDATE		Buchungen
	SET			BUA_ID	= 52
	WHERE		PersFZ_ID = @intPersFZ_ID	
			AND	BUA_ID	= 55
			AND Res_ID > 0

	UPDATE		Buchungen
	SET			BUA_ID	= 151
	WHERE		PersFZ_ID = @intPersFZ_ID	
			AND	BUA_ID	= 155
			AND Res_ID > 0

	-- Alle sonstigen vorherigen Gebühren und Rabatte löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 53, 54, 55, 152, 153, 154, 155)

	-- Jetzt den regulären Freizeitpreis ermitteln
	SET @intFZ_Preis = ( SELECT	FZ_Preis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
	
	-- Den regulären Freizeitpreis als Buchung für die Anmeldung eintragen
	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 51, NULL, @dDatum, @intFZ_Preis, 'Teilnehmergebühren', NULL, NULL, @intBenutzer_ID,0
		END
		
		-- Alternativwert für Freizeiten ohne Kosten
		ELSE
		BEGIN
		SET @intBU_ID = -1
		END

	END


-- Der Status der Person wurde von Teilnehmer auf Mitarbeiter geändert
IF	@intÄnderungsart = 2

	BEGIN

	-- Freizeitoptionen mit Kosten werden umgetragen
	UPDATE		Buchungen
	SET			BUA_ID	= 55
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID	= 52
			AND Res_ID > 0

	UPDATE		Buchungen
	SET			BUA_ID	= 155
	WHERE		PersFZ_ID = @intPersFZ_ID	
			AND	BUA_ID	= 151
			AND Res_ID > 0


	-- Alle vorherigen Gebühren und Rabatte löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 52, 53, 54, 151, 152, 153, 154)

	-- Jetzt den regulären Freizeitpreis ermitteln
	SET @intFZ_Preis = ( SELECT	FZ_Mitarbeiterpreis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
	
	-- Den regulären Freizeitpreis als Buchung für die Anmeldung eintragen
	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 54, NULL, @dDatum, @intFZ_Preis, 'Mitarbeitergebühren', NULL, NULL, @intBenutzer_ID,0
		END
		
		-- Alternativwert für Freizeiten ohne Mitarbeiterkosten
		ELSE
		BEGIN
		SET @intBU_ID = -1
		END

	END



-- Der Status der Person wurde von aktiv auf storniert geändert
IF	@intÄnderungsart = 11

	BEGIN

	DECLARE		@intTage_bis_Freizeitbeginn		int
	DECLARE		@intStornopreis					money
	DECLARE		@dStornierungdatum				datetime


	-- Erst alle vorherigen Gebühren und Rabatte löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 52, 53, 54, 55, 151, 152, 153, 154, 155)
	
/*
	-- Jetzt bereits eingegangene TN-Gebühren als Stornozahlung ändern
	UPDATE		Buchungen
	SET			BUA_ID = 13,
				BU_Text = 'Stornogebühren Geldeingang'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 11

	UPDATE		Buchungen
	SET			BUA_ID = 113,
				BU_Text = 'Stornogebühren Rückzahlung'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 111

*/

	-- Das Stornierungsdatum aus der Freizeitanmeldung holen
	SELECT	@dStornierungdatum = PersFZ_Stornierung_am
	FROM	PersFZ
	WHERE	PersFZ_ID = @intPersFZ_ID

	-- Falls kein gültiges Datum übergeben wurde, dann das Tagesdatum übernehmen
	IF	ISDATE(@dStornierungdatum) = 0
		SET @dStornierungdatum  = { fn NOW() }

	-- Freizeitpreis und Tage von der Stornierung zum Freizeitbeginn berechnen
	SELECT	@intFZ_Preis = (CASE WHEN @intStatus_der_Person < 300 THEN FZ_Preis ELSE FZ_Mitarbeiterpreis END),
			@intTage_bis_Freizeitbeginn = DATEDIFF(dd, @dStornierungdatum, FZ_Beginn)
	FROM	Freizeiten 
	WHERE	FZ_ID = @intFZ_ID


	-- Anhand des Unterschiedes zwischen Stornierung und Freizeitbeginn die Höhe des Stornierungsbetrags berechnen
	IF	@intTage_bis_Freizeitbeginn > 59
		SET @intStornopreis = (@intFZ_Preis / 100) * 10

	IF	@intTage_bis_Freizeitbeginn <= 59 AND @intTage_bis_Freizeitbeginn > 29
		SET @intStornopreis = (@intFZ_Preis / 100) * 20

	IF	@intTage_bis_Freizeitbeginn <= 29 AND @intTage_bis_Freizeitbeginn > 14
		SET @intStornopreis = (@intFZ_Preis / 100) * 40
	
	IF	@intTage_bis_Freizeitbeginn <= 14 AND @intTage_bis_Freizeitbeginn > 7
		SET @intStornopreis = (@intFZ_Preis / 100) * 60

	IF	@intTage_bis_Freizeitbeginn <= 7
		SET @intStornopreis = (@intFZ_Preis / 100) * 80

	-- Den ermittelten Stornopreis als Buchung für die Anmeldung eintragen
	IF	@intStornopreis > 0
		BEGIN
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 53, NULL, @dDatum, @intStornopreis, 'Stornogebühren', NULL, NULL, @intBenutzer_ID,0
		END

	END



-- Der Status der Person wurde storniert auf unstorniert geändert
IF	@intÄnderungsart = 12

	BEGIN

	-- Jetzt bereits eingegangene Stornozahlungen als Geldeingänge für die Anmeldung ändern
	UPDATE		Buchungen
	SET			BUA_ID = 11,
				BU_Text = @strText + 'gebühren Geldeingang'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 13

	UPDATE		Buchungen
	SET			BUA_ID = 111,
				BU_Text = @strText + 'gebühren Rückzahlung'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 113

	-- Alle vorherigen Gebühren und Rabatte löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 52, 53, 54, 55, 151, 152, 153, 154, 155)

	-- Jetzt den regulären Freizeitpreis ermitteln
	IF	@intStatus_der_Person < 300
		BEGIN
		SET @intFZ_Preis = ( SELECT	FZ_Preis			FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
		SET	@intBUA_ID = 51
		END

	IF	@intStatus_der_Person >= 300
		BEGIN
		SET @intFZ_Preis = ( SELECT	FZ_Mitarbeiterpreis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
		SET @intBUA_ID =54 
		END
	
	-- Den regulären Freizeitpreis als Buchung für die Anmeldung eintragen
	IF	@intFZ_Preis > 0
		BEGIN
		SET @strText = @strText + 'gebühren'
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, @intBUA_ID, NULL, @dDatum, @intFZ_Preis, @strText, NULL, NULL, @intBenutzer_ID,0
		END

	END



-- Der Status der Person wurde von Teilnehmer auf abgesagt geändert
-- Der Status der Person wurde auf Teilnehmer Warteliste geändert
IF	@intÄnderungsart = 31

	BEGIN

	-- Alle vorherigen Gebühren und Rabatte löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 52, 53, 54, 55, 151, 152, 153, 154, 155)
	
	-- Jetzt bereits eingegangene Stornozahlungen als Geldeingänge für die Anmeldung ändern
	UPDATE		Buchungen
	SET			BUA_ID = 11,
				BU_Text = 'Teilnehmergebühren Geldeingang'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 13

	UPDATE		Buchungen
	SET			BUA_ID = 111,
				BU_Text = 'Teilnehmergebühren Rückzahlung'
	WHERE		PersFZ_ID = @intPersFZ_ID
			AND	BUA_ID = 113
	

	SET @intBU_ID = -1

	END




-- Bei einem Teilnehmer wird automatisch ein neuer TN-Preis der Freizeit eingetragen
IF	@intÄnderungsart = 51

	BEGIN

	-- Alle vorherigen Teilnehmer- bzw. Mitarbeitergebühren löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 53, 54)

	-- Jetzt den regulären Freizeitpreis ermitteln
	SET @intFZ_Preis = ( SELECT	FZ_Preis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
	
	-- Den regulären Freizeitpreis als Buchung für die Anmeldung eintragen
	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 51, NULL, @dDatum, @intFZ_Preis, 'Teilnehmergebühren', NULL, NULL, @intBenutzer_ID,0
		
				-- Logeintrag für die Freizeitanmeldung generieren
		SET @strLogPersFZ_Hinweis = 'Änderung aufgrund neuer / geänderter Teilnehmergebühren in Höhe von ' + CONVERT(nvarchar, @intFZ_Preis) + ' Euro für die Freizeit.'
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Teilnehmergebühren automatisch eingetragen', 51, @strLogPersFZ_Hinweis, @intBenutzer_ID, 0
		END
		ELSE
		BEGIN
		
		-- Nullbuchung für die TN-Gebühren erzeugen -- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 51, NULL, @dDatum, NULL, 'Teilnehmergebühren', NULL, NULL, @intBenutzer_ID,0

		-- Logeintrag für die Freizeitanmeldung generieren
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Teilnehmergebühren zurückgesetzt', 54, 'Ein zuvor vorhander TN-Preis der Freizeit wurde auf 0 gestellt. Ggf. vorher eingetragene Gebühren wurden gelöscht', @intBenutzer_ID, 0
		END


	END


-- Bei einem Mitarbeiter wird automatisch ein neuer Mitarbeiterpreis der Freizeit eingetragen
IF	@intÄnderungsart = 54

	BEGIN

	-- Alle vorherigen Teilnehmer- bzw. Mitarbeitergebühren löschen
	DELETE FROM		Buchungen
	WHERE			PersFZ_ID = @intPersFZ_ID
				AND	BUA_ID IN (51, 53, 54)

		-- Jetzt den regulären Freizeitpreis ermitteln
	SET @intFZ_Preis = ( SELECT	FZ_Mitarbeiterpreis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
	
	-- Den regulären Freizeitpreis als Buchung für die Anmeldung eintragen
	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Zuletzt geändert am: 24.01.2020
		EXEC @intBU_ID = Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 54, NULL, @dDatum, @intFZ_Preis, 'Mitarbeitergebühren', NULL, NULL, @intBenutzer_ID, 0

		-- Logeintrag für die Freizeitanmeldung generieren
		SET @strLogPersFZ_Hinweis = 'Änderung aufgrund neuer / geänderter Mitarbeitergebühren in Höhe von ' + CONVERT(nvarchar, @intFZ_Preis) + ' Euro für die Freizeit.'
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Mitarbeitergebühren automatisch eingetragen', 54, @strLogPersFZ_Hinweis, @intBenutzer_ID, 0

		END
		ELSE
		BEGIN
		SET @intBU_ID = -1

		-- Logeintrag für die Freizeitanmeldung generieren
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Mitarbeitergebühren zurückgesetzt', 54, 'Ein zuvor vorhander Mitarbeiterpreis der Freizeit wurde auf 0 gestellt. Ggf. vorher eingetragene Gebühren wurden gelöscht', @intBenutzer_ID, 0
		END

	END









SELECT @intBU_ID AS BU_ID


RETURN

GO
