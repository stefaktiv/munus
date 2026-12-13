USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Teilnehmer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Teilnehmer] 
           
@intFZ_ID		int
		



AS  




SELECT		PFZ.PersFZ_ID, PFZ.Pers_ID, PFZ.FZ_ID, PersFZ_Warteliste, PersFZ_TN_anwesend,
			(CASE WHEN Anzahl_Rabatte > 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt,
			(CASE WHEN PFZ.PersFZ_Status_Person BETWEEN 200 AND 299 THEN 1 ELSE 0 END) AS BP,
			(CASE WHEN PFZ.PersFZ_Absage = 1 OR PFZ.PersFZ_Stornierung = 1 THEN 1 ELSE 0 END) AS StorniertOderAbgesagt,
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Pers_Status

FROM		dbo.Personen P 
			
			INNER JOIN
			dbo.PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.IS_Anmeldungen_Buchungen_Rabatte RA		WITH(NOEXPAND)		ON 	RA.PersFZ_ID = PFZ.PersFZ_ID

WHERE				FZ_ID = @intFZ_ID
			AND		PersFZ_Status_Person < 300


RETURN



GO
