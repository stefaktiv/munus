USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitmitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitmitarbeiter] 
           
	@intFZ_ID		int				= 0,
	@intBericht		int				= 0,
	@intID			int				= 0,
	@bGruppe		bit				= 0,
	@bWorkshop		bit				= 0,
	@bRaum			bit				= 0,
	@strFilter		nvarchar(50)	= NULL
		

AS


DECLARE @intRes_Kategorie int = NULL







-- Datengrundlage für die Mitarbeiterliste (Standard ohne E-Mailadressen)
IF @intBericht = 51

   BEGIN

   SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Tel_Vorwahl, Tel_Rufnummer, PFZ.PersFZ_Freizeitleiter
			   
   FROM			Freizeiten AS FZ 
			
				INNER JOIN
				PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		FZ.FZ_ID = @intFZ_ID 
			AND	PFZ.PersFZ_Warteliste = 0 
			AND	PFZ.PersFZ_Absage = 0 
			AND	PFZ.PersFZ_Stornierung = 0 AND
				PFZ.PersFZ_Status_Person >= 300
   
   RETURN

   END


-- Datengrundlage für die Mitarbeiterliste mit E-Mailadressen
IF @intBericht = 52

   BEGIN

   SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Tel_Vorwahl, Tel_Rufnummer, Email_Adresse, PersFZ_Freizeitleiter
			   
   FROM			dbo.Freizeiten AS FZ 
			
				INNER JOIN
				PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		FZ.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				PFZ.PersFZ_Status_Person >= 300 
  
   RETURN

   END




-- Datengrundlage für die Mitarbeiterliste im Jugendring-Format
IF @intBericht = 53

   BEGIN

   SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, 
				Pers_Nachname, Pers_Vorname, 
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ.FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ.FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ.FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ.FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				Adr_PLZ, Adr_Ort
			   
   FROM			Freizeiten AS FZ 
			
				INNER JOIN
				PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

   WHERE		FZ.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				PFZ.PersFZ_Status_Person >= 300 
									
   RETURN

   END



-- Datengrundlage für die Workshop- oder Raumliste der Mitarbeiter
IF @intBericht = 54

   BEGIN

   IF @bGruppe = 1 SET @intRes_Kategorie = 100


   SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PFR.PersFZRes_ID, RES.Res_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				RES.Res_Titel,
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ.FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ.FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ.FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ.FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn

   FROM			Freizeiten AS FZ 
			
				INNER JOIN
				PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				INNER JOIN
				(SELECT * FROM PersFZRes WHERE PersFZRes_inaktuell = 0) AS PFR ON PFZ.PersFZ_ID = PFR.PersFZ_ID 
			   
				INNER JOIN
				(SELECT * FROM Ressourcen WHERE Res_aktuell = 1) AS RES ON PFR.Res_ID = RES.Res_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		FZ.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				PFZ.PersFZ_Status_Person >= 300 AND
				(RES.Res_Kategorie = @intRes_Kategorie OR @intRes_Kategorie IS NULL) AND 
				(RES.Res_ID = @intID OR @intID = 0)

   RETURN

   END




-- Datengrundlage für die Mitarbeiterliste mit Angaben zum Führungszeugnis
IF @intBericht = 55

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PersAdr_ID, PT.PersTel_ID, PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, 
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Tel_Vorwahl, Tel_Rufnummer, Email_Adresse, PersFZ_Freizeitleiter,
				(CASE WHEN FZ_Führungszeugnis_erforderlich = 1 AND FÜZ_ID IS NULL THEN 1 ELSE 0 END) AS FÜZ_fehlt,
				(CASE WHEN (DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > 
				DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) < 18 AND PersFZ_Elternbestätigung = 0 THEN 1 ELSE 0 END) AS Elternbestätigung_fehlt,
				PersFZ_TN_anwesend
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				(SELECT * FROM Führungszeugnisse WHERE		FÜZ_72a_Abs1_SGB_8 = 0
														AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825) AS FÜZ ON P.Pers_ID = FÜZ.Pers_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID
			AND	PersFZ_Warteliste = 0
			AND	PersFZ_Absage = 0
			AND	PersFZ_Stornierung = 0
			AND	PersFZ_Status_Person >= 300 

			AND

				((FÜZ_ID IS NULL) OR
				(FÜZ_Ausstellungsdatum = (	SELECT		MAX(FÜZ_Ausstellungsdatum) AS Expr1
														FROM	(SELECT * FROM Führungszeugnisse WHERE		FÜZ_72a_Abs1_SGB_8 = 0
																										AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825) AS FÜZ2
														WHERE		Pers_ID = P.Pers_ID)))

   
   RETURN

   END




