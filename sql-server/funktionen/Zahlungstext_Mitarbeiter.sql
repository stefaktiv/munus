USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Zahlungstext_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Zahlungstext_Mitarbeiter] (@intPersFZ_ID	int)


RETURNS NVARCHAR(MAX)


AS

BEGIN


DECLARE @intTN_Gebühren				money
DECLARE @intTN_Gebühren_Extra		money
DECLARE @intBezahlter_Betrag		money
DECLARE @bPersFZ_Rabattberechtigt	bit
DECLARE @intRabatt					money
DECLARE	@intOffene_Restzahlung		money
DECLARE @intFZ_ID					int
DECLARE @dFZ_Beginn					datetime
DECLARE @intFZ_MA_Preis				money
DECLARE @intTage_bis_FZ_Beginn		int
DECLARE @strPers_Vorname			nvarchar(50)
DECLARE @strPers_Nachname			nvarchar(50)
DECLARE @strAusgabetext				nvarchar(MAX)



SELECT	@intTN_Gebühren				=	ISNULL(TN_Gebühren, 0), 
		@intTN_Gebühren_Extra		=	ISNULL(TN_Gebühren_Extra, 0), 
		@intBezahlter_Betrag		=	ISNULL(Bezahlter_Betrag, 0),
		@bPersFZ_Rabattberechtigt	=	(CASE WHEN Rabatt > 0 then 1 ELSE 0 END), 
		@intRabatt					=	Rabatt,
		@intOffene_Restzahlung		=	(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)), 
		@intFZ_ID					=	F.FZ_ID, 
		@dFZ_Beginn					=	FZ_Beginn, 
		@intFZ_MA_Preis				=	FZ_Mitarbeiterpreis, 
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
			WHERE		BUA_ID = 54
			GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
			FROM		Buchungen
			WHERE		BUA_ID = 55
			GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
			FROM		Buchungen
			WHERE		BUA_ID > 150
			GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID
										
		WHERE	PFZ.PersFZ_ID = @intPersFZ_ID 


		


-- Fall der Preis auf Null reduziert ist, aussteigen
IF	@bPersFZ_Rabattberechtigt = 1 AND (@intTN_Gebühren + @intTN_Gebühren_Extra + @intRabatt) = 0
	BEGIN
	SET @strAusgabetext = ''
	RETURN @strAusgabetext
	END
	

	
-- Wenn keine Restzahlung mehr fällig ist, Leerwert zurückgeben
IF	@intOffene_Restzahlung = 0 OR @intOffene_Restzahlung < 0
	BEGIN
	SET @strAusgabetext = ''
	END


-- Eine Restzahlung ist fällig - der Wert entspricht dem regulären Mitarbeiterpreis
IF	@intOffene_Restzahlung > 0 AND @intOffene_Restzahlung = @intFZ_MA_Preis
	BEGIN

	SET @strAusgabetext =	'Bei dieser Freizeit gibt es einen Mitarbeiterbetrag in Höhe von ' + dbo.Geldbetrag(@intFZ_MA_Preis) + ' €. ' +
							'Bitte überweise den Betrag bis spätestens ' + CONVERT(nvarchar, @dFZ_Beginn -20, 104) + ' auf das unten angegebene Konto. ' +
							'Eine frühere Überweisung hilft uns bei der Abwicklung.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
							'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
							' - Mitarbeiter ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
							'Falls Deine Anmeldung zusammen mit anderen Mitarbeitern / Teilnehmern erfolgt ist, bitten wir darum, dass jeder Mitarbeiterbetrag einzeln überwiesen wird.'

	END



-- Eine Restzahlung ist fällig - der Wert entspricht nicht dem regulären Mitarbeiterpreis
IF	@intOffene_Restzahlung > 0 AND @intOffene_Restzahlung <> @intFZ_MA_Preis
	BEGIN

	SET @strAusgabetext =	'Der Mitarbeiterbetrag mit den Optionen, die Du für diese Maßnahme ausgewählt hast, beträgt ' + dbo.Geldbetrag(@intOffene_Restzahlung) +
							' €. Wie sich die Summe zusammensetzt, findest Du in der Aufstellung im Anhang. ' + 
							'Bitte überweise den noch offenen Betrag bis spätestens ' + CONVERT(nvarchar, @dFZ_Beginn -20, 104) + ' auf das unten angegebene Konto. ' +
							'Eine frühere Überweisung hilft uns bei der Abwicklung.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'Gib bei der Überweisung als Betreff / Verwendungsgrund folgenden Text ein:' + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
							'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, @intFZ_ID) + 
							' - Mitarbeiter ' + @strPers_Vorname + ' ' + @strPers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
							'Falls Deine Anmeldung zusammen mit anderen Mitarbeitern / Teilnehmern erfolgt ist, bitten wir darum, dass jeder Mitarbeiterbetrag einzeln überwiesen wird.'

	END




RETURN @strAusgabetext


END




GO
