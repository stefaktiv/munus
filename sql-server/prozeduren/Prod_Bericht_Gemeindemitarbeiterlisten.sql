USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Gemeindemitarbeiterlisten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[Prod_Bericht_Gemeindemitarbeiterlisten] 


@bintAufrufart					int				= 0,
@bPersGmd_Pastor				bit				= NULL,
@bPersGmd_Diakon				bit				= NULL,
@bPersGmd_Hausmeister			bit				= NULL,
@bPersGmd_KJE					bit				= NULL,
@bPersGmd_Jugendarbeit			bit				= NULL,
@bPersGmd_Teenagerarbeit		bit				= NULL,
@bPersGmd_Jungschararbeit		bit				= NULL,
@bPersGmd_Gemeindeunterricht	bit				= NULL,
@bPersGmd_Kinderarbeit			bit				= NULL,
@bPersGmd_Pfadfinderarbeit		bit				= NULL,
@bPersGmd_Frauenarbeit			bit				= NULL,
@bPersGmd_Männerarbeit			bit				= NULL,
@bPersGmd_Seniorenarbeit		bit				= NULL,
@bPersGmd_Gemeindebrief			bit				= NULL,
@bPersGmd_Sonntagsbrief			bit				= NULL,
@bPersGmd_Musik					bit				= NULL,
@bPersGmd_Technik				bit				= NULL,
@bPersGmd_Seelsorge				bit				= NULL,
@bPersGmd_Mitarbeiterpflege		bit				= NULL,
@bPersGmd_Vorstandsmitglied		bit				= NULL,
@bPersGmd_Ältester				bit				= NULL,
@bPersGmd_Gemeindeleiter		bit				= NULL,
@bPersGmd_Webmaster				bit				= NULL,
@bPersGmd_Kassierer				bit				= NULL


		

AS



