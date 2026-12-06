USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Person_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Person_Listen] 
           
@intID					int,
@intBericht				int,
@intFZ_Art				int = NULL,
@intVER_ID				int = 0,
@intBenutzer_ID			int = 0
		


AS  


DECLARE	@strTemptext1	nvarchar(MAX)
DECLARE	@strTemptext2	nvarchar(MAX)


-- Übersicht der Person
IF	@intBericht = 300

	BEGIN

	SELECT		P.Pers_ID, PA.PersAdr_ID, PG.PersGmd_ID, PE.PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, Pers_Geburtsort,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, 
				PT.Tel_Vorwahl, PT.Tel_Rufnummer, PTH.Tel_Vorwahl AS Handy_Vorwahl, PTH.Tel_Rufnummer AS Handy_Rufnummer, Email_Adresse,
				Kto_Nr, Kto_BLZ, Kto_Bank,  Gmd_Name, Gmd_Ort,
				PersGmd_Mitglied, PersGmd_Freundesliste, PersGmd_Dauerbesuch
			   
	FROM		dbo.Personen P
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Konto(0) AS PK ON PK.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, 0, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, 1, 0) AS PTH ON PTH.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

	WHERE		P.Pers_ID = @intID
   
	RETURN

	END



-- Freizeit-, Event- und Schulungsliste der Person
IF	@intBericht = 301

	BEGIN
	
	SELECT		P.Pers_ID, F.FZ_ID, PersFZ_ID,
				FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Ende, Kat3.Kat_Klartext AS PersFZ_Status_Person

	FROM		dbo.Personen P

				INNER JOIN
				dbo.PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat3		ON	Kat_Schlüssel = 3
										AND	Kat_Wert = PFZ.PersFZ_Status_Person

	WHERE		P.Pers_ID = @intID
			AND	F.FZ_Art = @intFZ_Art
			AND	PFZ.PersFZ_Stornierung = 0
			AND	PFZ.PersFZ_Absage = 0
			AND PFZ.PersFZ_Warteliste = 0

	END




-- Adressaufkleber / Adresskuvert für die Person
IF	@intBericht = 303 OR @intBericht = 305

	BEGIN

	SELECT		P.Pers_ID, PA.PersAdr_ID, Pers_Nachname, Pers_Vorname, Kat_Klartext AS Pers_Geschlecht, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land
			   
	FROM		dbo.Personen P
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

	WHERE		P.Pers_ID = @intID
   
	RETURN

	END


