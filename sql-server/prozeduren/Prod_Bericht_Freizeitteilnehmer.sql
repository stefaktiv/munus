USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitteilnehmer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitteilnehmer] 
           
	@intFZ_ID					int,
	@intBericht					int,
	@intRes_ID					int				= NULL,
	@intFZO_ID					int				= NULL,
	@strFilter					nvarchar(255)	= NULL,
	@dBeginn					datetime		= NULL,
	@dEnde						datetime		= NULL,
	@intPersFZ_Status_Person	int				= 100,
	@intPersFZ_Status_Person_2	int				= 200,
	@intBenutzer_ID				int				= 0
		

AS


DECLARE @intRes_Kategorie	int = NULL
DECLARE	@intFZ_Status		int	= NULL


-- Den Status der Freizeit feststellen
SELECT	@intFZ_Status	=	(	SELECT FZ_Status FROM dbo.Freizeiten WHERE FZ_ID = @intFZ_ID	)





-- Datengrundlage für die Teilnehmerliste (Standard ohne E-Mailadressen)
IF @intBericht = 1

   BEGIN

   -- Freizeit, die nicht abgesagt ist
   IF	@intFZ_Status	<> 5
		
		BEGIN

		SELECT		F.FZ_ID, PFZ.PersFZ_ID, PFZ.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
					Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
					Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
					Tel_Vorwahl, Tel_Rufnummer
			   
		FROM		dbo.Freizeiten F
			
					INNER JOIN
					dbo.IS_Anmeldungen_Aktuell PFZ ON F.FZ_ID = PFZ.FZ_ID 
				
					LEFT OUTER JOIN
					dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = PFZ.Pers_ID      
					
					LEFT OUTER JOIN
					dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = PFZ.Pers_ID
					
					LEFT OUTER JOIN
					dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = PFZ.Pers_Geschlecht

		WHERE		F.FZ_ID = @intFZ_ID 
				AND	(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
		RETURN

		END

	-- Abgesagte Freizeit
	IF	@intFZ_Status	= 5
		
		BEGIN

		SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
					Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
					Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
					Tel_Vorwahl, Tel_Rufnummer, PersFZ_Absage, PersFZ_Absage_Datum
			   
		FROM		dbo.Freizeiten F
			
					INNER JOIN
					dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
					INNER JOIN      
					dbo.Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
					LEFT OUTER JOIN
					dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID      
			
					LEFT OUTER JOIN
					dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

					LEFT OUTER JOIN
					dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
											AND	Kat_Wert = P.Pers_Geschlecht

		WHERE		F.FZ_ID = @intFZ_ID AND
					PFZ.PersFZ_Warteliste = 0 AND
					PFZ.PersFZ_Stornierung = 0 AND
					(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
		RETURN

		END

   END



-- Datengrundlage für die Teilnehmerliste mit E-Mailadressen
IF @intBericht = 2 OR @intBericht = 80

   BEGIN

	-- Freizeit, die nicht abgesagt ist
   IF	@intFZ_Status	<> 5
		
		BEGIN

		SELECT			F.FZ_ID, PFZ.PersFZ_ID, PFZ.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, 
						Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
						Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
						Tel_Vorwahl, Tel_Rufnummer, Email_Adresse, K3.Kat_Klartext AS PersFZ_Status_Person
			   
		FROM			Freizeiten F
			
						INNER JOIN
						dbo.IS_Anmeldungen_Aktuell PFZ						ON F.FZ_ID = PFZ.FZ_ID  

						LEFT OUTER JOIN
						Akt_Adresse(0, NULL) PA					ON PA.Pers_ID = PFZ.Pers_ID 
			
						LEFT OUTER JOIN
						Akt_Rufnummer(0, NULL, 0) PT			ON PT.Pers_ID = PFZ.Pers_ID

						LEFT OUTER JOIN
						Akt_Emailadresse(0, NULL, NULL, NULL) PE ON PE.Pers_ID = PFZ.Pers_ID 

						LEFT OUTER JOIN
						dbo.Katalogwerte K3						ON	K3.Kat_Schlüssel = 3
															AND	K3.Kat_Wert = PFZ.PersFZ_Status_Person

						LEFT OUTER JOIN
						dbo.Katalogwerte K23					ON	K23.Kat_Schlüssel = 23
															AND	K23.Kat_Wert = PFZ.Pers_Geschlecht

		WHERE			F.FZ_ID = @intFZ_ID 
					AND	PFZ.PersFZ_Status_Person > @intPersFZ_Status_Person
					AND	PFZ.PersFZ_Status_Person < @intPersFZ_Status_Person_2
				
		RETURN

		END


	-- Abgesagte Freizeit
	IF	@intFZ_Status	= 5
		
		BEGIN

		SELECT			F.FZ_ID, PFZ.PersFZ_ID, PFZ.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, 
						Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
						Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
						Tel_Vorwahl, Tel_Rufnummer, Email_Adresse, K3.Kat_Klartext AS PersFZ_Status_Person,
						PersFZ_Absage, PersFZ_Absage_Datum
			   
		FROM			Freizeiten F
			
						INNER JOIN
						dbo.PersFZ PFZ									ON F.FZ_ID = PFZ.FZ_ID  
			
						INNER JOIN      
						dbo.Personen P									ON PFZ.Pers_ID = P.Pers_ID 

						LEFT OUTER JOIN
						dbo.Akt_Adresse(0, NULL) PA						ON PA.Pers_ID = PFZ.Pers_ID 
			
						LEFT OUTER JOIN
						dbo.Akt_Rufnummer(0, NULL, 0) PT				ON PT.Pers_ID = PFZ.Pers_ID

						LEFT OUTER JOIN
						dbo.Akt_Emailadresse(0, NULL, NULL, NULL) PE	ON PE.Pers_ID = PFZ.Pers_ID 

						LEFT OUTER JOIN
						dbo.Katalogwerte K3								ON	K3.Kat_Schlüssel = 3
																		AND	K3.Kat_Wert = PFZ.PersFZ_Status_Person

						LEFT OUTER JOIN
						dbo.Katalogwerte K23							ON	K23.Kat_Schlüssel = 23
																		AND	K23.Kat_Wert = Pers_Geschlecht

		WHERE			F.FZ_ID = @intFZ_ID 
					AND	PFZ.PersFZ_Warteliste = 0 
					AND	PFZ.PersFZ_Stornierung = 0
					AND	PFZ.PersFZ_Status_Person > @intPersFZ_Status_Person
					AND	PFZ.PersFZ_Status_Person < @intPersFZ_Status_Person_2

		RETURN
		END


   END


-- Datengrundlage für die Teilnehmerliste im Jugendring-Format
IF @intBericht = 3

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, 
				Pers_Nachname, Pers_Vorname, 
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				Adr_PLZ, Adr_Ort
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID


   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
								
   RETURN

   END



-- Datengrundlage für die Teilnehmerliste mit Angaben zum Bundesland und Wohnort-Landkreis
IF @intBericht = 4

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID   
				
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht				   

   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
   RETURN

   END




-- Datengrundlage für die Teilnehmerliste mit Anmeldedatum
IF @intBericht = 5

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PE.PersEmail_ID, 
				PFZ.PersFZ_Anmeldedatum,
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Email_Adresse,
				DATEDIFF(d, PFZ.PersFZ_Anmeldedatum, FZ_Beginn) AS Anmeldung_Tage_v_FZ
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID      

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
   RETURN

   END



-- Datengrundlage für die Warteliste
IF @intBericht = 6

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PE.PersEmail_ID, 
				PFZ.PersFZ_Anmeldedatum,
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Email_Adresse,
				DATEDIFF(d, PFZ.PersFZ_Anmeldedatum, FZ_Beginn) AS Anmeldung_Tage_v_FZ
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID    

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 1 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 

   RETURN

   END



-- Datengrundlage für die Liste der ausgewählten Freizeitoptionen
IF @intBericht = 7

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, FZO.FZO_ID, FZO_Titel, R.Res_ID, Res_Titel,
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				(CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 THEN 'J' ELSE '' END) AS Begleitperson, K3.Kat_Klartext AS PersFZ_Status_Person,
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
				dbo.Katalogwerte K3	ON	K3.Kat_Schlüssel = 3
										AND	K3.Kat_Wert = PFZ.PersFZ_Status_Person

				LEFT OUTER JOIN
				dbo.Katalogwerte K23	ON	K23.Kat_Schlüssel = 23
										AND	K23.Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID
			AND	PFZ.PersFZ_Warteliste = 0
			AND	PFZ.PersFZ_Absage = 0
			AND	PFZ.PersFZ_Stornierung = 0
			AND	(R.Res_ID = @intRes_ID OR @intRes_ID IS NULL)
			AND	(FZO.FZO_ID = @intFZO_ID OR @intFZO_ID IS NULL)
			AND	(PersFZ_Status_Person >= @intPersFZ_Status_Person OR @intPersFZ_Status_Person IS NULL)
			AND	(PersFZ_Status_Person < @intPersFZ_Status_Person_2 OR @intPersFZ_Status_Person_2 IS NULL)
   
   RETURN

   END



-- Datengrundlage für die Liste der Gruppenleiter
IF @intBericht = 8

   BEGIN

   SELECT		@intFZ_ID as FZ_ID, R.RES_ID, P.Pers_ID, PE.PersEmail_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Email_Adresse, Res_Titel, Res_Zugangscode, dbo.AlterInJahren(FZ_Beginn, Pers_Geburtsdatum) as Alter_in_Jahren

   FROM			Freizeiten F
   
				INNER JOIN
				Ressourcen AS R ON F.FZ_ID = R.FZ_ID
			
				INNER JOIN
				Personen AS P ON R.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht
			
   WHERE		F.FZ_ID = @intFZ_ID
			AND	Res_Kategorie = 100  
			AND	Res_aktuell = 1 
			AND	(R.Res_ID = @intRes_ID OR @intRes_ID IS NULL) 
			AND Pers_Status <> 300

   RETURN

   END





-- Datengrundlage für die Teilnehmerliste Gruppenanmeldung
IF @intBericht = 9 OR @intBericht = 10

   BEGIN


   SELECT	   F.FZ_ID, PFZ.PersFZ_ID, PFR.PersFZRes_ID, P.Pers_ID, PA.PersAdr_ID, PE.PersEmail_ID, PT.PersTel_ID, RES.RES_ID,
			   Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, PFZ.PersFZ_Anmeldedatum,
			   RES.Res_Titel, RES.Res_Zugangscode,
               CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 THEN 1 ELSE 0 END AS Begleitperson,
			   CASE WHEN RES.Pers_ID = P.Pers_ID THEN 1 ELSE 0 END AS Gruppenleiter,
			   dbo.AlterInJahren(FZ_Beginn, Pers_Geburtsdatum) as Alter_in_Jahren,
			   (ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,
			   DATEDIFF(d, PFZ.PersFZ_Anmeldedatum, FZ_Beginn) AS Anmeldung_Tage_v_FZ
			

   FROM		   Freizeiten AS F
			
			   INNER JOIN
			   PersFZ AS PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
			   INNER JOIN      
			   Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
			   LEFT OUTER JOIN
			   PersFZRes PFR ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
			   LEFT OUTER JOIN
			   Ressourcen AS RES ON RES.Res_ID = PFR.Res_ID
			   
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		Buchungen
				WHERE		BUA_ID IN (51, 54)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		Buchungen
				WHERE		BUA_ID IN (52, 55)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID 
			AND	(RES.Res_ID = @intRes_ID OR @intRes_ID IS NULL)
			AND	RES.Res_Kategorie = 100 
			AND (RES.Res_aktuell = 1 OR RES.Res_ID IS NULL) 
			AND	PFZ.PersFZ_Warteliste = 0 
			AND	PFZ.PersFZ_Absage = 0 
			AND	PFZ.PersFZ_Stornierung = 0

   RETURN

   END




-- Datengrundlage für die Teilnehmerliste mit allen Angaben
IF	@intBericht IN (11, 61, 81)

	BEGIN

	SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, 
				P.Pers_Nachname, P.Pers_Vorname, Pers_Nickname, P.Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext,
				Tel_Vorwahl, Tel_Rufnummer, Email_Adresse,
				(CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 THEN 'J' ELSE '' END) AS Begleitperson,
				K3.Kat_Klartext AS PersFZ_Status_Person,
				PFZ.PersFZ_Anmeldedatum, PFZ.PersFZ_Hinweistext, PersFZ_Optionsfeld_1_Titel, PersFZ_Optionsfeld_1_Inhalt, 
				PersFZ_Optionsfeld_2_Titel, PersFZ_Optionsfeld_2_Inhalt, PersFZ_Optionsfeld_3_Titel, PersFZ_Optionsfeld_3_Inhalt, 
				(CASE WHEN ISNULL(Rabatt, 0) <> 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, PersFZ_TN_anwesend, 
				dbo.AlterInJahren(FZ_Beginn, Pers_Geburtsdatum) as Alter_in_Jahren,
				(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,
				DATEDIFF(d, PFZ.PersFZ_Anmeldedatum, FZ_Beginn) AS Anmeldung_Tage_v_FZ,
				RES.Res_Titel AS Gruppe, PersFZ_Quelle
			   
	FROM		dbo.Freizeiten F 
			
				INNER JOIN
				dbo.PersFZ PFZ					ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				dbo.Personen P							ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				(	SELECT		PersFZ_ID, R.Res_ID, Res_Titel 
					FROM		dbo.PersFZRes PFR
								INNER JOIN
								dbo.Ressourcen R ON R.Res_ID = PFR.Res_ID
					WHERE		Res_aktuell = 1
							AND	Res_Kategorie = 100) AS Res ON		PFZ.PersFZ_ID = Res.PersFZ_ID

				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA				ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT			ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (51, 54)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (52, 55)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte K3						ON	K3.Kat_Schlüssel = 3
														AND	K3.Kat_Wert = PFZ.PersFZ_Status_Person

				LEFT OUTER JOIN
				dbo.Katalogwerte K23					ON	K23.Kat_Schlüssel = 23
														AND	K23.Kat_Wert = P.Pers_Geschlecht

   WHERE		F.FZ_ID = @intFZ_ID
			AND	PFZ.PersFZ_Status_Person > @intPersFZ_Status_Person
			AND	PFZ.PersFZ_Status_Person < @intPersFZ_Status_Person_2
			AND	PFZ.PersFZ_Stornierung = 0
			AND	PFZ.PersFZ_Absage = 0
			AND	PFZ.PersFZ_Warteliste = 0
			   
   RETURN

   END




-- Datengrundlage für die Teilnehmerliste mit Barcodes
IF @intBericht = 12

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, 
				Pers_Nachname, Pers_Vorname, 
				(CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 THEN 'J' ELSE '' END) AS Begleitperson
			   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen P ON PFZ.Pers_ID = P.Pers_ID 

   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 

									
   RETURN

   END





-- Datengrundlage für die Teilnehmerliste / Mitarbeiterliste mit Bezahldaten
IF @intBericht = 13 OR @intBericht = 60

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, 
				PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung, PersFZ_Stornierung, 
				(CASE WHEN ISNULL(Rabatt, 0) <> 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
				(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) + ISNULL(TN_Gebühren_Storno, 0)) AS Fällige_Gebühren,
				ISNULL(Bezahlter_Betrag, 0) +  ISNULL(Bezahlter_Betrag_Storno, 0) AS Bezahlter_Betrag, 
				(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) + ISNULL(TN_Gebühren_Storno, 0) 
				 - ISNULL(Bezahlter_Betrag, 0) - ISNULL(Bezahlter_Betrag_Storno, 0)) AS Offene_Restzahlung
			   
   FROM			Freizeiten F 
			
				INNER JOIN
				PersFZ AS PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag_Storno
				FROM		Buchungen
				WHERE		BUA_ID IN (13, 113)
				GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		Buchungen
				WHERE		BUA_ID IN (51, 54)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		Buchungen
				WHERE		BUA_ID IN (52, 55)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Storno
				FROM		Buchungen
				WHERE		BUA_ID = 53
				GROUP BY	PersFZ_ID) AS TNGS ON TNGS.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

			
   WHERE		F.FZ_ID = @intFZ_ID 
			AND	PFZ.PersFZ_Warteliste = 0 
			AND	(PFZ.PersFZ_Absage = 0 OR @intFZ_Status = 5)
			AND	(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
   RETURN

   END


-- Datengrundlage für die Teilnehmerliste für die Anmeldung vor Ort
IF @intBericht = 14

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, 
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				PersFZ_Elternbestätigung, (ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung, Tel_Vorwahl, Tel_Rufnummer
							   
   FROM			Freizeiten F
			
				INNER JOIN
				PersFZ AS PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		Buchungen
				WHERE		BUA_ID = 51
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		Buchungen
				WHERE		BUA_ID = 52
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID
			
   WHERE		F.FZ_ID = @intFZ_ID AND
				PersFZ_Warteliste = 0 AND
				PersFZ_Absage = 0 AND
				PersFZ_Stornierung = 0 AND
				(PersFZ_Status_Person = @intPersFZ_Status_Person OR PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
   RETURN

   END


-- E-Mailadressen aller TN/MA, die eine bestimmte Auswahlmöglichkeit einer Freizeitoption ausgewählt haben
IF	@intBericht = 15

	BEGIN

	SELECT		Email_Adresse
	
	FROM		(SELECT * FROM dbo.Ressourcen WHERE Res_aktuell = 1 AND FZO_ID IS NOT NULL) AS R
		
				INNER JOIN
				(SELECT * FROM dbo.PersFZRes WHERE PersFZRes_inaktuell = 0) AS PFR ON R.Res_ID = PFR.Res_ID
				
				INNER JOIN
				PersFZ PFZ ON PFR.PersFZ_ID = PFZ.PersFZ_ID

				INNER JOIN
				Personen P	ON P.Pers_ID = PFZ.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

	WHERE		R.Res_ID = @intRes_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0

	GROUP BY	Email_Adresse
   
	RETURN

   END



-- Eckdaten der Freizeit zur Gruppenanmeldung
IF	@intBericht = 16

	BEGIN

	SELECT		ZR1.FZ_ID, ZR1.Anmeldelink, ISNULL(ZR1.Gruppenmitglieder, 0) AS Gruppenmitglieder, ISNULL(ZR1.Res_ID, 0) AS Res_ID, 
				ISNULL(ZR2.Begleitpersonen, 0) AS Begleitpersonen,
				ISNULL(ZR3.Männer, 0) AS Männer, ISNULL(ZR4.Frauen, 0) AS Frauen

	FROM	(	SELECT		F.FZ_ID, @intRes_ID AS Res_ID, 
							(CASE WHEN @intRes_ID > 0 THEN Max(dbo.Anmelde_URL(DB.DE_Online_URL, DB.DE_Anmeldung_URL_online)) + CONVERT(NVARCHAR, F.FZ_ID) + '&gl=' + Max(Res_Zugangscode) ELSE NULL END) AS Anmeldelink,
							COUNT(PFR.PersFZ_ID) AS Gruppenmitglieder
			
				FROM		dbo.Freizeiten AS F
			
							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell AS PFZ		ON F.FZ_ID = PFZ.FZ_ID  
		
							LEFT OUTER JOIN
							dbo.PersFZRes PFR					ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
							LEFT OUTER JOIN
							dbo.Ressourcen AS RES				ON RES.Res_ID = PFR.Res_ID

							LEFT OUTER JOIN
							dbo.Benutzer AS B					ON B.Benutzer_ID = @intBenutzer_ID

							LEFT OUTER JOIN
							dbo.Datenbankeinstellungen AS DB	ON B.VER_ID = DB.DE_VER_ID

				WHERE		F.FZ_ID = @intFZ_ID 
						AND	(RES.Res_ID = @intRes_ID OR @intRes_ID IS NULL) 
						AND	RES.Res_Kategorie = 100
						AND (RES.Res_aktuell = 1 OR RES.Res_ID IS NULL) 

				GROUP BY	F.FZ_ID

		)	AS ZR1

		LEFT OUTER JOIN

		(	SELECT			F.FZ_ID, COUNT(PFZ.PersFZ_ID) AS Begleitpersonen
			
			FROM			Freizeiten AS F
			
							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell AS PFZ	ON F.FZ_ID = PFZ.FZ_ID  
		
							INNER JOIN
							PersFZRes PFR				ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
							INNER JOIN
							Ressourcen AS RES			ON RES.Res_ID = PFR.Res_ID

				WHERE		F.FZ_ID = @intFZ_ID 
						AND	(RES.Res_ID = @intRes_ID OR @intRes_ID IS NULL) 
						AND RES.Res_aktuell = 1
						AND	Res_Kategorie = 100
						AND	PersFZ_IST_BP = 1

				GROUP BY	F.FZ_ID

		)	AS ZR2	ON ZR1.FZ_ID = ZR2.FZ_ID


		LEFT OUTER JOIN

		(	SELECT			F.FZ_ID, COUNT(PFZ.PersFZ_ID) AS Männer
			
			FROM			Freizeiten AS F
			
							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell PFZ		ON F.FZ_ID = PFZ.FZ_ID  
		
							INNER JOIN
							PersFZRes PFR				ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
							INNER JOIN
							Ressourcen RES				ON RES.Res_ID = PFR.Res_ID

				WHERE		F.FZ_ID = @intFZ_ID 
						AND	(RES.Res_ID = @intRes_ID OR @intRes_ID IS NULL) 
						AND RES.Res_aktuell = 1
						AND	Res_Kategorie = 100
						AND	Pers_Geschlecht = 10

				GROUP BY	F.FZ_ID

		)	AS ZR3	ON ZR1.FZ_ID = ZR3.FZ_ID


		LEFT OUTER JOIN

		(	SELECT			F.FZ_ID, COUNT(PFZ.PersFZ_ID) AS Frauen
			
			FROM			Freizeiten AS F
			
							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell PFZ		ON F.FZ_ID = PFZ.FZ_ID  
		
							INNER JOIN
							PersFZRes PFR				ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
							INNER JOIN
							Ressourcen RES				ON RES.Res_ID = PFR.Res_ID

				WHERE		F.FZ_ID = @intFZ_ID 
						AND	(RES.Res_ID = @intRes_ID OR @intRes_ID IS NULL) 
						AND RES.Res_aktuell = 1
						AND	Res_Kategorie = 100
						AND	Pers_Geschlecht = 20

				GROUP BY	F.FZ_ID

		)	AS ZR4	ON ZR1.FZ_ID = ZR4.FZ_ID



	RETURN

	END



-- Datengrundlage für die Teilnehmerliste (reduzierter Datenumfang - Datenschutzliste)
IF @intBericht = 17

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, PFZ.Pers_ID, PA.PersAdr_ID, 
				Pers_Nachname, Pers_Vorname, Adr_PLZ, Adr_Ort
			   
   FROM			Freizeiten F
			
				INNER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZ		ON F.FZ_ID = PFZ.FZ_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA	ON PA.Pers_ID = PFZ.Pers_ID      
			
   WHERE		F.FZ_ID = @intFZ_ID 
			AND	PFZ.PersFZ_Status_Person < 300
			AND	Pers_Status <> 300
   
   RETURN

   END




-- Datengrundlage Serienbrief erstellen
IF @intBericht = 76

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort
			   
   FROM			Freizeiten F 
			
				INNER JOIN
				PersFZ AS PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
				
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht		

   WHERE		F.FZ_ID = @intFZ_ID AND
				PFZ.PersFZ_Warteliste = 0 AND
				PFZ.PersFZ_Absage = 0 AND
				PFZ.PersFZ_Stornierung = 0 AND
				(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person_2) 
   
   RETURN

   END



-- Datengrundlage für die Freizeit-Teilnehmerliste anhand des FZ-Titels
IF @intBericht = 94

	BEGIN

	SELECT		PFZ.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				PA.PersAdr_ID, PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.PersTel_ID, PT.Tel_ID, Tel_Vorwahl, Tel_Rufnummer, 
				PE.PersEmail_ID, Email_ID, Email_Adresse
			   
	FROM		dbo.IS_Anmeldungen_Aktuell PFZ
	
				INNER JOIN
				Freizeiten F								ON F.FZ_ID = PFZ.FZ_ID
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA					ON PA.Pers_ID = PFZ.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT				ON PT.Pers_ID = PFZ.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE	ON PE.Pers_ID = PFZ.Pers_ID 
				
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat						ON	Kat_Schlüssel = 23
															AND	Kat_Wert = PFZ.Pers_Geschlecht


	WHERE		F.FZ_Titel LIKE @strFilter
			AND	(FZ_Beginn > @dBeginn OR @dBeginn IS NULL)
			AND	(FZ_Beginn < @dEnde OR @dEnde IS NULL)	
			AND	(PFZ.PersFZ_Status_Person = @intPersFZ_Status_Person OR @intPersFZ_Status_Person IS NULL) 

	GROUP BY	PFZ.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,
				PA.PersAdr_ID, PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.PersTel_ID, PT.Tel_ID, Tel_Vorwahl, Tel_Rufnummer, 
				PE.PersEmail_ID, Email_ID, Email_Adresse, Kat_Klartext
   
	RETURN

	END


-- Datengrundlage für die Liste der zukünftigen FZ-Teilnehmer mit Bezahldaten
IF @intBericht = 250

   BEGIN

   SELECT		F.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, 
				(CASE WHEN ISNULL(Rabatt, 0) <> 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
				(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0)) AS Fällige_Gebühren,
				ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag, (ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,
				
				CASE	WHEN (	((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) 
								OR	(DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30))
								AND	(CASE	WHEN ((FZ_Preis - Rabatt) < FZ_Anzahlung)
											THEN ISNULL(FZ_Preis, 0) - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
											ELSE ISNULL(FZ_Anzahlung, 0) - ISNULL(Bezahlter_Betrag, 0) END) > 0)
							THEN - 1 
							ELSE 0 
							END AS Offene_Anzahlung
			   
   FROM			Freizeiten F 
			
				INNER JOIN
				PersFZ AS PFZ ON F.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				Personen AS P ON PFZ.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		Buchungen
				WHERE		BUA_ID = 51
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		Buchungen
				WHERE		BUA_ID = 52
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

			
   WHERE		PersFZ_Warteliste = 0
			AND	PersFZ_Absage = 0
			AND	PersFZ_Stornierung = 0
			AND	(PersFZ_Status_Person = @intPersFZ_Status_Person OR PersFZ_Status_Person = @intPersFZ_Status_Person_2)
			AND	FZ_Beginn > GETDATE()
			AND	FZ_Art = 1000
   
   RETURN

   END

		

RETURN









GO