-- Alle Datenfelder für den Bericht ausgeben
If	@bintAufrufart = 0

	BEGIN

	SELECT	Gmd_Name, Gmd_Ort, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geburtsort, Kat_Klartext AS Pers_Geschlecht, 
			Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Tel_Vorwahl, Tel_Rufnummer, Email_Adresse

	FROM	Personen P 
   
			INNER JOIN
			PersGmd PG ON P.Pers_ID = PG.Pers_ID
			
			INNER JOIN
		    Gemeinden G ON PG.Gmd_ID = G.Gmd_ID 

			LEFT OUTER JOIN
			Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

			LEFT OUTER JOIN
			Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
									AND	Kat_Wert = P.Pers_Geschlecht

	WHERE	PG.PersGmd_inaktuell = 0 
			AND G.Gmd_aktuell = 1 
			AND (PersGmd_Hauptamtlicher = 1 OR PersGmd_Mitarbeiter = 1)
			AND (PersGmd_Pastor				=	@bPersGmd_Pastor	OR	@bPersGmd_Pastor IS NULL)
			AND	(PersGmd_Diakon				=	@bPersGmd_Diakon	OR	@bPersGmd_Diakon IS NULL)
			AND (PersGmd_Hausmeister		=	@bPersGmd_Hausmeister	OR	@bPersGmd_Hausmeister IS NULL)
			AND	(PersGmd_KJE				=	@bPersGmd_KJE	OR	@bPersGmd_KJE IS NULL)
			AND (PersGmd_Jugendarbeit		=	@bPersGmd_Jugendarbeit	OR	@bPersGmd_Jugendarbeit IS NULL)
			AND (PersGmd_Teenagerarbeit		=	@bPersGmd_Teenagerarbeit	OR	@bPersGmd_Teenagerarbeit IS NULL)
			AND (PersGmd_Jungschararbeit	=	@bPersGmd_Jungschararbeit	OR	@bPersGmd_Jungschararbeit IS NULL)
			AND (PersGmd_Gemeindeunterricht	=	@bPersGmd_Gemeindeunterricht	OR	@bPersGmd_Gemeindeunterricht IS NULL)
			AND (PersGmd_Kinderarbeit		=	@bPersGmd_Kinderarbeit	OR	@bPersGmd_Kinderarbeit IS NULL)
			AND (PersGmd_Pfadfinderarbeit	=	@bPersGmd_Pfadfinderarbeit	OR	@bPersGmd_Pfadfinderarbeit IS NULL)
			AND (PersGmd_Frauenarbeit		=	@bPersGmd_Frauenarbeit	OR	@bPersGmd_Frauenarbeit IS NULL)
			AND (PersGmd_Männerarbeit		=	@bPersGmd_Männerarbeit	OR	@bPersGmd_Männerarbeit IS NULL)
			AND (PersGmd_Seniorenarbeit		=	@bPersGmd_Seniorenarbeit	OR	@bPersGmd_Seniorenarbeit IS NULL)
			AND (PersGmd_Gemeindebrief		=	@bPersGmd_Gemeindebrief	OR	@bPersGmd_Gemeindebrief IS NULL)
			AND (PersGmd_Sonntagsbrief		=	@bPersGmd_Sonntagsbrief	OR	@bPersGmd_Sonntagsbrief IS NULL)
			AND (PersGmd_Musik				=	@bPersGmd_Musik	OR	@bPersGmd_Musik IS NULL)
			AND (PersGmd_Technik			=	@bPersGmd_Technik	OR	@bPersGmd_Technik IS NULL)
			AND (PersGmd_Seelsorge			=	@bPersGmd_Seelsorge	OR	@bPersGmd_Seelsorge IS NULL)
			AND (PersGmd_Mitarbeiterpflege	=	@bPersGmd_Mitarbeiterpflege	OR	@bPersGmd_Mitarbeiterpflege IS NULL)
			AND (PersGmd_Vorstandsmitglied	=	@bPersGmd_Vorstandsmitglied	OR	@bPersGmd_Vorstandsmitglied IS NULL)
			AND (PersGmd_Ältester			=	@bPersGmd_Ältester	OR	@bPersGmd_Ältester IS NULL)
			AND (PersGmd_Gemeindeleiter		=	@bPersGmd_Gemeindeleiter	OR	@bPersGmd_Gemeindeleiter IS NULL)
			AND (PersGmd_Webmaster			=	@bPersGmd_Webmaster	OR	@bPersGmd_Webmaster IS NULL)
			AND (PersGmd_Kassierer			=	@bPersGmd_Kassierer	OR	@bPersGmd_Kassierer IS NULL)

	RETURN
	END

   
