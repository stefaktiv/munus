USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_Gmd_MA]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_Gmd_MA] 
           
@intAufrufart					int							= 1,
@intBenutzer_ID					int							= 0,
@strGmd_Konfession				nvarchar(50)				= NULL,
@strGmd_Erwachsenenverband			nvarchar(50)				= NULL,
@intTage_seit_Aktualisierung	int 						= NULL,
@intPGMA_Art					int							= NULL,
@intPGMA_Funktion				int							= NULL,
@intPGMA_inaktuell				int							= 0,
@intNPG_ID						int							= NULL


	

AS  

SET NOCOUNT ON



--Zuerst prüfen, ob der Benutzer die benötigte Berechtigung für den Newsletterversand hat
DECLARE	@bBenutzer_Newsletter	bit

SET	@bBenutzer_Newsletter =	( SELECT Benutzer_Newsletter FROM dbo.Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

IF	@bBenutzer_Newsletter = 0
	BEGIN
	SELECT	-1 AS Rückmeldung, 'Der Benutzer mit ID ' + @intBenutzer_ID + ' verfügt nicht über die nötige Berechtigung zum Newsletterversand' AS Rückmeldung_Freitext
	RETURN
	END






-- Die Liste der Funktionen der möglichen Gemeindemitarbeiten soll erstellt / befüllt werden
IF	@intAufrufart = 1
	
	BEGIN

	
	--Die bisher eingetragenen Werte des Benutzers löschen
	DELETE	FROM	dbo.Newsletter_PersGmd
	WHERE	Benutzer_ID = @intBenutzer_ID


	--Jetzt die Katalogwerte einsetzen
	INSERT INTO	dbo.Newsletter_PersGmd	(	Benutzer_ID, PGMA_Funktion, PGMA_Funktion_Klartext, NPG_ausgewählt)
	SELECT		@intBenutzer_ID, Kat_Wert, Kat_Klartext, 0
	FROM		dbo.IS_Gemeindemitarbeiter_Katalog

	SELECT	1 AS Erfolgsmeldung		

	RETURN
	END


-- Die Liste der Funktionen der möglichen Gemeindemitarbeitern soll geladen werden
IF	@intAufrufart = 2
	
	BEGIN

	--Zuletzt noch die Liste laden
	SELECT		NPG_ID, PGMA_Funktion, PGMA_Funktion_Klartext
	FROM		dbo.Newsletter_PersGmd
	WHERE		Benutzer_ID = @intBenutzer_ID
			AND	NPG_ausgewählt = 0

	RETURN
	END



-- Die Liste der ausgewählten Funktionen für die Suche nach Gemeindemitarbeitern soll geladen werden
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		NPG_ID, PGMA_Funktion, PGMA_Funktion_Klartext
	FROM		dbo.Newsletter_PersGmd
	WHERE		Benutzer_ID = @intBenutzer_ID
			AND	NPG_ausgewählt = 1

	RETURN
	END



-- Auswahl eines Wertes für die Suche
IF	@intAufrufart = 4
	
	BEGIN

	UPDATE		dbo.Newsletter_PersGmd
	SET			NPG_ausgewählt = 1
	WHERE		NPG_ID = @intNPG_ID
			AND Benutzer_ID = @intBenutzer_ID


	SELECT @@ROWCOUNT AS Erfolgsmeldung

	RETURN

	END


-- Abwahl eines Wertes für die Suche
IF	@intAufrufart = 5
	
	BEGIN

	UPDATE		dbo.Newsletter_PersGmd
	SET			NPG_ausgewählt = 0
	WHERE		NPG_ID = @intNPG_ID
			AND Benutzer_ID = @intBenutzer_ID


	SELECT @@ROWCOUNT AS Erfolgsmeldung

	RETURN

	END



-- Alle ausgewählten Werte sollen abgewählt werden
IF	@intAufrufart = 6
	
	BEGIN
	
	UPDATE		dbo.Newsletter_PersGmd
	SET			NPG_ausgewählt = 0
	WHERE		Benutzer_ID = @intBenutzer_ID

	SELECT @@ROWCOUNT AS Erfolgsmeldung

	RETURN
	END


-- Alle verfügbaren Werte sollen ausgewählt werden
IF	@intAufrufart = 7
	
	BEGIN
	
	UPDATE		dbo.Newsletter_PersGmd
	SET			NPG_ausgewählt = 1
	WHERE		Benutzer_ID = @intBenutzer_ID

	SELECT @@ROWCOUNT AS Erfolgsmeldung

	RETURN
	END



-- Die eigentliche Suchabfrage starten: nach Personen gruppiert
IF	@intAufrufart = 11
	
	BEGIN

	SELECT	P.Pers_ID, PE.PersEmail_ID, G.Gmd_ID,
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Email_Adresse, 
			Gmd_Name, Gmd_Ort, PG.PersGmd_ID, PersGmd_Link_ZC

	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, 0) PE ON PE.Pers_ID = P.Pers_ID
		 
			INNER JOIN 
			dbo.PersGmd PG ON P.Pers_ID = PG.Pers_ID 

			INNER JOIN
			dbo.PersGmd_Mitarbeiter PGMA	ON	PGMA.PersGmd_ID = PG.PersGmd_ID

			INNER JOIN 
			dbo.Gemeinden G ON PG.Gmd_ID = G.Gmd_ID
		   
	WHERE	PG.PersGmd_inaktuell = 0  

			AND		PGMA_inaktuell = 0
			AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND		(PGMA_Art = @intPGMA_Art OR @intPGMA_Art IS NULL)
			AND		PGMA_Funktion IN	(	SELECT PGMA_Funktion FROM dbo.Newsletter_PersGmd WHERE Benutzer_ID = @intBenutzer_ID AND NPG_ausgewählt = 1)
			AND     (	(DATEDIFF(d, PersGmd_Letzte_Änderung, { fn NOW() })) >= @intTage_seit_Aktualisierung 
						OR 
						@intTage_seit_Aktualisierung IS NULL
					)

	GROUP BY	P.Pers_ID, PE.PersEmail_ID, G.Gmd_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				Email_Adresse, Gmd_Name, Gmd_Ort, PG.PersGmd_ID, PersGmd_Link_ZC

	RETURN

	END




