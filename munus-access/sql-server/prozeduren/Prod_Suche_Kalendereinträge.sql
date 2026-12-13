USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Kalendereinträge]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Kalendereinträge] 
           
		@intAufrufart					int				= 1,
		@strKal_Titel					nvarchar(100)	= NULL,
		@dKal_Beginn_von				datetime		= NULL,
		@dKal_Beginn_bis				datetime		= NULL,
		@dKal_Ende_von					datetime		= NULL,
		@dKal_Ende_bis					datetime		= NULL,
		@intKal_Typ						int				= NULL,
		@intPers_ID						int				= NULL
		


AS

-- Aufrufart 1: Kalendereinträge im Hauptmenü und im Person Menü (Reiter Termine)
--   @strKal_Titel	Suchbegriff, gesucht in Titel, Ort und Beschreibung (Teilwort; * und % als Platzhalter)
--   @intKal_Typ	Typ aus Katalog 45
--   @intPers_ID	nur Einträge, die mit dieser Person verknüpft sind (und ihr Geburtstag)
-- Datum und Uhrzeit werden als datetime geliefert (siehe Prod_Aufruf_Kalender).
--
-- Zeilenart:	1 Eintrag (ohne Zeitraum auch eine Serie als eine Zeile, mit Kal_Serie_Text)
--				2 Termin einer Serie im Zeitraum (Kal_Beginn_Datum = Tag des Termins)
--				3 Geburtstag einer Person mit Pers_Geburtstag_Kalender = 1 (Kal_ID leer, Pers_ID gesetzt;
--				  nur ohne Typ-Filter)
-- Mit Zeitraum (Beginn von und/oder bis) werden Serien und Geburtstage in die einzelnen Termine
-- aufgelöst; fehlt eine Grenze, gilt für sie ein Jahr ab der anderen Grenze.

SET NOCOUNT ON


DECLARE	@strSuche	nvarchar(110),
		@bZeitraum	bit,
		@dVon		date,
		@dBis		date

IF	LTRIM(RTRIM(ISNULL(@strKal_Titel, ''))) = ''
	SET	@strSuche = NULL
ELSE
	SET	@strSuche = N'%' + REPLACE(LTRIM(RTRIM(@strKal_Titel)), N'*', N'%') + N'%'

SET	@bZeitraum = CASE WHEN @dKal_Beginn_von IS NULL AND @dKal_Beginn_bis IS NULL THEN 0 ELSE 1 END
SET	@dVon = ISNULL(CAST(@dKal_Beginn_von AS date), DATEADD(year, -1, CAST(@dKal_Beginn_bis AS date)))
SET	@dBis = ISNULL(CAST(@dKal_Beginn_bis AS date), DATEADD(year, 1, CAST(@dKal_Beginn_von AS date)))



