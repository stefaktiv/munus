USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FÜZ_offene_FZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_FÜZ_offene_FZ] 
           

@intVER_ID				int
	


AS  



SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht, 

            (	SELECT	MAX(LogFÜZ_ID) 
				FROM	dbo.LogFÜZ 
				WHERE		Pers_ID = P.Pers_ID 
						AND	LogFÜZ_Art = 5 
						AND	DATEDIFF(dd, dbo.LogFÜZ.LogFÜZ_Datum, GETDATE()) < 21 ) AS Anforderung,
			
			MAX(FÜZ_Ausstellungsdatum) AS FÜZ_Datum_letztes,
			(DATEDIFF(dd, MAX(FÜZ_Ausstellungsdatum), GETDATE())) AS FÜZ_Tage_seit_letztem,
			ISNULL(1825 - (DATEDIFF(dd, MAX(FÜZ_Ausstellungsdatum), GETDATE())), 0) AS Restlaufzeit,
			(DATEDIFF(dd, GETDATE(), MIN(FZ_Beginn))) AS FÜZ_Tage_bis_nächste_FZ
			   
FROM		dbo.Personen P			
			
			INNER JOIN
			dbo.PersFZ PFZ				ON		P.Pers_ID = PFZ.Pers_ID 
			
			INNER JOIN
			dbo.Freizeiten F			ON		PFZ.FZ_ID = F.FZ_ID 
			
			LEFT OUTER JOIN
			dbo.Führungszeugnisse FÜZ	ON		P.Pers_ID = FÜZ.Pers_ID 
			
			LEFT OUTER JOIN
			dbo.LogFÜZ LFZ				ON		P.Pers_ID = LFZ.Pers_ID 
											AND	F.FZ_ID = LFZ.FZ_ID 
											AND	LogFÜZ_Art = 7
		   
WHERE		PersFZ_Absage = 0 
		AND	PersFZ_Stornierung = 0 
		AND	PersFZ_Status_Person >= 300 
		AND	FZ_Führungszeugnis_erforderlich = 1 
		AND	Pers_Freizeitsperre = 0
		AND	FZ_Beginn > GETDATE() 
		AND	(LogFÜZ_Art <> 7 OR LogFÜZ_Art IS NULL) 
		AND	P.Pers_ID NOT IN	(		SELECT	P.Pers_ID 
										FROM	dbo.Personen P 
												
												INNER JOIN 
												dbo.Führungszeugnisse FÜZ		ON		P.Pers_ID = FÜZ.Pers_ID
										WHERE		DATEDIFF(dd, FÜZ.FÜZ_Ausstellungsdatum, GETDATE()) < 1460 
												AND	FÜZ_72a_Abs1_SGB_8 = 0
								)


GROUP BY	P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht



RETURN





GO