-- Die eigentliche Suchabfrage starten: nach E-Mailadressen gruppiert
IF	@intAufrufart = 12
	
	BEGIN

	SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,
			PE.Email_ID, Email_Adresse

	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Emailadresse(0, 0, NULL, 0) PE ON PE.Pers_ID = P.Pers_ID
		 
			INNER JOIN 
			dbo.PersGmd PG ON P.Pers_ID = PG.Pers_ID 

			INNER JOIN
			dbo.PersGmd_Mitarbeiter PGMA	ON	PGMA.PersGmd_ID = PG.PersGmd_ID

			INNER JOIN 
			dbo.Gemeinden G ON PG.Gmd_ID = G.Gmd_ID
		   
	WHERE	PG.PersGmd_inaktuell = 0  

			AND		PGMA_inaktuell = 0
			AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND		(PGMA_Art = @intPGMA_Art OR @intPGMA_Art IS NULL)
			AND		PGMA_Funktion IN	(	SELECT PGMA_Funktion FROM Newsletter_PersGmd WHERE Benutzer_ID = @intBenutzer_ID AND NPG_ausgewählt = 1)

	GROUP BY	PE.Email_ID, Email_Adresse, 
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht

	RETURN

	END



-- Die eigentliche Suchabfrage starten: nach Personen gruppiert - Postversand
IF	@intAufrufart = 13
	
	BEGIN

	SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,  
			PA.PersAdr_ID, PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
			G.Gmd_ID, Gmd_Name, Gmd_Ort


	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Adresse(0, 0) PA ON PA.Pers_ID = P.Pers_ID
		 
			INNER JOIN 
			dbo.PersGmd PG ON P.Pers_ID = PG.Pers_ID 

			INNER JOIN
			dbo.PersGmd_Mitarbeiter PGMA	ON	PGMA.PersGmd_ID = PG.PersGmd_ID

			INNER JOIN 
			dbo.Gemeinden G ON PG.Gmd_ID = G.Gmd_ID
		   
	WHERE	PG.PersGmd_inaktuell = 0  

			AND		PGMA_inaktuell = 0
			AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND		(PGMA_Art = @intPGMA_Art OR @intPGMA_Art IS NULL)
			AND		PGMA_Funktion IN	(	SELECT PGMA_Funktion FROM Newsletter_PersGmd WHERE Benutzer_ID = @intBenutzer_ID AND NPG_ausgewählt = 1)

	GROUP BY	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				PA.PersAdr_ID, PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
				G.Gmd_ID, Gmd_Name, Gmd_Ort

	RETURN

	END


-- Die eigentliche Suchabfrage starten: nach Adresse gruppiert - Postversand
IF	@intAufrufart = 14
	
	BEGIN

	SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,  
			PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
			G.Gmd_ID, Gmd_Name, Gmd_Ort

	FROM	dbo.Personen P

			INNER JOIN
			dbo.Akt_Adresse(0, 0) PA ON PA.Pers_ID = P.Pers_ID
		 
			INNER JOIN 
			dbo.PersGmd PG ON P.Pers_ID = PG.Pers_ID 

			INNER JOIN
			dbo.PersGmd_Mitarbeiter PGMA	ON	PGMA.PersGmd_ID = PG.PersGmd_ID

			INNER JOIN 
			dbo.Gemeinden G ON PG.Gmd_ID = G.Gmd_ID
		   
	WHERE	PG.PersGmd_inaktuell = 0  

			AND		PGMA_inaktuell = 0
			AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND		(PGMA_Art = @intPGMA_Art OR @intPGMA_Art IS NULL)
			AND		PGMA_Funktion IN	(	SELECT PGMA_Funktion FROM Newsletter_PersGmd WHERE Benutzer_ID = @intBenutzer_ID AND NPG_ausgewählt = 1)

	GROUP BY	PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				G.Gmd_ID, Gmd_Name, Gmd_Ort

	RETURN

	END





RETURN
	

GO
