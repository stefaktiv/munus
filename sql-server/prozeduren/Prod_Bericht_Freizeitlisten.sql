USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitlisten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitlisten] 
           
	@intFZ_ID			int,
	@intBericht			int,
	@strÜberschrift		nvarchar(150)	= NULL,
	@intListenart		int				= 1,
	@dBeginn			date			= NULL,
	@dEnde				date			= NULL
		

AS





-- Datengrundlage für die Finanzübersicht
IF @intBericht = 71

	BEGIN
    
	DECLARE	@intAnzahlTN int
	DECLARE	@intAnzahlMA int
	DECLARE	@intAnzahlBP int

	SET @intAnzahlTN = (	SELECT		COUNT(*) 
							FROM		dbo.IS_Anmeldungen_Aktuell 
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_IST_Teilnehmer = 1
						)
		
	SET @intAnzahlMA = (	SELECT		COUNT(*) 
							FROM		dbo.IS_Anmeldungen_Aktuell 
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_IST_Mitarbeiter = 1
						)
	
	SET @intAnzahlBP = (	SELECT		COUNT(*) 
							FROM		dbo.IS_Anmeldungen_Aktuell  
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_IST_BP = 1
						)


	-- Reguläre Kosten und Einnahmen
	SELECT			BU_ID, Ums_ID, BU_Datum, BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 0 AS Gesamtsumme, 0 AS Kostenvoranschlag
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA_pro_PersFZ = 0
			AND		BUA_Kostenvoranschlag = 0


	-- Kostenvoranschläge
	UNION
	
	SELECT			BU_ID, Ums_ID, BU_Datum, BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 0 AS Gesamtsumme, 1 AS Kostenvoranschlag
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA_pro_PersFZ = 0
			AND		BUA_Kostenvoranschlag = 1

	
	-- Gesamtsumem pro Teilnehmer
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlTN) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (31, 131)


	-- Gesamtsumem pro Mitarbeiter
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlMA) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (32, 132)


	-- Gesamtsumem pro Begleitperson
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlBP) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (33, 133)


	RETURN

	END


-- Buchungsliste EÜR der Freizeit
IF	@intBericht = 72

	BEGIN
	SELECT		BU_ID, Ums_ID, BU.PersFZ_ID, BU.BUS_ID, BU_Datum, BU_Betrag, 
				(CASE WHEN P.Pers_ID IS NULL THEN BU_Text ELSE BU_Text + ' ' + Pers_Vorname + ' ' + Pers_Nachname END) AS BU_Text, 
				BU.BUA_ID, BUA_Titel, BU_gesperrt, 0 AS Gesamtsumme, 0 AS Kostenvoranschlag
				   
	FROM		Buchungen BU

				INNER JOIN
				Freizeiten F ON F.FZ_ID = BU.FZ_ID

				INNER JOIN
				Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				PersFZ PFZ				ON BU.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				Personen P				ON PFZ.Pers_ID = P.Pers_ID
		   
	WHERE		F.FZ_ID = @intFZ_ID
			AND	BU.BUA_ID <> 100
			AND BK_ID IS NULL
			AND	BUA_Kostenvoranschlag = 0

	RETURN

	END


-- Buchungsliste EÜR der Freizeit mit Unterscheidung von Einnahmen / Ausgaben
IF	@intBericht = 73

	BEGIN

	DECLARE	@intKleinerAls0 int
	DECLARE	@intGrößerAls0 int

	IF	@intListenart = 1
		SET @intGrößerAls0 = 0

	IF	@intListenart = 2
		SET @intKleinerAls0 = 0


	SELECT		BU_ID, Ums_ID, BU.PersFZ_ID, BU.BUS_ID, BU_Datum, BU_Betrag, 
				(CASE WHEN P.Pers_ID IS NULL THEN BU_Text ELSE BU_Text + ' ' + Pers_Vorname + ' ' + Pers_Nachname END) AS BU_Text, 
				BU.BUA_ID, BUA_Titel, BU_gesperrt
				   
	FROM		Buchungen BU

				INNER JOIN
				Freizeiten F ON F.FZ_ID = BU.FZ_ID

				INNER JOIN
				Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				PersFZ PFZ				ON BU.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				Personen P				ON PFZ.Pers_ID = P.Pers_ID
		   
	WHERE		F.FZ_ID = @intFZ_ID
			AND	BU.BUA_ID <> 100
			AND BK_ID IS NULL
			AND	BUA_Kostenvoranschlag = 0
			AND	(BU_Betrag < @intKleinerAls0 OR @intKleinerAls0 IS NULL)
			AND	(BU_Betrag > @intGrößerAls0 OR @intGrößerAls0 IS NULL)
			AND	(BU_Datum >= @dBeginn OR @dBeginn IS NULL)
			AND	(BU_Datum <= @dEnde OR @dEnde IS NULL)

	RETURN

	END

	

-- Datengrundlage für die Teilnehmerlistenanforderung
IF @intBericht = 74

	BEGIN

	SELECT	FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, FZ_Ort, FZ_Beginn, FZ_Ende, FZ_online_MA_ZC,
			@strÜberschrift AS Überschrift

	FROM	dbo.Freizeiten

	WHERE	FZ_ID = @intFZ_ID

	END



-- Statistik der TN nach Verbänden anhand der Gemeindekennzahlen
IF @intBericht = 82

	BEGIN

	SELECT	@intFZ_ID AS FZ_ID, G.VER_ID, G.VER_Name,
			COUNT(DISTINCT Adr_ID) AS Anzahl_Gesamt,
			COUNT(DISTINCT (CASE WHEN PersFZ_IST_Teilnehmer = 1 THEN Adr_ID END)) AS Anzahl_TN,
			COUNT(DISTINCT (CASE WHEN PersFZ_IST_BP = 1 THEN Adr_ID END)) AS Anzahl_BP,
			COUNT(DISTINCT (CASE WHEN PersFZ_IST_Mitarbeiter = 1 THEN Adr_ID END)) AS Anzahl_MA
	
	FROM	[dbo].[IS_Anmeldungen_Aktuell] PFZ

			INNER JOIN
			[dbo].[Akt_Adresse](0, NULL) PA	ON	PA.Pers_ID = PFZ.Pers_ID

			INNER JOIN
		
			(	SELECT		PLZ_Gemeinde_Schlüssel, MIN(VER_ID) AS VER_ID
				FROM		[Zentraldateien].[dbo].[PLZVorwahl] PV		
				GROUP BY	PLZ_Gemeinde_Schlüssel
			)	AS PV			
			
			ON PA.Adr_Gemeinde_Schlüssel COLLATE DATABASE_DEFAULT = PV.PLZ_Gemeinde_Schlüssel COLLATE DATABASE_DEFAULT

			INNER JOIN
			dbo.Verbände G	ON G.VER_ID = PV.VER_ID

			WHERE		FZ_ID = @intFZ_ID

	GROUP BY	G.VER_ID, G.VER_Name















	END





		

RETURN









GO
