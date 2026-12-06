USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup_Offene_Restzahlung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Dlookup_Offene_Restzahlung] 

	@intPersFZ_ID		int,
	@intAufrufart		int = 1,
	@intBU_ID			int	= NULL



AS  



-- Ruft die ganz normale Berechnung der offenen Restzahlung einer Freizeitanmeldung auf
IF	@intAufrufart = 1

	BEGIN

	SELECT	(ISNULL(Gebühren, 0) + ISNULL(Gebühren_Extra, 0) + ISNULL(Rabatte, 0) - ISNULL(Umsätze, 0)) AS Offene_Restzahlung

	FROM	dbo.PersFZ PFZ

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Umsätze
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (SELECT BUA_ID FROM dbo.Buchungsart WHERE BUA_Kostenvoranschlag = 0)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (51, 53, 54)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (52, 55)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatte
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

	RETURN

	END



-- Bei der Berechnung der offenen Restzahlung soll eine bestimmte Buchung ausgeschlossen werden
IF	@intAufrufart = 2

	BEGIN

	SELECT	(ISNULL(Gebühren, 0) + ISNULL(Gebühren_Extra, 0) + ISNULL(Rabatte, 0) - ISNULL(Umsätze, 0)) AS Offene_Restzahlung

	FROM	dbo.PersFZ PFZ

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Umsätze
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (SELECT BUA_ID FROM dbo.Buchungsart WHERE BUA_Kostenvoranschlag = 0)
						AND	(BU_ID <> @intBU_ID OR @intBU_ID IS NULL)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (51, 53, 54)
						AND	(BU_ID <> @intBU_ID OR @intBU_ID IS NULL)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (52, 55)
						AND	(BU_ID <> @intBU_ID OR @intBU_ID IS NULL)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatte
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
						AND	(BU_ID <> @intBU_ID OR @intBU_ID IS NULL)
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

	RETURN

	END




GO
