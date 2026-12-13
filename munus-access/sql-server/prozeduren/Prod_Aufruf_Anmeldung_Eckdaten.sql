USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Eckdaten] 
           
@intPersFZ_ID		int
		


AS  




SELECT  PFZ.PersFZ_ID, PersFZ_Status_Person, PersFZ_Warteliste, PersFZ_Anmeldedatum, 
		DATEDIFF(YY, Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END AS Alter_bei_Freizeitbeginn, 
		CASE WHEN (DATEDIFF(dd , { fn NOW() } , FZ_Beginn)) > 0 THEN DATEDIFF(dd , { fn NOW() } , FZ_Beginn) ELSE 0 END AS Tage_bis_FZ_Beginn,
		Gruppe.Res_ID AS Gruppe_ID, Gruppe.Res_Titel AS Gruppe_Titel, Gruppe.GL_ID, 
		P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
		F.FZ_ID, FZ_Art, Kat2.Kat_Klartext AS FZ_Art_Klartext, FZ_Titel, FZ_Titel_Geschlecht, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Ende

FROM	dbo.PersFZ PFZ
		
		INNER JOIN
		dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID 
		
		INNER JOIN
		dbo.Personen P ON PFZ.Pers_ID = P.Pers_ID

		LEFT OUTER JOIN
		dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
								AND	Kat_Wert = F.FZ_Art

		LEFT OUTER JOIN
		(	SELECT	PersFZ_ID, RS1.Res_ID, Res_Titel, Pers_ID AS GL_ID
			FROM	dbo.PersFZRes PFR1
			INNER JOIN
			dbo.Ressourcen RS1 ON PFR1.Res_ID = RS1.Res_ID AND RS1.Res_Kategorie = 100
			WHERE	PersFZRes_inaktuell = 0) AS Gruppe ON Gruppe.PersFZ_ID = PFZ.PersFZ_ID

WHERE	PFZ.PersFZ_ID = @intPersFZ_ID



RETURN





GO
