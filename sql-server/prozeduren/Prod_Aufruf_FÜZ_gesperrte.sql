USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FÜZ_gesperrte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_FÜZ_gesperrte] 
           

@intVER_ID				int
	

AS


SELECT		dbo.Personen.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht, Max(FÜZ_ID) as FÜZ_ID
			   
FROM		[Personen] INNER JOIN
			[Führungszeugnisse] ON dbo.Personen.Pers_ID = dbo.Führungszeugnisse.Pers_ID
		   
WHERE		FÜZ_72a_Abs1_SGB_8 <> 0

GROUP BY	dbo.Personen.Pers_ID, dbo.Personen.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht



RETURN






GO
