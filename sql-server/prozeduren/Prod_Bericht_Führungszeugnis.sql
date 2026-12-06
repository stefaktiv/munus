USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Bericht_Führungszeugnis]
           

@intFZ_ID				int
	

AS


SELECT		F.FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Preis, FZ_Titel, 
			P.Pers_ID, Pers_Vorname, Pers_Nachname, COALESCE(Pers_Geburtsdatum,'') as Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, 
			PersFZ_Freizeitleiter, 
			Tel_ID, Tel_Vorwahl, Tel_Rufnummer, 
			Email_ID, Email_Adresse,
			FÜZ_Ausstellungsdatum, FÜZ_eingesehen_durch,
			(DATEDIFF(dd, MAX(FÜZ_Ausstellungsdatum), GETDATE())) AS FÜZ_Tage_seit_letztem,
			(DATEDIFF(dd, GETDATE(), MIN(FZ_Beginn))) AS FÜZ_Tage_bis_nächste_FZ
			   
FROM		Personen	AS P	

			INNER JOIN
			PersFZ AS PFZ			ON	P.Pers_ID = PFZ.Pers_ID 
			
			INNER JOIN
			Freizeiten AS F			ON	PFZ.FZ_ID = F.FZ_ID 
			
			LEFT OUTER JOIN
			Führungszeugnisse FÜZ	ON	P.Pers_ID = FÜZ.Pers_ID 
									AND FÜZ_Ausstellungsdatum =		(	SELECT MAX(FÜZ_Ausstellungsdatum)
																		FROM dbo.Führungszeugnisse
																		WHERE dbo.Führungszeugnisse.Pers_ID = P.Pers_ID)

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 			
			
			LEFT OUTER JOIN
			Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
									AND	Kat_Wert = P.Pers_Geschlecht
		   
WHERE		F.FZ_ID = @intFZ_ID AND
			PersFZ_Absage = 0 AND
			PersFZ_Stornierung = 0 AND
			PersFZ_Status_Person >= 300 

GROUP BY	P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_Geschlecht, F.FZ_ID, 
			FZ_Art, FZ_Ort, FZ_Beginn, FZ_Preis, FZ_Titel,
			PersFZ_Freizeitleiter, Tel_ID, Tel_Vorwahl, Tel_Rufnummer, Email_ID, Email_Adresse,
			FÜZ_Ausstellungsdatum, FÜZ_eingesehen_durch, Kat_Klartext



RETURN






GO
