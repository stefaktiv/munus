USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FÜZ_offene_VER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_FÜZ_offene_VER] 
           

@intVER_ID				int
	


AS  




SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht,
            
			(	SELECT	MAX(LogFüz_ID) 
				FROM	dbo.LogFÜZ LFZ 
				WHERE	LFZ.Pers_ID = P.Pers_ID AND
						LogFÜZ_Art = 5 AND
						DATEDIFF(dd, LogFÜZ_Datum, GETDATE()) < 21 
			) as Anforderung,
			
			MAX(FÜZ_Ausstellungsdatum) AS FÜZ_Datum_letztes,
			(DATEDIFF(dd, MAX(FÜZ_Ausstellungsdatum), GETDATE())) AS FÜZ_Tage_seit_letztem,
			ISNULL(1825 - (DATEDIFF(dd, MAX(FÜZ_Ausstellungsdatum), GETDATE())), 0) AS Restlaufzeit

FROM		dbo.Personen P
			
			INNER JOIN
			dbo.PersVER PG ON P.Pers_ID = PG.Pers_ID 
			
			LEFT OUTER JOIN
			dbo.Führungszeugnisse FÜZ ON P.Pers_ID = FÜZ.Pers_ID 
		   
WHERE		PersVER_aktuell = 1 
		AND	PG.VER_ID = @intVER_ID 
		AND	PersVER_Funktion <> 'Verbands-Scout Jugend' 
		AND PersVER_Funktion <> 'Verbands-Scout Kinder' 
		AND P.Pers_ID NOT IN	(		SELECT	P.Pers_ID 
										FROM	dbo.Personen P 
												
												INNER JOIN 
												dbo.Führungszeugnisse FÜZ		ON		P.Pers_ID = FÜZ.Pers_ID
										WHERE		DATEDIFF(dd, FÜZ.FÜZ_Ausstellungsdatum, GETDATE()) < 1460 
												AND	FÜZ_72a_Abs1_SGB_8 = 0
								)

GROUP BY	PG.VER_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht



RETURN





GO
