USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_offene_Rückzahlung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_offene_Rückzahlung] 
           
		@intAufrufart					int				= 1,
		@bNur_Freizeiten				bit				= NULL,
		@bzukünftige_Freizeiten			bit				= NULL,
		@intFZ_ID						int				= NULL



AS

SET NOCOUNT ON



SELECT	FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PersFZ_ID, PersFZ_Status_Person,
		Pers_ID, Pers_Nachname, Pers_Vorname, Tage_bis_Freizeitbeginn,
		Tage_seit_Anmeldung, Freizeitbeginn_in_Vergangenheit, Offene_Rückzahlung

FROM	(	SELECT	F.FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PFZ.PersFZ_ID, PersFZ_Status_Person, 
					P.Pers_ID, Pers_Nachname, Pers_Vorname, 

					(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Rückzahlung,

				DATEDIFF(dd, { fn NOW() }, FZ_Beginn) AS Tage_bis_Freizeitbeginn,
				DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) AS Tage_seit_Anmeldung, 
				CASE WHEN (DATEDIFF(dd, FZ_Beginn, { fn NOW() })) > 1 THEN - 1 ELSE 0 END AS Freizeitbeginn_in_Vergangenheit

		FROM		dbo.PersFZ PFZ

					INNER JOIN 
					dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID 
			
					INNER JOIN
					dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
	
					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
						FROM		Buchungen
						WHERE		BUA_ID IN (11, 111)
						GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
						FROM		Buchungen
						WHERE		BUA_ID IN (51, 54)
						GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
						FROM		Buchungen
						WHERE		BUA_ID IN (52, 55)
						GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
						FROM		Buchungen
						WHERE		BUA_ID > 150
						GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

		WHERE		(	F.FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	PersFZ_Warteliste = 0

			) AS Unterabfrage


WHERE		Offene_Rückzahlung < 0
		AND (FZ_Art = 1000 OR @bNur_Freizeiten IS NULL)
		AND	(Tage_bis_Freizeitbeginn > 0 OR @bzukünftige_Freizeiten IS NULL)



RETURN
GO
