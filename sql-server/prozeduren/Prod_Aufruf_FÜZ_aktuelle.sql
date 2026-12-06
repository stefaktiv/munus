USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FÜZ_aktuelle]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_FÜZ_aktuelle] 
           
	


AS  



SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum,
			FÜZ_ID, FÜZ_Ausstellungsdatum, FÜZ_eingesehen_am, FÜZ_eingesehen_durch
				   
FROM		dbo.Personen P
			
			INNER JOIN
			dbo.Führungszeugnisse FÜZ	ON P.Pers_ID = FÜZ.Pers_ID
		   
WHERE		DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
		AND FÜZ_72a_Abs1_SGB_8 = 0




RETURN





GO
