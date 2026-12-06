USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter] 
           
		@dGeburtstag_von	date			= NULL,
		@dGeburtstag_bis	date			= NULL,
		@intGeschlecht		int				= NULL,
		@intFZ_ID_excl		int				= NULL,
		@intFZ_ID_incl_TN	int				= NULL,
		@intFZ_ID_incl_MA	int				= NULL,
		@dPersFZ_excl_von	date			= NULL,
		@dPersFZ_excl_bis	date			= NULL,
		@strBundesland		nvarchar(50)	= NULL,
		@strBezirk			nvarchar(50)	= NULL,
		@strKreis			nvarchar(50)	= NULL,
		@intAusgabeformat	int				= 1
		


AS  




-- Variante 1: nach Personen gruppiert - ohne Adressen
IF	@intAusgabeformat = 0

	BEGIN

	SELECT	P.Pers_ID, PE.PersEmail_ID, 
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			Email_Adresse
			   
	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, NULL) AS PE	ON		PE.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

			LEFT OUTER JOIN
			(SELECT PersFZ_ID, FZ_ID, Pers_ID, PersFZ_Status_Person FROM dbo.PersFZ WHERE PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste = 0) As PFZ ON PFZ.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Freizeiten AS F ON PFZ.FZ_ID = F.FZ_ID
		   
	WHERE			(Pers_Geburtsdatum <= @dGeburtstag_von OR @dGeburtstag_von IS NULL)

	        AND		(Pers_Geburtsdatum >= @dGeburtstag_bis OR @dGeburtstag_bis IS NULL)
				
			AND		(Pers_Geschlecht = @intGeschlecht OR @intGeschlecht IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT	Pers_ID 
											FROM	dbo.PersFZ 
											WHERE	FZ_ID = @intFZ_ID_excl)) OR @intFZ_ID_excl IS NULL)

	        AND		((F.FZ_ID = @intFZ_ID_incl_TN AND PersFZ_Status_Person < 200) OR @intFZ_ID_incl_TN IS NULL)
				
	        AND		((F.FZ_ID = @intFZ_ID_incl_MA AND PersFZ_Status_Person >= 300) OR @intFZ_ID_incl_MA IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT		Pers_ID 
											FROM		dbo.PersFZ 
														INNER JOIN 
														dbo.Freizeiten ON PersFZ.FZ_ID = Freizeiten.FZ_ID 
											WHERE		PersFZ_Absage = 0 
													AND PersFZ_Stornierung = 0 
													AND	PersFZ_Warteliste = 0 
													AND FZ_Beginn >= @dPersFZ_excl_von 
													AND FZ_Ende <= @dPersFZ_excl_bis)) OR @dPersFZ_excl_von IS NULL)
														
	        AND		(Adr_Bundesland_Klartext = @strBundesland OR @strBundesland IS NULL)

	        AND		(Adr_Bezirk_Klartext = @strBezirk OR @strBezirk IS NULL)

		    AND		(Adr_Kreis_Klartext = @strKreis OR @strKreis IS NULL)

	GROUP BY	P.Pers_ID, PE.PersEmail_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Email_Adresse, Pers_Geschlecht

	END



-- Variante 2: nach E-Mailadressen gruppieren - ohne Adressen
IF	@intAusgabeformat = 1

	BEGIN


	SELECT	P.Pers_ID, E.Email_ID,
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			Email_Adresse
			   
	FROM	dbo.Personen P

			INNER JOIN
			(	SELECT		Email_ID, Min(Pers_ID) AS Pers_ID
				FROM		dbo.PersEmail
				WHERE		PersEmail_inaktuell=0
				GROUP BY	Email_ID) AS KID ON KID.Pers_ID = P.Pers_ID

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, NULL) AS E	ON		E.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

			LEFT OUTER JOIN
			(SELECT PersFZ_ID, FZ_ID, Pers_ID, PersFZ_Status_Person FROM dbo.PersFZ WHERE PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste=0) As PFZ ON PFZ.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Freizeiten AS F ON PFZ.FZ_ID = F.FZ_ID
		   
	WHERE			(Pers_Geburtsdatum <= @dGeburtstag_von OR @dGeburtstag_von IS NULL)

	        AND		(Pers_Geburtsdatum >= @dGeburtstag_bis OR @dGeburtstag_bis IS NULL)
				
			AND		(Pers_Geschlecht = @intGeschlecht OR @intGeschlecht IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT	Pers_ID 
											FROM	dbo.PersFZ 
											WHERE	FZ_ID = @intFZ_ID_excl)) OR @intFZ_ID_excl IS NULL)

	        AND		((F.FZ_ID = @intFZ_ID_incl_TN AND PersFZ_Status_Person < 200) OR @intFZ_ID_incl_TN IS NULL)
				
	        AND		((F.FZ_ID = @intFZ_ID_incl_MA AND PersFZ_Status_Person >= 300) OR @intFZ_ID_incl_MA IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT		Pers_ID 
											FROM		dbo.PersFZ 
														INNER JOIN 
														dbo.Freizeiten ON PersFZ.FZ_ID = Freizeiten.FZ_ID 
											WHERE		PersFZ_Absage = 0 
													AND PersFZ_Stornierung = 0 
													AND PersFZ_Warteliste = 0 
													AND FZ_Beginn >= @dPersFZ_excl_von 
													AND FZ_Ende <= @dPersFZ_excl_bis)) OR @dPersFZ_excl_von IS NULL)
														
	        AND		(Adr_Bundesland_Klartext = @strBundesland OR @strBundesland IS NULL)

	        AND		(Adr_Bezirk_Klartext = @strBezirk OR @strBezirk IS NULL)

		    AND		(Adr_Kreis_Klartext = @strKreis OR @strKreis IS NULL)

	GROUP BY	E.Email_ID, Email_Adresse, P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht

	END



