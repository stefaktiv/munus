USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Gemeindelisten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Bericht_Gemeindelisten] 
           
@intVER_ID						int	= 0,
@intBenutzer_ID					int	= 0,
@intID							int,	
@intBericht						int,
@intPGMA_Art					int = NULL,
@intPGMA_Funktion_von			int	= NULL,
@intPGMA_Funktion_bis			int	= NULL
		

AS


DECLARE	@strVER_Anschrift		nvarchar(255)	= NULL


-- Fehler abfangen
IF 	@intVER_ID = 0
	RETURN

IF	@intBenutzer_ID = 0
	RETURN



-- Datengrundlage für die Gemeindemitarbeiterliste + Verbands-Scouts
IF	@intBericht = 100

	BEGIN

	SELECT		G.Gmd_ID, PG.PersGmd_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse,
				Tel_Vorwahl, Tel_Rufnummer, 
				PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext
			   
	FROM		Gemeinden AS G
			
				INNER JOIN
				PersGmd AS PG ON G.Gmd_ID = PG.Gmd_ID  

				INNER JOIN
				PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID
			
				INNER JOIN      
				Personen AS P ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

   WHERE		G.Gmd_ID = @intID
			AND G.Gmd_aktuell = 1
			AND	PG.PersGmd_inaktuell = 0 
			AND	PGMA_inaktuell = 0

  
	RETURN

	END




-- Datengrundlage für die Gemeindemitgliederliste
IF @intBericht = 101

   BEGIN

   SELECT		G.Gmd_ID, PersGmd_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PE.PersEmail_ID, 
				PersGmd_Mitglied, PersGmd_Freundesliste, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				Tel_Vorwahl, Tel_Rufnummer, Email_Adresse
			   
   FROM			dbo.Gemeinden AS G
			
				INNER JOIN
				dbo.PersGmd AS PG ON G.Gmd_ID = PG.Gmd_ID  
			
				INNER JOIN      
				dbo.Personen AS P ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

   WHERE		G.Gmd_ID = @intID
			AND G.Gmd_aktuell = 1
			AND PG.PersGmd_inaktuell = 0 
			AND (PG.PersGmd_Mitglied = 1 OR PG.PersGmd_Freundesliste = 1)

   ORDER BY		Pers_Nachname, Pers_Vorname
   
   RETURN

   END


-- Adressaufkleber / Adresskuvert für die Gemeinde
IF	@intBericht = 102

	BEGIN

	--Die Absenderangabe des Verbands bestimmen
	SET	@strVER_Anschrift = (	SELECT	VER_Name + ', ' + DE_VER_Straße + ', ' + DE_VER_Ort
								FROM	dbo.Datenbankeinstellungen DE
										INNER JOIN
										dbo.Verbände G ON DE.DE_VER_ID = G.VER_ID
								WHERE	DE_VER_ID = @intVER_ID
							)

	--Die Adresse der Gemeinde ausgeben
	SELECT		G.Gmd_ID, GA.PersAdr_ID, Gmd_Name, Gmd_Ort, Gmd_Name AS Empfänger,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land
			   
	FROM		dbo.Gemeinden AS G
		
				LEFT OUTER JOIN
				dbo.Akt_Adresse_Gmd(0, NULL) AS GA ON GA.Gmd_ID = G.Gmd_ID

	WHERE		G.Gmd_ID = @intID
   
	RETURN

	END




