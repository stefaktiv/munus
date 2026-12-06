USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Ressourcen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Ressourcen] 
           

@intID						int				= 0,
@intAufrufart				int				= 1,
@strKategorie				nvarchar(15)	= NULL,
@bRes_aktuell				bit				= 1,
@intPersFZ_ID				int				= 0
		

AS


SET NOCOUNT ON




-- Aufruf einer einzelnen Ressource anhand der übergebenen ID
IF	@intAufrufart = 1

	BEGIN
	SELECT	*
	FROM	dbo.Ressourcen
	WHERE	Res_ID = @intID
	END


-- Aufruf aller Ressourcen / Auswahlmöglichkeiten einer Freizeit
IF	@intAufrufart = 2

	BEGIN

	SELECT	Res_ID, FZ_ID, Pers_ID, XML_ID, Res_Sortierung, Res_Zugangscode, Res_max_gesamt, Res_max_männlich, Res_max_weiblich,
			Res_nur_männlich, Res_nur_weiblich, Res_Titel, Res_Onlinekomponente_sperren
			   
	FROM	dbo.Ressourcen
		   
	WHERE			FZ_ID = @intID
			AND		Res_Kategorie = @strKategorie
			AND		(Res_aktuell = @bRes_aktuell or @bRes_aktuell IS NULL)
	
	END


-- Aufruf aller Einzelwerte zu einer bestimmten Zusatzoption
IF	@intAufrufart = 3

	BEGIN

	-- Fehler mit Leerwerten abfangen
	IF	@intID = 0
		BEGIN
		SELECT		Res_ID, FZ_ID, Res_Sortierung, Res_Titel, Res_Onlinekomponente_sperren,
					Res_max_gesamt, 0 AS Res_belegt_gesamt, 0 AS Res_belegt_männlich, 0 AS Res_belegt_weiblich, 0 AS Frei_Gesamt
		FROM		dbo.Ressourcen
		WHERE		Res_ID = 0
		RETURN
		END



	SELECT	R.Res_ID, R.FZ_ID, Res_Sortierung, Res_Titel, Res_Onlinekomponente_sperren,
			Res_max_gesamt, CONVERT(INT, Anzahl_Gesamt) AS Res_belegt_gesamt, Anzahl_Männlich AS Res_belegt_männlich, Anzahl_Weiblich AS Res_belegt_weiblich,
			Frei_gesamt
			
	FROM	dbo.Ressourcen_Übersicht(NULL, @intID) R
		   
	WHERE	(Res_aktuell = @bRes_aktuell or @bRes_aktuell IS NULL)

	RETURN
	END




