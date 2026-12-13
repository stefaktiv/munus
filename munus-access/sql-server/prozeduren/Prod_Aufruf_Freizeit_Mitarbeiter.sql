USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Mitarbeiter] 
           
@intFZ_ID		int
		


AS  





SELECT		PFZ.PersFZ_ID, PFZ.Pers_ID, PFZ.FZ_ID, PersFZ_TN_anwesend,
			PFZ.PersFZ_Freizeitleiter, PFZ.PersFZ_Kassierer, PFZ.PersFZ_Materialwart, PFZ.PersFZ_Küche, 
			(CASE WHEN PFZ.PersFZ_Absage = 1 OR PFZ.PersFZ_Stornierung = 1 THEN 1 ELSE 0 END) AS StorniertOderAbgesagt,
			P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, P.Pers_Geschlecht,
			(	SELECT			Count(*) 
				FROM			dbo.PersFZ 
				WHERE			FZ_ID = @intFZ_ID
						AND		PersFZ_Status_Person >= 300
						AND		PersFZ_Stornierung = 0
			) AS MA_Anzahl, Pers_Status

FROM		dbo.Personen P
 
			INNER JOIN
			dbo.PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID

WHERE				FZ_ID = @intFZ_ID
			AND		PFZ.PersFZ_Status_Person >= 300

RETURN






GO