-- Datengrundlage für die Gemeindemitarbeiterliste + Verbands-Scouts (Kurzfassung)
IF	@intBericht = 103

	BEGIN

	SELECT		G.Gmd_ID, PG.PersGmd_ID, P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname,
                (CASE WHEN PG.PersGmd_Kinderarbeit = 1 OR PG.PersGmd_Jungschararbeit = 1 THEN 1 ELSE 0 END) AS Kinder_Jungschar,
				(CASE WHEN PG.PersGmd_Teenagerarbeit = 1 OR PG.PersGmd_Jugendarbeit = 1 THEN 1 ELSE 0 END) AS Teeny_Jugend,
				PG.PersGmd_Pfadfinderarbeit, PG.PersGmd_Gemeindeunterricht, 
				(CASE WHEN P2.Pers_ID IS NULL THEN 0 ELSE 1 END) AS VER_Kontaktperson, PG.PersGmd_Pastor,
				PG.PersGmd_Hauptamtlicher, PG.PersGmd_Gemeindeleiter, PG.PersGmd_Kassierer,
				PG.PersGmd_Gemeindebrief, 
				(CASE WHEN PG.PersGmd_Vorstandsmitglied = 1 OR PG.PersGmd_Ältester = 1 THEN 1 ELSE 0 END) AS Vorstand_Ältester,
				(CASE WHEN PG.PersGmd_Technik = 1 OR PG.PersGmd_Webmaster = 1 THEN 1 ELSE 0 END) AS Technik_Webmaster
			   
   FROM			dbo.Gemeinden AS G
			
				INNER JOIN
				dbo.PersGmd AS PG1	ON G.Gmd_ID = PG1.Gmd_ID
				
				LEFT OUTER JOIN
				dbo.PersGmd AS PG	ON	PG1.PersGmd_ID = PG.PersGmd_ID
								AND	PG.PersGmd_Mitarbeiter = 1
			
				INNER JOIN      
				dbo.Personen P		ON PG.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Personen P1		ON	PG1.Pers_ID = P1.Pers_ID

				LEFT OUTER JOIN
				dbo.PersVER PVER		ON	P1.Pers_ID = PVER.Pers_ID
								AND	PersVER_aktuell = 1
								AND	PersVER_Funktion LIKE '%Scout%'

				LEFT OUTER JOIN
				dbo.Personen P2		ON	PVER.Pers_ID = P2.Pers_ID

	WHERE		G.Gmd_ID = @intID 
			AND G.Gmd_aktuell = 1
			AND PG.PersGmd_inaktuell = 0

	GROUP BY	G.Gmd_ID, PG.PersGmd_ID, P.Pers_ID, P2.Pers_ID, P.Pers_Nachname, P.Pers_Vorname,
				PG.PersGmd_Kinderarbeit, PG.PersGmd_Jungschararbeit, PG.PersGmd_Gemeindeunterricht,
				PG.PersGmd_Teenagerarbeit, PG.PersGmd_Jugendarbeit, PG.PersGmd_Pfadfinderarbeit, 
				PG.PersGmd_Pastor, PG.PersGmd_Hauptamtlicher, PG.PersGmd_Gemeindeleiter, PG.PersGmd_Kassierer,
				PG.PersGmd_Gemeindebrief, PG.PersGmd_Technik, PG.PersGmd_Vorstandsmitglied, PG.PersGmd_Ältester, PG.PersGmd_Webmaster
				
	ORDER BY	Pers_Nachname, Pers_Vorname
   
	RETURN

	END



-- Datengrundlage für die Gemeindemitarbeiterliste - Sortierung nach Personen
IF	@intBericht = 104

	BEGIN

	SELECT		G.Gmd_ID, PG.PersGmd_ID, P.Pers_ID, (Pers_Nachname + '_' + Pers_Vorname) AS Namengruppierung,
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
				PGMA_ID, PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext,
				PGMA_Beginn, PGMA_Ende
			   
	FROM		dbo.Gemeinden AS G
			
				INNER JOIN
				dbo.PersGmd AS PG ON G.Gmd_ID = PG.Gmd_ID  

				INNER JOIN
				dbo.PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID
			
				INNER JOIN      
				dbo.Personen AS P ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

   WHERE		G.Gmd_ID = @intID
			AND G.Gmd_aktuell = 1
			AND	PG.PersGmd_inaktuell = 0 
			AND	PGMA_inaktuell = 0

  
	RETURN

	END






-- Datengrundlage für die Mitarbeiterliste für Gemeindeübergreifende Listen
IF @intBericht = 120

   BEGIN

   SELECT		G.Gmd_ID, PG.PersGmd_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, K23.Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse,
				Tel_Vorwahl, Tel_Rufnummer, Gmd_Name, Gmd_Ort, 
				PGMA.PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext
			   
   FROM			dbo.Gemeinden AS G
			
				INNER JOIN
				dbo.PersGmd AS PG ON G.Gmd_ID = PG.Gmd_ID  

				INNER JOIN
				dbo.PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID
			
				INNER JOIN      
				dbo.Personen AS P ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

   WHERE		PG.PersGmd_inaktuell = 0 
			AND G.Gmd_aktuell = 1
			AND	PGMA_inaktuell = 0
			AND	(PGMA_Art = @intPGMA_Art OR @intPGMA_Art IS NULL) 
			AND	PGMA_Funktion >= @intPGMA_Funktion_von
			AND	PGMA_Funktion < @intPGMA_Funktion_bis

   ORDER BY		Pers_Nachname, Pers_Vorname
   
   RETURN

   END



-- Datengrundlage für die Adressliste aller Gemeinden
IF @intBericht = 121

   BEGIN

   SELECT		G.Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Konfession,
				Gmd_Brüdergemeinde, Gmd_internationale_Gemeinde, Gmd_Bezirk,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort
			   
   FROM			dbo.Gemeinden G
						
				LEFT OUTER JOIN
				Akt_Adresse_Gmd(0, NULL) AS PA ON PA.Gmd_ID = G.Gmd_ID
			
   WHERE		Gmd_aktuell = 1
   
   RETURN

   END



