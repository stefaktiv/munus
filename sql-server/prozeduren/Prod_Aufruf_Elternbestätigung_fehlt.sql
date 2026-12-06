USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Elternbestätigung_fehlt]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Elternbestätigung_fehlt] 
           

AS

SET NOCOUNT ON


SELECT	F.FZ_ID, FZ_Art, FZ_Beginn, FZ_Titel, PersFZ_ID, PersFZ_Status_Person, PersFZ_Elternbestätigung_angefordert_am,
		P.Pers_ID, Pers_Nachname, Pers_Vorname, 
		(DATEDIFF(YY, Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_in_Jahren,
		(CASE WHEN ISDATE(PersFZ_Elternbestätigung_angefordert_am) = 1 THEN 1 ELSE 0 END) AS EB_angefordert, 
        DATEDIFF(dd, { fn NOW() }, FZ_Beginn) AS Tage_bis_Freizeitbeginn,
		DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) AS Tage_seit_Anmeldung

FROM	PersFZ PFZ

		INNER JOIN 
		Personen P		ON P.Pers_ID = PFZ.Pers_ID 
			
		INNER JOIN
		Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID


WHERE		(DATEDIFF(YY, Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) < 18
		AND	PersFZ_Absage = 0
		AND PersFZ_Stornierung = 0
		AND PersFZ_Warteliste = 0
		AND PersFZ_Elternbestätigung = 0
		AND (DATEDIFF(dd, FZ_Beginn, { fn NOW() })) < 1
			
ORDER BY FZ_Beginn, FZ_Titel, Pers_Nachname, Pers_Vorname


OPTION (RECOMPILE)



RETURN



GO
