USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Begleitpersonen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Begleitpersonen] 
           

@intFZ_ID		int
		


AS  



DECLARE	@intFZ_Status	int



-- Zuerst den Status der Freizeit feststellen
SELECT	@intFZ_Status	=	(	SELECT FZ_Status FROM dbo.Freizeiten WHERE FZ_ID = @intFZ_ID	)



SELECT		FZ.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, Email_ID, Email_Adresse

FROM		dbo.Freizeiten AS FZ 

			INNER JOIN
			dbo.PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID 
			
			INNER JOIN
			dbo.Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
			LEFT OUTER JOIN
			dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

WHERE		PFZ.PersFZ_Status_Person BETWEEN 200 AND 299 
		AND	PFZ.PersFZ_Warteliste = 0 
		AND	(PFZ.PersFZ_Absage = 0 OR @intFZ_Status = 5)
		AND	PFZ.PersFZ_Stornierung = 0 
		AND	FZ.FZ_ID = @intFZ_ID 




RETURN





GO