-- Anforderung eines Führungszeugnisses
IF	@intBericht = 304

	BEGIN
		
	DECLARE @intAnzahlAktuelle	int
	DECLARE @dLetzes_FÜZ_Datum	date
	DECLARE	@strTemptext3		nvarchar(MAX)
			


	-- Text zur Anforderung des erweiterten Führungszeugnisses

		-- Feststellen, ob die Person überhaupt ein Führungszeugnis benötigt
		SELECT		@intAnzahlAktuelle =	COUNT(FÜZ_ID),
					@dLetzes_FÜZ_Datum =	MAX(FÜZ_Ausstellungsdatum)
		FROM		dbo.Führungszeugnisse FÜZ
		WHERE		Pers_ID = @intID
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
				AND FÜZ_72a_Abs1_SGB_8 = 0
		
		IF @intAnzahlAktuelle > 0
			BEGIN
			SET	@strTemptext3 = 'Du hast uns schon ein Führungszeugnis vorgelegt (Ausstellungsdatum: ' + CONVERT(nvarchar, @dLetzes_FÜZ_Datum, 104) + '). Für alle Maßnahmen bis ' + 
			                    CONVERT(nvarchar, DATEADD(DAY, 1825, @dLetzes_FÜZ_Datum), 104) + ' ist Dein Führungszeugnis noch gültig. Da die Gültigkeit aber nach 5 Jahren ausläuft, ist es sinnvoll, dass Du ein neues Führungszeugnis für die Mitarbeit bei zukünftigen Veranstaltungen beantragst. '
			END
			ELSE
			BEGIN
			SET	@strTemptext3 = 'Wir bitten Dich deshalb uns ein aktuelles (maximal drei Monate altes) erweitertes Führungszeugnis von Dir zuzusenden. '
			END



		SELECT	@strTemptext1	=	'vielen Dank für Dein Engagement im ' + DE_VER_Bezeichnung_mittel + 
									'! Es freut uns sehr, dass Du zu unseren Mitarbeitern zählst! Du arbeitest in einem Arbeitsbereich des ' + 
									DE_VER_Bezeichnung_mittel + ' mit, in dem ein erweitertes Führungszeugnis gefordert ist.<br><br>' +
									@strTemptext3 + 'Der Ablauf dazu ist wie folgt:<br><br>' +
									'1. Bitte drucke die angefügte Bescheinigung aus.<br><br>' +
									'2. Mit dem Schreiben UND deinem Personal- oder Reisepass musst Du zum Einwohnermeldeamt gehen. Dort bitte das erweiterte Führungszeugnis beantragen. Im Regelfall sollte mit der angefügten Bescheinigung eine kostenfreie Beantragung möglich sein. Sollte es Probleme mit einer kostenfreien Ausstellung geben, wende Dich doch bitte an das Büro des Verbands (am besten direkt vor dem Bezahlen aus dem Einwohnermeldeamt anrufen und wir versuchen es zu klären).<br><br>' +
									'3. Einige Tage/Wochen später erreicht Dich das erweiterte Führungszeugnis per Post. Sollten keine Einträge vorhanden sein, dann lass uns das Dokument im Original zukommen. ' +
                                    'Sollten Einträge vorhanden sein melde Dich doch bitte vor dem Versand beim Verband. Wir können dann am besten im persönlichen Gespräch klären, wie wir weiter vorgehen.',
				@strTemptext2	=	'<br><br>4. Reiche das Führungszeugnis im Original beim Verband ein. Bitte adressiere es an: ' + 
									'<br><br>     ' + DE_VER_Bezeichnung_mittel + '<br>     ' + 'FZ-Einsicht<br>'  + '     ' + DE_VER_Straße + '<br>     ' + DE_VER_Ort + 
									'<br><br>So wird sichergestellt, dass nur die Person diesen Brief im Verband öffnet, die dafür beauftragt wurde.'+ 
				                    '<br><br>5. Im Verband wird anhand Deines Führungszeugnisses geprüft, ob Du bereits eine schwere Straftat begangen hast (insbesondere im § 72a Bundeskinderschutzgesetz genannten).  Die Prüfung des Zeugnisses wird von einer festen Person vorgenommen. Wenn du im Vorfeld wissen möchtest, wer das ist, dann wende Dich an das Büro des Verbands. Wenn Du nicht möchtest, dass eine bestimmte Person Einblick nimmt, dann können Dir auch zwei weitere Personen genannt werden.' + 
									'<br><br>Sind keine relevanten Einträge vorhanden, vermerken wir in unserer Datenbank, dass wir Einblick genommen haben und wann dies erfolgte. Weitere Daten werden nicht gespeichert.' +
									'<br><br>Falls wir Dir bei der Beantragung, bei Rückfragen oder sonstigen Punkten weiterhelfen können, so lass uns dies gerne wissen!' +
									'<br><br>Für deine Unterstützung hierfür bereits besten Dank im Voraus!' +
									'<br><br><br><br>Mit ganz lieben Grüßen' +
									'<br><br><br><br>' + B.Benutzer_Vorname + ' ' + B.Benutzer_Nachname +
									'<br>' + B.Benutzer_Funktion

											
		FROM	dbo.Benutzer B
				
				LEFT OUTER JOIN
				dbo.Akt_Datenbankeinstellungen() AS DE ON DE.Benutzer_ID = @intBenutzer_ID
				
				LEFT OUTER JOIN
				dbo.Sonderzeichen AS SZ ON SZ_ID = 1
		
		WHERE	b.Benutzer_ID = @intBenutzer_ID
		




	SELECT	P.Pers_ID, Pers_Nachname, Pers_Geburtsname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geburtsort, Kat_Klartext AS Pers_Geschlecht, Anrede,
			Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,  
			Email_ID, Email_Adresse,
			Benutzer_ID, VER_ID, Benutzer_Vorname, Benutzer_Nachname, Benutzer_Funktion, Benutzer_Emailadresse, Benutzer_Vorwahl, Benutzer_Rufnummer, 
			Benutzer_Durchwahl, Benutzer_Vorwahl_Fax, Benutzer_Rufnummer_Fax, Benutzer_Durchwahl_Fax, Benutzer_Ort, 
			DE_VER_URL, DE_VER_Email, DE_VER_Bezeichnung, DE_VER_Bezeichnung_mittel, DE_VER_Bezeichnung_kurz, 
			DE_VER_Bezeichnung_Zusatz, DE_VER_Straße, DE_VER_Ort, DE_VER_Telefon, DE_VER_Fax,  
			VER_Name, VER_Kürzel, @strTemptext1 AS Text1, @strTemptext2 AS Text2

	FROM	dbo.Personen P
		
			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  
		
			LEFT OUTER JOIN
			dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID
				
			LEFT OUTER JOIN
			dbo.Pers_Anrede() AS PAN ON PAN.Pers_ID = P.Pers_ID 

			LEFT OUTER JOIN
			dbo.Akt_Datenbankeinstellungen() AS DE ON DE.Benutzer_ID = @intBenutzer_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
									AND	Kat_Wert = P.Pers_Geschlecht

	WHERE	P.Pers_ID = @intID

	END


-- Übersichtsblatt eines einzelnen Gemeindemitarbeiters - Funktionen - zuletzt geändert: 12.11.2020
IF	@intBericht = 309

	BEGIN

	SELECT		PGMA_ID, PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext, 
				PGMA_Beginn, PGMA_Ende
			   
	FROM		Personen AS P

				INNER JOIN
				dbo.Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID

				INNER JOIN
				PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion
			

	WHERE		P.Pers_ID = @intID 
   
	RETURN

	END




-- Komplettliste
IF	@intBericht = 330

	BEGIN

	SELECT		P.Pers_ID, PA.PersAdr_ID, PG.PersGmd_ID, PT.PersTel_ID, PTH.PersTel_ID AS Handy_ID, PE.PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht, Pers_Geburtsort,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.Tel_Vorwahl, PT.Tel_Rufnummer, PTH.Tel_Vorwahl AS Handy_Vorwahl, PTH.Tel_Rufnummer AS Handy_Rufnummer, Email_Adresse,
				Gmd_Name, Gmd_Ort
			   
	FROM		dbo.Personen P
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				(SELECT PersGmd_ID, Pers_ID, Gmd_ID FROM dbo.PersGmd WHERE PersGmd_inaktuell = 0) AS PG ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				(SELECT Gmd_ID, Gmd_Name, Gmd_Ort FROM dbo.Gemeinden) AS G ON G.Gmd_ID = PG.Gmd_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PTH ON PTH.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht


	RETURN

	END



-- Liste der neu importierten Personen
IF @intBericht = 331

   BEGIN

   SELECT		P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, PG.PersGmd_ID,
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Tel_Vorwahl, Tel_Rufnummer,
				Email_Adresse, Gmd_Name, Gmd_Ort
			   
   FROM			dbo.Personen P
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID

   WHERE		P.Pers_ID > @intID
   
   RETURN

   END

		

RETURN




GO
