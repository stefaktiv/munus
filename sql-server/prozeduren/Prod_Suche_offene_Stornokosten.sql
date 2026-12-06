USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_offene_Stornokosten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_offene_Stornokosten] 
         

AS

SET NOCOUNT ON


SELECT	FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PersFZ_ID, PersFZ_Status_Person, 
		PersFZ_Stornokosten, PersFZ_Storno_offener_Betrag, PersFZ_Gesamtzahlung, 
		Pers_ID, Pers_Nachname, Pers_Vorname, Tage_seit_Stornierung, Tage_seit_Bestätigung, 
		Freizeitbeginn_in_Vergangenheit

		FROM

		(

		SELECT		F.FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PFZ.PersFZ_ID, PersFZ_Status_Person, 
					ISNULL(Stornogebühren, 0) AS PersFZ_Stornokosten, 
					CASE WHEN PersFZ_Stornierung = 1 THEN (ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Storno, 0) - ISNULL(Bezahlter_Betrag, 0)) ELSE 0 END AS PersFZ_Storno_offener_Betrag, 
					ISNULL(Bezahlter_Betrag, 0) + ISNULL(Bezahlter_Storno, 0) AS PersFZ_Gesamtzahlung, 
					P.Pers_ID, Pers_Nachname, Pers_Vorname, DATEDIFF(dd, PersFZ_Stornierung_am, { fn NOW() }) AS Tage_seit_Stornierung, 
					DATEDIFF(dd, PersFZ_Stornierung_bestätigt_am, { fn NOW() }) AS Tage_seit_Bestätigung, 
					CASE WHEN (DATEDIFF(dd, FZ_Beginn, { fn NOW() })) > 1 THEN - 1 ELSE 0 END AS Freizeitbeginn_in_Vergangenheit

		FROM		PersFZ PFZ
			
					INNER JOIN
					Personen P ON PFZ.Pers_ID = P.Pers_ID 
		
					INNER JOIN
					Freizeiten F ON PFZ.FZ_ID = F.FZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Storno
						FROM		Buchungen
						WHERE		BUA_ID IN (13, 113)
						GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
						FROM		Buchungen
						WHERE		BUA_ID = 53
						GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
						FROM		Buchungen
						WHERE		BUA_ID IN (11, 111)
						GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

		WHERE		PersFZ_Status_Person < 300
				AND	FZ_Art = 1000
				AND PersFZ_Absage = 0 
				AND PersFZ_Stornierung = 1 
				AND PersFZ_Warteliste = 0 

		) AS TEMP 

WHERE	PersFZ_Storno_offener_Betrag > 0



RETURN




GO