-- Datengrundlage für die Schulungsliste der Mitarbeiter einer Freizeit
IF	@intBericht = 56

	BEGIN
	
	SELECT		P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, PFZ.PersFZ_Freizeitleiter,
				FS.FZ_Titel, FS.FZ_Ort, FS.FZ_Beginn, FS.FZ_Ende
			   
	FROM		Freizeiten F
			
				INNER JOIN
				PersFZ PFZ		ON	F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P		ON	PFZ.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				PersFZ PFZS		ON	PFZS.Pers_ID = P.Pers_ID
							AND PFZS.PersFZ_Status_Person < 200
							AND PFZS.PersFZ_Absage = 0
							AND	PFZS.FZ_ID IN (	SELECT		FZ_ID 
												FROM		Freizeiten	
												WHERE		FZ_Art = 3000
														AND	(FZ_Titel Like '%' + @strFilter + '%' OR @strFilter IS NULL))


				LEFT OUTER JOIN
				Freizeiten FS	ON	FS.FZ_ID = PFZS.FZ_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht
			
	WHERE		F.FZ_ID = @intFZ_ID 
			AND	PFZ.PersFZ_Warteliste = 0 
			AND	PFZ.PersFZ_Absage = 0 
			AND	PFZ.PersFZ_Stornierung = 0 
			AND	PFZ.PersFZ_Status_Person >= 300

	END



-- Datengrundlage für die Liste der ausgewählten Freizeitoptionen
IF @intBericht = 58

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, FZO.FZO_ID, FZO_Titel, R.Res_ID, Res_Titel,
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse



   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID    

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 
			
				INNER JOIN
				(SELECT * FROM PersFZRes WHERE PersFZRes_inaktuell = 0) AS PFR ON PFZ.PersFZ_ID = PFR.PersFZ_ID 
			   
				INNER JOIN
				(SELECT * FROM Ressourcen WHERE Res_aktuell = 1 AND FZO_ID IS NOT NULL) AS R ON PFR.Res_ID = R.Res_ID

				LEFT OUTER JOIN
				Freizeitoptionen FZO ON FZO.FZO_ID = R.FZO_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID
			AND	PFZ.PersFZ_Warteliste = 0
			AND	PFZ.PersFZ_Absage = 0
			AND	PFZ.PersFZ_Stornierung = 0
			AND	(R.Res_ID = @intID OR @intID = 0)
			AND	PersFZ_Status_Person >= 300
   
   RETURN

   END


-- Datengrundlage für die Liste mit einer bestimmten Qualifikationsart der Mitarbeiter
IF	@intBericht = 59

	BEGIN

	SELECT		F.FZ_ID, PFZ.PersFZ_ID, 
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat.Kat_Klartext AS Pers_Geschlecht, Email_Adresse,
				(SELECT CASE WHEN MAX(QF_ID) > 0 THEN 'Qualifikation vorhanden: ' + K.Kat_Klartext ELSE 'Qualifikation nicht vorhanden' END) AS Qualifikation_vorhanden

	FROM			Freizeiten F
			
					INNER JOIN
					PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
					INNER JOIN      
					Personen P ON PFZ.Pers_ID = P.Pers_ID 
					
					LEFT OUTER JOIN
					Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

					LEFT OUTER JOIN
					Qualifikationen	Q	ON		P.Pers_ID = Q.Pers_ID
											AND	Q.QF_Art = @intID
											AND	(QF_gültig_bis IS NULL OR QF_gültig_bis > FZ_Beginn)

					LEFT OUTER JOIN
					Katalogwerte K		ON		Kat_Schlüssel = 18
											AND	K.Kat_Wert = @intID

					LEFT OUTER JOIN
					dbo.Katalogwerte Kat	ON	Kat.Kat_Schlüssel = 23
											AND	Kat.Kat_Wert = P.Pers_Geschlecht

	WHERE		F.FZ_ID = @intFZ_ID
			AND	PFZ.PersFZ_Warteliste = 0
			AND	PFZ.PersFZ_Absage = 0
			AND	PFZ.PersFZ_Stornierung = 0
			AND	PersFZ_Status_Person >= 300

	GROUP BY	F.FZ_ID, PFZ.PersFZ_ID, 
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Email_Adresse, K.Kat_Klartext, Kat.Kat_Klartext
   
   RETURN

   END


		

RETURN











GO
