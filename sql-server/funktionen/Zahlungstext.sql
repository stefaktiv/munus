USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Zahlungstext]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Zahlungstext] (@intPersFZ_ID	INT)


RETURNS NVARCHAR(MAX)


AS

BEGIN


DECLARE @intTN_Gebühren				money
DECLARE @intTN_Gebühren_Extra		money
DECLARE @intTN_Gebühren_Gesamt		money
DECLARE @intBezahlter_Betrag		money
DECLARE @bPersFZ_Rabattberechtigt	bit
DECLARE @intRabatt					money
DECLARE	@intOffene_Restzahlung		money
DECLARE @intFZ_ID					int
DECLARE @dFZ_Beginn					datetime
DECLARE @intFZ_Anzahlung			money
DECLARE @intOffeneAnzahlung			money
DECLARE @intFZ_Preis				money
DECLARE @intPreis_ohne_Anzahlung	money
DECLARE @intTage_bis_FZ_Beginn		int
DECLARE @strPers_Vorname			nvarchar(50)
DECLARE @strPers_Nachname			nvarchar(50)
DECLARE @strAusgabetext				nvarchar(MAX)



SELECT	@intTN_Gebühren				=	ISNULL(TN_Gebühren, 0), 
		@intTN_Gebühren_Extra		=	ISNULL(TN_Gebühren_Extra, 0),
		@intTN_Gebühren_Gesamt		=	ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0),
		@intBezahlter_Betrag		=	ISNULL(Bezahlter_Betrag, 0),
		@bPersFZ_Rabattberechtigt	=	(CASE WHEN Rabatt > 0 then 1 ELSE 0 END), 
		@intRabatt					=	ISNULL(Rabatt, 0),
		@intOffene_Restzahlung		=	(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)), 
		@intFZ_ID					=	F.FZ_ID, 
		@dFZ_Beginn					=	FZ_Beginn, 
		@intFZ_Anzahlung			=	ISNULL(FZ_Anzahlung, 0), 
		@intOffeneAnzahlung			=	(CASE WHEN ISNULL(FZ_Anzahlung, 0) > ISNULL(Bezahlter_Betrag, 0) THEN ISNULL(FZ_Anzahlung, 0) - ISNULL(Bezahlter_Betrag, 0) ELSE 0 END),
		@intFZ_Preis				=	ISNULL(FZ_Preis, 0), 
		@intPreis_ohne_Anzahlung	=	ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - FZ_Anzahlung,
		@intTage_bis_FZ_Beginn		=	(CASE WHEN (DATEDIFF(dd , { fn NOW() } , FZ_Beginn)) > 0 THEN DATEDIFF(dd , { fn NOW() } , FZ_Beginn) ELSE 0 END), 
		@strPers_Vorname			=	Pers_Vorname, 
		@strPers_Nachname			=	Pers_Nachname

FROM	PersFZ PFZ

		INNER JOIN
		Personen P ON P.Pers_ID = PFZ.Pers_ID

		INNER JOIN
		Freizeiten F ON F.FZ_ID = PFZ.FZ_ID	

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
			FROM		Buchungen
			WHERE		BUA_ID IN (11, 111)
			GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
			FROM		Buchungen
			WHERE		BUA_ID = 51
			GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
			FROM		Buchungen
			WHERE		BUA_ID = 52
			GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
			FROM		Buchungen
			WHERE		BUA_ID > 150
			GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID
										
		WHERE	PFZ.PersFZ_ID = @intPersFZ_ID 


		


-- Falls der Preis auf Null reduziert ist, aussteigen
IF	@bPersFZ_Rabattberechtigt = 1 AND (@intTN_Gebühren + @intTN_Gebühren_Extra + @intRabatt) = 0
	BEGIN
	SET @strAusgabetext = ''
	RETURN @strAusgabetext
	END


-- Falls die Anzahlung kleiner ausfällt als der zu zahlende Betrag, dann anpassen
IF	@intFZ_Anzahlung	>=	@intOffene_Restzahlung
	BEGIN

	IF	@intOffene_Restzahlung > 0
		BEGIN
		SET @intFZ_Anzahlung = @intOffene_Restzahlung
		END

	END

	


