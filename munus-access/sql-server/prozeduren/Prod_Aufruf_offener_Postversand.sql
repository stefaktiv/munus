USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_offener_Postversand]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_offener_Postversand]
           
@dAbrufdatum	datetime		= NULL
		

AS


SELECT		Pers_Nachname, Pers_Vorname, FZ_Titel, FZ_Ort, FZ_Beginn, PFZ.PersFZ_ID, 
			DATEDIFF(dd, PersFZ_Teilnahmebestätigung_Datum, { fn NOW() }) AS TageSeitAnmeldung,
			(CASE WHEN ISNULL(Bezahlter_Betrag, 0) > 0 THEN 1 ELSE 0 END) AS Betrag_bezahlt

FROM		PersFZ PFZ

			INNER JOIN
			Personen P	ON	PFZ.Pers_ID = P.Pers_ID 
		
			INNER JOIN
			Freizeiten F ON PFZ.FZ_ID = F.FZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID
			)	AS BB		ON BB.PersFZ_ID = PFZ.PersFZ_ID

WHERE		FZ_Beginn >= { fn NOW() }
		AND PersFZ_Status_Person < 300 
		AND	PersFZ_Absage = 0
		AND	PersFZ_Stornierung = 0
		AND	PersFZ_Warteliste = 0
		AND PersFZ_Teilnahmebestätigung_per_Post = 0 
		AND PersFZ_Teilnahmebestätigung_Emailrückmeldung = 0 
		AND FZ_Art <> 2000
		AND DATEDIFF(dd, PersFZ_Teilnahmebestätigung_Datum, { fn NOW() }) > 14



RETURN





GO