IF	@intAufrufart = 1
	
	BEGIN

	;WITH	Termine AS (
				-- Einzeltermine; ohne Zeitraum auch Serien als eine Zeile
				SELECT	K.Kal_ID, 1 AS Zeilenart, K.Kal_Beginn_Datum AS Beginn, K.Kal_Ende_Datum AS Ende
				FROM	dbo.Kalender K
				WHERE	K.Kal_aktuell = 1
					AND	(K.Kal_Serie = 0 OR @bZeitraum = 0)

				UNION ALL

				-- Termine der Serien im Zeitraum
				SELECT	T.Kal_ID, 2, T.Termin_Beginn, T.Termin_Ende
				FROM	dbo.Kalender_Serientermine(@dVon, @dBis) T
				WHERE	@bZeitraum = 1),

			Z10 AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS Z (n)),

			Jahre AS (SELECT A.n + 10 * B.n + 100 * C.n AS n FROM Z10 A CROSS JOIN Z10 B CROSS JOIN Z10 C),

			Geburtstage AS (
				SELECT	P.Pers_ID, P.Pers_Vorname, P.Pers_Nachname, CAST(P.Pers_Geburtsdatum AS date) AS Geburtsdatum,
						CASE WHEN @bZeitraum = 1
							THEN DATEADD(year, YEAR(@dVon) + J.n - YEAR(P.Pers_Geburtsdatum), CAST(P.Pers_Geburtsdatum AS date))
							ELSE CAST(P.Pers_Geburtsdatum AS date) END AS Termin
				FROM	dbo.Personen P
						INNER JOIN
						Jahre J		ON	J.n <= CASE WHEN @bZeitraum = 1 THEN YEAR(@dBis) - YEAR(@dVon) ELSE 0 END
				WHERE	P.Pers_Geburtstag_Kalender = 1
					AND	P.Pers_Status = 1
					AND	P.Pers_Geburtsdatum IS NOT NULL
					AND	@intKal_Typ IS NULL
					AND	(@intPers_ID IS NULL OR P.Pers_ID = @intPers_ID))


	SELECT	Kal.Kal_ID, T.Zeilenart, CAST(NULL AS int) AS Pers_ID,
			Kal.Kal_Titel, Kal.Kal_Typ, K45.Kat_Klartext AS Kal_Typ_Klartext, Kal.Kal_Ort,
			CAST(T.Beginn AS datetime) AS Kal_Beginn_Datum, 
			CAST(CAST(Kal.Kal_Beginn_Zeit AS time(0)) AS datetime) AS Kal_Beginn_Zeit, 
			CAST(T.Ende AS datetime) AS Kal_Ende_Datum, 
			CAST(CAST(Kal.Kal_Ende_Zeit AS time(0)) AS datetime) AS Kal_Ende_Zeit, 
			Kal.Kal_Ganzer_Tag, Kal.Kal_unscharf, Kal.Kal_Serie,
			CASE WHEN Kal.Kal_Serie = 1 THEN dbo.Kalender_Serie_Text(Kal.Kal_ID) END AS Kal_Serie_Text,
			(	SELECT	STRING_AGG(CAST(P.Pers_Vorname + N' ' + P.Pers_Nachname AS nvarchar(MAX)), N', ')
							WITHIN GROUP (ORDER BY P.Pers_Nachname, P.Pers_Vorname)
				FROM	dbo.KalVerknüpfung KV
						INNER JOIN
						dbo.Personen P	ON	P.Pers_ID = KV.Pers_ID
				WHERE	KV.Kal_ID = Kal.Kal_ID
					AND	KV.KalVer_inaktuell = 0
			) AS Personen

	FROM	Termine T

			INNER JOIN
			dbo.Kalender Kal		ON	Kal.Kal_ID = T.Kal_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte K45	ON	K45.Kat_Schlüssel = 45
									AND	K45.Kat_Wert = Kal.Kal_Typ

	WHERE	(	@strSuche IS NULL
				OR	Kal.Kal_Titel LIKE @strSuche
				OR	Kal.Kal_Ort LIKE @strSuche
				OR	Kal.Kal_Beschreibung LIKE @strSuche)
			AND	(T.Beginn >= @dKal_Beginn_von OR @dKal_Beginn_von IS NULL)
			AND	(T.Beginn <= @dKal_Beginn_bis OR @dKal_Beginn_bis IS NULL)
			AND	(T.Ende >= @dKal_Ende_von OR @dKal_Ende_von IS NULL)
			AND	(T.Ende <= @dKal_Ende_bis OR @dKal_Ende_bis IS NULL)
			AND	(Kal.Kal_Typ = @intKal_Typ OR @intKal_Typ IS NULL)
			AND	(	@intPers_ID IS NULL
				OR	EXISTS (SELECT 1 FROM dbo.KalVerknüpfung KV 
							WHERE KV.Kal_ID = Kal.Kal_ID AND KV.Pers_ID = @intPers_ID AND KV.KalVer_inaktuell = 0))

	UNION ALL

	SELECT	NULL, 3, G.Pers_ID,
			CAST(N'Geburtstag ' + ISNULL(G.Pers_Vorname + N' ', N'') + ISNULL(G.Pers_Nachname, N'')
				+ CASE WHEN @bZeitraum = 1 THEN N' (' + CAST(DATEDIFF(year, G.Geburtsdatum, G.Termin) AS nvarchar(5)) + N')' ELSE N'' END
				AS nvarchar(100)),
			NULL, N'Geburtstag', NULL,
			CAST(G.Termin AS datetime), NULL, CAST(G.Termin AS datetime), NULL,
			CAST(1 AS bit), CAST(0 AS bit), CAST(1 AS bit),
			N'jährlich am ' + CONVERT(nvarchar(6), G.Geburtsdatum, 104),
			ISNULL(G.Pers_Vorname + N' ', N'') + ISNULL(G.Pers_Nachname, N'')

	FROM	Geburtstage G

	WHERE	(	@strSuche IS NULL
				OR	N'Geburtstag' LIKE @strSuche
				OR	G.Pers_Vorname LIKE @strSuche
				OR	G.Pers_Nachname LIKE @strSuche)
			AND	(G.Termin >= @dKal_Beginn_von OR @dKal_Beginn_von IS NULL)
			AND	(G.Termin <= @dKal_Beginn_bis OR @dKal_Beginn_bis IS NULL)
			AND	(G.Termin >= @dKal_Ende_von OR @dKal_Ende_von IS NULL)
			AND	(G.Termin <= @dKal_Ende_bis OR @dKal_Ende_bis IS NULL)
			AND	(@bZeitraum = 0 OR G.Termin > G.Geburtsdatum)

	END





RETURN
GO