-- Variante 3: nach Personen gruppiert - mit Adressen
IF	@intAusgabeformat = 2

	BEGIN

	SELECT	P.Pers_ID, PA.PersAdr_ID, PersEmail_ID, 
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			Email_Adresse, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort
			   
	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, NULL) AS E ON		E.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

			LEFT OUTER JOIN
			(SELECT PersFZ_ID, FZ_ID, Pers_ID, PersFZ_Status_Person FROM dbo.PersFZ WHERE PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste = 0) As PFZ ON PFZ.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Freizeiten AS F ON PFZ.FZ_ID = F.FZ_ID
		   
	WHERE			(Pers_Geburtsdatum <= @dGeburtstag_von OR @dGeburtstag_von IS NULL)

	        AND		(Pers_Geburtsdatum >= @dGeburtstag_bis OR @dGeburtstag_bis IS NULL)
				
			AND		(Pers_Geschlecht = @intGeschlecht OR @intGeschlecht IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT	Pers_ID 
											FROM	dbo.PersFZ 
											WHERE	FZ_ID = @intFZ_ID_excl)) OR @intFZ_ID_excl IS NULL)

	        AND		((F.FZ_ID = @intFZ_ID_incl_TN AND PersFZ_Status_Person < 200) OR @intFZ_ID_incl_TN IS NULL)
				
	        AND		((F.FZ_ID = @intFZ_ID_incl_MA AND PersFZ_Status_Person >= 300) OR @intFZ_ID_incl_MA IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT		Pers_ID 
											FROM		dbo.PersFZ 
														INNER JOIN 
														dbo.Freizeiten ON PersFZ.FZ_ID = Freizeiten.FZ_ID 
											WHERE		PersFZ_Absage = 0 
													AND PersFZ_Stornierung = 0
													AND PersFZ_Warteliste = 0 
													AND FZ_Beginn >= @dPersFZ_excl_von 
													AND FZ_Ende <= @dPersFZ_excl_bis)) OR @dPersFZ_excl_von IS NULL)
														
	        AND		(Adr_Bundesland_Klartext = @strBundesland OR @strBundesland IS NULL)

	        AND		(Adr_Bezirk_Klartext = @strBezirk OR @strBezirk IS NULL)

		    AND		(Adr_Kreis_Klartext = @strKreis OR @strKreis IS NULL)

	GROUP BY	P.Pers_ID, PA.PersAdr_ID, PersEmail_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				Email_Adresse, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort

	RETURN

	END



-- Variante 3: nach E-Mailadressen gruppiert - mit Adressen
IF	@intAusgabeformat = 3

	BEGIN


	SELECT	P.Pers_ID, PA.PersAdr_ID, E.Email_ID,
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			Email_Adresse, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort
			   
	FROM	dbo.Personen P
			
			INNER JOIN
			(	SELECT		Email_ID, Min(Pers_ID) AS Pers_ID
				FROM		dbo.PersEmail
				WHERE		PersEmail_inaktuell=0
				GROUP BY	Email_ID) AS KID ON KID.Pers_ID = P.Pers_ID

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, NULL) AS E ON	E.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

			LEFT OUTER JOIN
			(SELECT PersFZ_ID, FZ_ID, Pers_ID, PersFZ_Status_Person FROM dbo.PersFZ WHERE PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste = 0) As PFZ ON PFZ.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Freizeiten AS F ON PFZ.FZ_ID = F.FZ_ID
		   
	WHERE			(Pers_Geburtsdatum <= @dGeburtstag_von OR @dGeburtstag_von IS NULL)

	        AND		(Pers_Geburtsdatum >= @dGeburtstag_bis OR @dGeburtstag_bis IS NULL)
				
			AND		(Pers_Geschlecht = @intGeschlecht OR @intGeschlecht IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT	Pers_ID 
											FROM	dbo.PersFZ 
											WHERE	FZ_ID = @intFZ_ID_excl)) OR @intFZ_ID_excl IS NULL)

	        AND		((F.FZ_ID = @intFZ_ID_incl_TN AND PersFZ_Status_Person < 200) OR @intFZ_ID_incl_TN IS NULL)
				
	        AND		((F.FZ_ID = @intFZ_ID_incl_MA AND PersFZ_Status_Person >= 300) OR @intFZ_ID_incl_MA IS NULL)

		    AND		((P.Pers_ID NOT IN (	SELECT		Pers_ID 
											FROM		dbo.PersFZ 
														INNER JOIN 
														dbo.Freizeiten ON PersFZ.FZ_ID = Freizeiten.FZ_ID 
											WHERE		PersFZ_Absage = 0 
													AND PersFZ_Stornierung = 0
													AND PersFZ_Warteliste = 0 
													AND FZ_Beginn >= @dPersFZ_excl_von 
													AND FZ_Ende <= @dPersFZ_excl_bis)) OR @dPersFZ_excl_von IS NULL)
														
	        AND		(Adr_Bundesland_Klartext = @strBundesland OR @strBundesland IS NULL)

	        AND		(Adr_Bezirk_Klartext = @strBezirk OR @strBezirk IS NULL)

		    AND		(Adr_Kreis_Klartext = @strKreis OR @strKreis IS NULL)

	GROUP BY	E.Email_ID, Email_Adresse, P.Pers_ID, PA.PersAdr_ID,  Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort

	RETURN

	END




RETURN


GO