-- Aufruf aller Einzelwerte zu einer bestimmten Zusatzoption anhand bzw. unter Berücksichtigung der PersFZ_ID
IF	@intAufrufart = 4

	BEGIN

	DECLARE	@bRes_nur_männlich	bit	= NULL
	DECLARE @bRes_nur_weiblich	bit = NULL
	DECLARE @bRes_Teilnehmer	bit = NULL
	DECLARE @bRes_Begleitperson	bit = NULL
	DECLARE @bRes_Mitarbeiter	bit = NULL


	SELECT	@bRes_nur_männlich	= (	CASE WHEN Pers_Geschlecht		= 20				THEN 0 ELSE NULL END),
			@bRes_nur_weiblich	= (	CASE WHEN Pers_Geschlecht		= 10				THEN 0 ELSE NULL END),
			@bRes_Teilnehmer	= (	CASE WHEN PersFZ_Status_Person	>= 100	AND PersFZ_Status_Person < 200	THEN 1 ELSE NULL END),
			@bRes_Begleitperson = (	CASE WHEN PersFZ_Status_Person	>= 200	AND PersFZ_Status_Person < 300	THEN 1 ELSE NULL END),
			@bRes_Mitarbeiter	= (	CASE WHEN PersFZ_Status_Person	>= 300	AND PersFZ_Status_Person < 400	THEN 1 ELSE NULL END)
	FROM	dbo.PersFZ PFZ
			INNER JOIN
			dbo.Personen P	ON PFZ.Pers_ID = P.Pers_ID
	WHERE	PersFZ_ID = @intPersFZ_ID

	
	-- Die FZO-ID (kleinste Option der Freizeit) berechnen, wenn nur eine Anmelde-ID übergeben wurde
	IF	@intID = 0 AND @intPersFZ_ID > 0
		BEGIN

		SET	@intID	=	(	SELECT	Min(FZO_ID)
							FROM	dbo.PersFZ PFZ
									LEFT OUTER JOIN
									dbo.Freizeitoptionen FZO	ON	PFZ.FZ_ID = FZO.FZ_ID
							WHERE	PersFZ_ID = @intPersFZ_ID
						)

		END





	-- Jetzt die Auswahlmöglichkeiten mit Zusatzangaben zur Freizeitoption laden
	SELECT	R.Res_ID, R.FZ_ID, Res_Sortierung, Res_nur_männlich, Res_nur_weiblich, Res_Titel, Res_Onlinekomponente_sperren,
			Frei_gesamt, Frei_männlich, Frei_weiblich, Kosten,
			ISNULL((CASE WHEN PFR.PersFZ_ID > 0 THEN PFR.PersFZRes_ID ELSE PFR1.PersFZRes_ID END), 0) AS PersFZRes_ID,
			(CASE WHEN PFR.PersFZ_ID > 0 THEN 1 ELSE 0 END) AS Gebucht, 
			(CASE WHEN PFR1.PersFZ_ID > 0 THEN 1 ELSE 0 END) AS Gebucht_inaktuell		
			
	FROM	dbo.Ressourcen_Übersicht(NULL, @intID) R

			LEFT OUTER JOIN
			dbo.PersFZRes PFR		ON	R.Res_ID = PFR.Res_ID
								AND	PFR.PersFZ_ID = @intPersFZ_ID
								AND	PFR.PersFZRes_inaktuell = 0

			LEFT OUTER JOIN
			dbo.PersFZRes PFR1		ON	R.Res_ID = PFR1.Res_ID
								AND	PFR1.PersFZ_ID = @intPersFZ_ID
								AND	PFR1.PersFZRes_inaktuell = 1


	WHERE			(Res_Zielgruppe & 1 <> 0 OR @bRes_Teilnehmer IS NULL)
			AND		(Res_Zielgruppe & 2 <> 0 OR @bRes_Begleitperson IS NULL)
			AND		(Res_Zielgruppe & 4 <> 0 OR @bRes_Mitarbeiter IS NULL)
			AND		(Res_aktuell		= @bRes_aktuell or @bRes_aktuell IS NULL)
			AND		(Res_nur_männlich	= @bRes_nur_männlich or @bRes_nur_männlich IS NULL)
			AND		(Res_nur_weiblich	= @bRes_nur_weiblich or @bRes_nur_weiblich IS NULL)


	RETURN
	END



-- Aufruf der online zu stellenden Ressourcen nach FZ-ID und Kategorie
IF	@intAufrufart = 5

	BEGIN

	SELECT	Res_ID, Pers_ID, XML_ID, Res_Sortierung, Res_Zielgruppe, Res_Zugangscode, Res_nur_männlich, Res_nur_weiblich, Res_Kategorie,
			Res_Titel, Res_Buchung, Res_Buchung_Betrag
			   
	FROM	dbo.Ressourcen
		   
	WHERE			FZ_ID = @intID
			AND		Res_Kategorie = @strKategorie
			AND		Res_Onlinekomponente_sperren = 0
			AND		Res_aktuell = 1

	END


-- Aufruf der online zu stellenden Ressourcen nach FZO-ID
IF	@intAufrufart = 6

	BEGIN

	SELECT	Res_ID, Pers_ID, XML_ID, Res_Sortierung, Res_Zielgruppe, Res_Zugangscode, Res_nur_männlich, Res_nur_weiblich, Res_Kategorie,
			Res_Titel, Res_Buchung, Res_Buchung_Betrag
			   
	FROM	dbo.Ressourcen
		   
	WHERE			FZO_ID = @intID
			AND		Res_Onlinekomponente_sperren = 0
			AND		Res_aktuell = 1

	END




RETURN



GO
