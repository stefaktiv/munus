USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeiten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeiten] 
           

	@intAufrufart		int				= 1,
	@dFZ_Beginn			date			= NULL,
	@dFZ_Ende			date			= NULL,
	@strFZ_Titel		nvarchar(100)	= NULL


AS


-- Liste für den TLA-Versand
IF	@intAufrufart = 1
	
	BEGIN

	SELECT DISTINCT F.FZ_ID, FZ_Titel, FZ_Ort,
		            (SELECT COUNT(*) AS Expr1
			         FROM      dbo.PersFZ
				     WHERE		FZ_ID = F.FZ_ID 
							AND PersFZ_Status_Person < 200 
							AND	PersFZ_Warteliste = 0 
							AND	PersFZ_Absage = 0 
							AND	PersFZ_Stornierung = 0) AS TN_Anzahl

	FROM		Freizeiten F

				LEFT OUTER JOIN
				PersFZ PFZ ON	F.FZ_ID = PFZ.FZ_ID

	WHERE		FZ_Beginn >= @dFZ_Beginn 
			AND FZ_Beginn <= @dFZ_Ende

	END



-- Liste aller FZ-IDs
IF	@intAufrufart = 2
	
	BEGIN
	SELECT		FZ_ID
	FROM		Freizeiten
	ORDER BY	FZ_ID
	END



-- Freizeitliste für Druckmenü (u.a. Freizeitstatistiken)
IF	@intAufrufart = 3
	
	BEGIN

	SELECT	FZ_ID

	FROM	Freizeiten F

	WHERE		(FZ_Beginn >= @dFZ_Beginn OR @dFZ_Beginn IS NULL)
			AND (FZ_Beginn <= @dFZ_Ende OR @dFZ_Ende IS NULL)
			AND	(FZ_Titel LIKE @strFZ_Titel OR @strFZ_Titel IS NULL)

	END


-- Freizeitliste mit Buchungen im angegebenen Zeitraum
IF	@intAufrufart = 4
	
	BEGIN

	SELECT	F.FZ_ID

	FROM	Freizeiten F

			INNER JOIN
			Buchungen BU	ON F.FZ_ID = BU.FZ_ID

			INNER JOIN
			Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

	WHERE		(BU_Datum >= @dFZ_Beginn OR @dFZ_Beginn IS NULL)
			AND (BU_Datum <= @dFZ_Ende OR @dFZ_Ende IS NULL)
			AND	BU.BUA_ID <> 100
			AND BK_ID IS NULL
			AND	BUA_Kostenvoranschlag = 0

	GROUP BY F.FZ_ID

	ORDER BY F.FZ_ID

	END





RETURN




GO