-- Es werden nur die E-Mailadressen benötigt
If	@bintAufrufart = 1

	BEGIN

	SELECT	Email_Adresse

	FROM	Personen P 
   
			INNER JOIN
			PersGmd PG ON P.Pers_ID = PG.Pers_ID
			
			INNER JOIN
		    Gemeinden G ON PG.Gmd_ID = G.Gmd_ID 

			INNER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 


	WHERE	PG.PersGmd_inaktuell = 0 
			AND G.Gmd_aktuell = 1 
			AND (PersGmd_Hauptamtlicher = 1 OR PersGmd_Mitarbeiter = 1)
			AND (PersGmd_Pastor				=	@bPersGmd_Pastor	OR	@bPersGmd_Pastor IS NULL)
			AND	(PersGmd_Diakon				=	@bPersGmd_Diakon	OR	@bPersGmd_Diakon IS NULL)
			AND (PersGmd_Hausmeister		=	@bPersGmd_Hausmeister	OR	@bPersGmd_Hausmeister IS NULL)
			AND	(PersGmd_KJE				=	@bPersGmd_KJE	OR	@bPersGmd_KJE IS NULL)
			AND (PersGmd_Jugendarbeit		=	@bPersGmd_Jugendarbeit	OR	@bPersGmd_Jugendarbeit IS NULL)
			AND (PersGmd_Teenagerarbeit		=	@bPersGmd_Teenagerarbeit	OR	@bPersGmd_Teenagerarbeit IS NULL)
			AND (PersGmd_Jungschararbeit	=	@bPersGmd_Jungschararbeit	OR	@bPersGmd_Jungschararbeit IS NULL)
			AND (PersGmd_Gemeindeunterricht	=	@bPersGmd_Gemeindeunterricht	OR	@bPersGmd_Gemeindeunterricht IS NULL)
			AND (PersGmd_Kinderarbeit		=	@bPersGmd_Kinderarbeit	OR	@bPersGmd_Kinderarbeit IS NULL)
			AND (PersGmd_Pfadfinderarbeit	=	@bPersGmd_Pfadfinderarbeit	OR	@bPersGmd_Pfadfinderarbeit IS NULL)
			AND (PersGmd_Frauenarbeit		=	@bPersGmd_Frauenarbeit	OR	@bPersGmd_Frauenarbeit IS NULL)
			AND (PersGmd_Männerarbeit		=	@bPersGmd_Männerarbeit	OR	@bPersGmd_Männerarbeit IS NULL)
			AND (PersGmd_Seniorenarbeit		=	@bPersGmd_Seniorenarbeit	OR	@bPersGmd_Seniorenarbeit IS NULL)
			AND (PersGmd_Gemeindebrief		=	@bPersGmd_Gemeindebrief	OR	@bPersGmd_Gemeindebrief IS NULL)
			AND (PersGmd_Sonntagsbrief		=	@bPersGmd_Sonntagsbrief	OR	@bPersGmd_Sonntagsbrief IS NULL)
			AND (PersGmd_Musik				=	@bPersGmd_Musik	OR	@bPersGmd_Musik IS NULL)
			AND (PersGmd_Technik			=	@bPersGmd_Technik	OR	@bPersGmd_Technik IS NULL)
			AND (PersGmd_Seelsorge			=	@bPersGmd_Seelsorge	OR	@bPersGmd_Seelsorge IS NULL)
			AND (PersGmd_Mitarbeiterpflege	=	@bPersGmd_Mitarbeiterpflege	OR	@bPersGmd_Mitarbeiterpflege IS NULL)
			AND (PersGmd_Vorstandsmitglied	=	@bPersGmd_Vorstandsmitglied	OR	@bPersGmd_Vorstandsmitglied IS NULL)
			AND (PersGmd_Ältester			=	@bPersGmd_Ältester	OR	@bPersGmd_Ältester IS NULL)
			AND (PersGmd_Gemeindeleiter		=	@bPersGmd_Gemeindeleiter	OR	@bPersGmd_Gemeindeleiter IS NULL)
			AND (PersGmd_Webmaster			=	@bPersGmd_Webmaster	OR	@bPersGmd_Webmaster IS NULL)
			AND (PersGmd_Kassierer			=	@bPersGmd_Kassierer	OR	@bPersGmd_Kassierer IS NULL)

	RETURN
	END



-- Es werden nur die E-Mailadressen der Jugendpastoren und Hauptamtlichen Kindermitarbeiter benötigt
If	@bintAufrufart = 2

	BEGIN

	SELECT	Email_Adresse

	FROM		Personen P 
   
			INNER JOIN
			PersGmd PG ON P.Pers_ID = PG.Pers_ID
			
			INNER JOIN
		    Gemeinden G ON PG.Gmd_ID = G.Gmd_ID 

			INNER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 


	WHERE		PG.PersGmd_inaktuell = 0 
			AND G.Gmd_aktuell = 1 
			AND (PersGmd_Hauptamtlicher = 1 OR PersGmd_Mitarbeiter = 1)
			AND	(
					(PersGmd_Kinderarbeit = 1 AND PersGmd_Hauptamtlicher = 1)
				OR	(PersGmd_Jugendarbeit = 1 AND PersGmd_Pastor = 1)
				)

	RETURN
	END




RETURN







GO
