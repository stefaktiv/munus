USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Buchungen_Summe]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Buchungen_Summe]
           
@intPersFZ_ID		int
		


AS  




SELECT	(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Storno, 0) + 
		 ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0) - ISNULL(Bezahlter_Stornobetrag, 0)) AS Offene_Restzahlung,
		
		(CASE	WHEN FZ_Preis - ISNULL(Rabatt, 0) < FZ_Anzahlung 
		 THEN FZ_Preis - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
		 ELSE FZ_Anzahlung - ISNULL(Bezahlter_Betrag, 0) END) AS Offene_Anzahlung

FROM	dbo.PersFZ PFZ

		INNER JOIN
		dbo.Freizeiten F ON PFZ.FZ_ID = F.FZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (11, 111)
			GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Stornobetrag
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (13, 113)
			GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (51, 52, 54, 55)
			GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Storno
			FROM		dbo.Buchungen
			WHERE		BUA_ID = 53
			GROUP BY	PersFZ_ID) AS TNGS ON TNGS.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
			FROM		dbo.Buchungen
			WHERE		BUA_ID > 150
			GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID


WHERE	PFZ.PersFZ_ID = @intPersFZ_ID



RETURN
GO