-- Datengrundlage für die Mitarbeiterliste für Jugendpastoren und Hauptamtliche Kindermitarbeiter
IF @intBericht = 122

   BEGIN

   SELECT		G.Gmd_ID, PersGmd_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Kat_Klartext AS Pers_Geschlecht,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse,
				Tel_Vorwahl, Tel_Rufnummer, Gmd_Name, Gmd_Ort
			   
   FROM			dbo.Gemeinden AS G
			
				INNER JOIN
				dbo.PersGmd AS PG ON G.Gmd_ID = PG.Gmd_ID  
			
				INNER JOIN      
				dbo.Personen AS P ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht


   WHERE		PG.PersGmd_inaktuell = 0
			AND G.Gmd_aktuell = 1
			AND	(PersGmd_Hauptamtlicher = 1 OR PersGmd_Mitarbeiter = 1)
			AND	(
					(PersGmd_Kinderarbeit = 1 AND PersGmd_Hauptamtlicher = 1)
				OR	(PersGmd_Jugendarbeit = 1 AND PersGmd_Pastor = 1)
				)

   ORDER BY		Pers_Nachname, Pers_Vorname
   
   RETURN

   END




-- Übersichtsblatt eines einzelnen Gemeindemitarbeiters - zuletzt geändert: 10.11.2020
IF	@intBericht = 130

	BEGIN

	-- 28.11.2026: Handy_ID ist wie Tel_ID und Fax_ID die Rufnummern-ID (stand vorher doppelt, auch als PersTel_ID);
	-- Landesvorwahlen, Fax und weitere Vornamen ergänzt (werden beim Onlinestellen übertragen)
	SELECT		P.Pers_ID, PA.PersAdr_ID, PG.PersGmd_ID, PT.PersTel_ID, PTH.PersTel_ID AS Handy_PersTel_ID, PTF.PersTel_ID AS Fax_PersTel_ID, PE.PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Vorname_Weitere, Pers_Geburtsname, Pers_Geburtsdatum, Pers_Geburtsort, Pers_Geschlecht, Pers_Religion, 
				PA.Adr_ID, Adr_Straße, Adr_Zusatz, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.Tel_ID, PT.Tel_Landesvorwahl, PT.Tel_Vorwahl, PT.Tel_Rufnummer, 
				PTH.Tel_ID AS Handy_ID, PTH.Tel_Landesvorwahl AS Handy_Landesvorwahl, PTH.Tel_Vorwahl AS Handy_Vorwahl, PTH.Tel_Rufnummer AS Handy_Rufnummer, 
				PTF.Tel_ID AS Fax_ID, PTF.Tel_Landesvorwahl AS Fax_Landesvorwahl, PTF.Tel_Vorwahl AS Fax_Vorwahl, PTF.Tel_Rufnummer AS Fax_Rufnummer, 
				Email_ID, Email_Adresse,
				gmd.Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession, PersGmd_Link_ZC, PersGmd_Mitglied, PersGmd_Dauerbesuch, PersGmd_Freundesliste
			   
	FROM		dbo.Personen AS P

				INNER JOIN
				dbo.PersGmd AS PG ON PG.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				(SELECT * FROM dbo.Gemeinden) AS gmd ON gmd.Gmd_ID = PG.Gmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, 0, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, 1, 0) AS PTH ON PTH.Pers_ID = P.Pers_ID
				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 1) AS PTF ON PTF.Pers_ID = P.Pers_ID

	WHERE		PG.PersGmd_ID = @intID 
   
	RETURN

	END



-- Übersichtsblatt eines einzelnen Gemeindemitarbeiters - Funktionen - zuletzt geändert: 10.11.2020
IF	@intBericht = 131

	BEGIN

	SELECT		PGMA_ID, PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext, 
				PGMA_Beginn, PGMA_Ende
			   
	FROM		dbo.Personen AS P

				INNER JOIN
				dbo.Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID

				INNER JOIN
				dbo.PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion
			

	WHERE		PG.PersGmd_ID = @intID
			AND	PGMA_inaktuell = 0
   
	RETURN

	END


-- Übersichtsblatt eines einzelnen Gemeindemitarbeiters - Funktionen - Aufruf mit Pers_ID - zuletzt geändert: 12.11.2020
IF	@intBericht = 132

	BEGIN

	SELECT		PGMA_ID, PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext, 
				PGMA_Beginn, PGMA_Ende
			   
	FROM		dbo.Personen AS P

				INNER JOIN
				dbo.Akt_Gemeinde(@intID) AS PG ON PG.Pers_ID = P.Pers_ID

				INNER JOIN
				dbo.PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion
			

	WHERE		P.Pers_ID = @intID 
			AND	PGMA_inaktuell = 0
   
	RETURN

	END

			
			   




		

RETURN











GO