-- Freizeitbeginn in über 30 Tagen
IF	@intTage_bis_FZ_Beginn > 30
	BEGIN
	
	-- Falls eine Anzahlung erwartet wird, den Text dafür zusammenstellen
	IF	@intFZ_Anzahlung > 0 AND @intBezahlter_Betrag < @intFZ_Anzahlung 
		BEGIN
		SET @strAusgabetext =	'Die Anzahlung von ' + dbo.Geldbetrag(@intFZ_Anzahlung - @intBezahlter_Betrag) + 
								' € muss bis zum ' + CONVERT(nvarchar, GETDATE() + 7, 104) + ' überwiesen werden. ' +
					            'Ansonsten behält sich der Verband vor, den Freizeitplatz anderweitig zu vergeben.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
		END
		
		-- Es wird keine Anzahlung erwartet
		ELSE
		BEGIN
		SET @strAusgabetext =	''
		END


	-- Jetzt prüfen, ob eine Restzahlung fällig ist
	IF	@intPreis_ohne_Anzahlung > 0 AND @intOffene_Restzahlung > 0
		BEGIN
		
		-- Wenn eine Anzahlung erwartet wird und diese noch nicht bezahlt ist, Text entsprechend für die Restzahlung wählen
		IF	@intFZ_Anzahlung > 0 AND @intOffeneAnzahlung > 0
			BEGIN
			SET @strAusgabetext =	@strAusgabetext +	'Bitte überweise entsprechend den Freizeitbedingungen den restlichen ' + 
														'Teilnehmerbetrag von ' + dbo.Geldbetrag(@intPreis_ohne_Anzahlung) +
														' € bis spätestens ' + CONVERT(nvarchar, @dFZ_Beginn -20, 104) + ' auf das unten ' +
														'angegebene Konto. Natürlich kannst Du auch gleich den Gesamtbetrag in Höhe von ' +
														dbo.Geldbetrag(@intOffene_Restzahlung) + ' € überweisen. ' +
														'Dadurch verringert sich der Verwaltungsaufwand für uns.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
														'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
														'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
														' - TN ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
														'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird.'
			END
			
			-- Eine Anzahlung ist gar nicht nötig oder die Anzahlung wurde bereits bezahlt
			ELSE
			BEGIN

			SET @strAusgabetext =	'Bitte überweise entsprechend den Freizeitbedingungen den ' + 
									'Teilnehmerbetrag von ' + dbo.Geldbetrag(@intOffene_Restzahlung) +
									' € bis spätestens ' + CONVERT(nvarchar, @dFZ_Beginn -20, 104) + ' auf das unten angegebene Konto.' +
									CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
									'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
									'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
									' - TN ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
									'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird.'

			END


		END
		ELSE
		BEGIN
		SET @strAusgabetext =	@strAusgabetext + ''
		END
	
	RETURN @strAusgabetext
	END




-- Freizeitbeginn zwischen 20 und 30 Tagen
IF	@intTage_bis_FZ_Beginn >= 20 AND @intTage_bis_FZ_Beginn <= 30
	BEGIN
	IF	@intOffene_Restzahlung > 0
		BEGIN
		SET @strAusgabetext =	'Bitte überweise entsprechend den Freizeitbedingungen den gesamten ' + 
								'Teilnehmerbetrag von ' + dbo.Geldbetrag(@intOffene_Restzahlung) + ' € bis spätestens ' +
								CONVERT(nvarchar, @dFZ_Beginn -20, 104)  + ', auf das rechts unten angegebene Konto.' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
								'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
								'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
								' - TN ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
								'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird.'
		RETURN @strAusgabetext
		END
		ELSE
		BEGIN
		SET @strAusgabetext =	''
		RETURN @strAusgabetext
		END
	END



-- Freizeitbeginn unter 20 Tagen oder Fehler
IF	@intOffene_Restzahlung > 0
	BEGIN
	SET @strAusgabetext =	'Bitte überweise entsprechend den Freizeitbedingungen den gesamten ' + 
							'Teilnehmerbetrag von ' + dbo.Geldbetrag(@intOffene_Restzahlung) + ' € umgehend ' +
							'auf das rechts unten angegebene Konto.' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
							'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
							' - TN ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
							'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird.'
	END
	ELSE
	BEGIN
	SET @strAusgabetext =	''
	END





RETURN @strAusgabetext


END



GO
