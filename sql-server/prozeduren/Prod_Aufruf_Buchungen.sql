USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungen] 
           
	@intAufrufart		int		= 1,
	@intBK_ID			int		= NULL,
	@intFZ_ID			int		= NULL,
	@intUms_ID			int		= NULL,
	@dBeginn		datetime	= NULL,
	@dEnde			datetime	= NULL

		


AS  

  


-- Die Buchungen eines bestimmten Buchungskontos aufrufen
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		BU.BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, BU.Ums_ID, PersFZ_ID,
				(
				CASE WHEN Len(convert(varchar,BUK_Nummer))>=2 
				THEN convert(varchar,BUK_Nummer) 
				ELSE '0' + convert(varchar,BUK_Nummer) 
				END + ' ' + 
				CASE WHEN Len(convert(varchar,BK_Nummer))>=2 
				THEN convert(varchar,BK_Nummer) 
				ELSE '0' + convert(varchar,BK_Nummer) 
				END + ' ' + 
				BK_Titel) AS Buchungskonto, BUA_Kostenvoranschlag,
				Ums_Auftraggeber
				   
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

				INNER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Umsätze U				ON BU.Ums_ID = U.Ums_ID
		   
	WHERE		BU.BK_ID = @intBK_ID
			AND	(BU_Datum >= @dBeginn OR @dBeginn IS NULL)
			AND (BU_Datum <= @dEnde OR @dEnde IS NULL)
			AND	BU.BUA_ID <> 100

	RETURN

	END


-- Die Buchungen einer bestimmten Freizeit aufrufen
IF	@intAufrufart = 2
	
	BEGIN
    
	DECLARE	@intAnzahlTN int
	DECLARE	@intAnzahlMA int
	DECLARE	@intAnzahlBP int

	SET @intAnzahlTN = (	SELECT		COUNT(*) 
							FROM		dbo.PersFZ 
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_Status_Person < 200
									AND	PersFZ_Stornierung = 0
									AND PersFZ_Absage = 0)
		
	SET @intAnzahlMA = (	SELECT		COUNT(*) 
							FROM		dbo.PersFZ 
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_Status_Person >= 300
									AND	PersFZ_Stornierung = 0
									AND PersFZ_Absage = 0)
	
	SET @intAnzahlBP = (	SELECT		COUNT(*) 
							FROM		dbo.PersFZ 
							WHERE		FZ_ID=@intFZ_ID 
									AND PersFZ_Status_Person BETWEEN 200 AND 299
									AND	PersFZ_Stornierung = 0
									AND PersFZ_Absage = 0)


	-- Reguläre Kosten und Einnahmen
	SELECT			BU.BU_ID, Ums.Ums_ID, BU_Datum, BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 0 AS Gesamtsumme, 0 AS Kostenvoranschlag, Ums_Auftraggeber
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

					LEFT OUTER JOIN
					dbo.Umsätze Ums		ON BU.UMS_ID = Ums.Ums_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA_pro_PersFZ = 0
			AND		BUA_Kostenvoranschlag = 0


	-- Kostenvoranschläge ohne Gesamtsumme pro TN / MA / BP
	UNION
	
	SELECT			BU_ID, Ums_ID, BU_Datum, BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 0 AS Gesamtsumme, 1 AS Kostenvoranschlag, '' AS Ums_Auftraggeber
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA_pro_PersFZ = 0
			AND		BUA_Kostenvoranschlag = 1

	
	-- Gesamtsumem pro Teilnehmer
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlTN) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag, '' AS Ums_Auftraggeber
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (31, 131)


	-- Gesamtsumem pro Mitarbeiter
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlMA) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag, '' AS Ums_Auftraggeber
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (32, 132)


	-- Gesamtsumem pro Begleitperson
	UNION

	SELECT			BU_ID, Ums_ID, BU_Datum, (BU_Betrag * @intAnzahlBP) AS BU_Betrag, BU_Text, BU.BUA_ID, BUA_Titel, BU_gesperrt, 1 AS Gesamtsumme, 1 AS Kostenvoranschlag, '' AS Ums_Auftraggeber
				   
	FROM			dbo.Buchungen BU

					INNER JOIN
					dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

	WHERE			FZ_ID = @intFZ_ID
			AND		BUA_PersFZ = 0
			AND		BUA.BUA_ID IN (33, 133)


	RETURN

	END



-- Die Buchungen eines bestimmten Umsatzes aufrufen
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, Ums_ID, PersFZ_ID, BU.FZ_ID,
				(CONVERT(nvarchar, BUK_Nummer) + ' ' + (CONVERT(nvarchar, BK_Nummer)) + ' ' + BK_Titel) AS Buchungskonto
			
				   
	FROM		dbo.Buchungen BU
				
				INNER JOIN
				dbo.Buchungskonten BK ON BK.BK_ID = BU.BK_ID				
						
				INNER JOIN
				dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
				INNER JOIN
				dbo.Buchungskategorien BUK ON BUK.BUK_ID = BK.BUK_ID

	WHERE		Ums_ID = @intUms_ID
			AND	FZ_ID IS NULL
			AND	BUA_Kostenvoranschlag = 0

	UNION

	SELECT		BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, Ums_ID, PersFZ_ID, BU.FZ_ID,
				('FZ ID ' + CONVERT(nvarchar, F.FZ_ID) + ' ' + (FZ_Titel + ' in ' + FZ_Ort)     ) AS Buchungskonto
				   
	FROM		dbo.Buchungen BU
						
				INNER JOIN
				dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

	WHERE		Ums_ID = @intUms_ID
			AND	F.FZ_ID > 0
			AND	BUA_Kostenvoranschlag = 0

	RETURN

	END



-- Die letzten Buchungen aufrufen
IF	@intAufrufart = 4
	
	BEGIN

	SELECT		TOP 50		BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, Ums_ID, PersFZ_ID, Buchungskonto, BUA_Kostenvoranschlag, Ums_Auftraggeber
	
	FROM	(	SELECT		BU.BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, BU.Ums_ID, PersFZ_ID, 
							(CASE	WHEN Len(convert(varchar,BUK_Nummer))>=2 
									THEN convert(varchar,BUK_Nummer) 
									ELSE '0' + convert(varchar,BUK_Nummer) 
									END + ' ' + 
							CASE	WHEN Len(convert(varchar,BK_Nummer))>=2 
									THEN convert(varchar,BK_Nummer) 
									ELSE '0' + convert(varchar,BK_Nummer) 
									END + ' ' + BK_Titel) AS Buchungskonto, BUA_Kostenvoranschlag,
							Ums_Auftraggeber
				   
				FROM		dbo.Buchungen BU
											
							INNER JOIN
							dbo.Buchungskonten BK ON BK.BK_ID = BU.BK_ID				
						
							INNER JOIN
							dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
							INNER JOIN
							dbo.Buchungskategorien BUK ON BUK.BUK_ID = BK.BUK_ID

							LEFT OUTER JOIN
							dbo.Umsätze U	ON BU.Ums_ID = U.Ums_ID

				WHERE		FZ_ID IS NULL
						AND	BUA.BUA_ID <> 100

				UNION

				SELECT		BU.BU_ID, BU_Datum, BU_Betrag, BU_Text, BU_gesperrt, BU.Ums_ID, PersFZ_ID, 
							('FZ ID ' + CONVERT(nvarchar, F.FZ_ID) + ' ' + (FZ_Titel + ' in ' + FZ_Ort)) AS Buchungskonto, BUA_Kostenvoranschlag,
							Ums_Auftraggeber
			
							
				FROM		dbo.Buchungen BU
						
							INNER JOIN
							dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
							INNER JOIN
							dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

							LEFT OUTER JOIN
							dbo.Umsätze U	ON BU.Ums_ID = U.Ums_ID

								
				WHERE		F.FZ_ID > 0
						AND BUA.BUA_PersFZ_manuell = 1

			) AS TEMP

	ORDER BY BU_ID DESC

	RETURN

	END





-- QS Spende ohne Verknüpfung zu einem Spender / einer Person / Gemeinde / Organisation
IF	@intAufrufart = 96
	
	BEGIN

	SELECT		BU.BU_ID, BU.BK_ID, BU.Ums_ID, BUK_Nummer, BK_Nummer, BK_Titel, BU_Datum, BU_Betrag, BU_Text
	
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID
	
	WHERE		BUA_ID IN (	SELECT BUA_ID FROM dbo.Buchungsart WHERE BUA_Spendenquittung = 1)
			AND	(Pers_ID IS NULL AND Gmd_ID IS NULL AND Org_ID IS NULL)
			AND	(BU_Datum >= @dBeginn OR @dBeginn IS NULL)
			AND (BU_Datum <= @dEnde OR @dEnde IS NULL)

	RETURN

	END




-- QS Buchung und Umsatz passen nicht
IF	@intAufrufart = 97
	
	BEGIN

	SELECT		BU.BU_ID, BU.BK_ID, BU.Ums_ID, BUK_Nummer, BK_Nummer, BK_Titel, BU_Datum, BU_Betrag, BU_Text
	
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID
	
				INNER JOIN
				dbo.Umsätze Ums				ON BU.Ums_ID = Ums.Ums_ID


	RETURN

	END



-- QS Beleg fehlt
IF	@intAufrufart = 98
	
	BEGIN

	SELECT		BU_ID, BU.BK_ID, Ums_ID, 
				(CASE WHEN BUK_Nummer > 0 THEN BUK_Nummer ELSE 
				(CASE WHEN BU.FZ_ID > 0 THEN 0 ELSE 0 END) END) AS BUK_Nummer, 
				BK_Nummer, 
				(CASE WHEN BK_Nummer > 0 THEN BK_Titel ELSE (CASE WHEN BU.FZ_ID > 0 THEN FZ_Titel ELSE ''END) END) AS BK_Titel, 
				BU_Datum, BU_Betrag, BU_Text
	
	FROM		dbo.Buchungen BU

				LEFT OUTER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				LEFT OUTER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

				LEFT OUTER JOIN
				dbo.Freizeiten F			ON BU.FZ_ID = F.FZ_ID

	
	WHERE		BU_Beleg_fehlt=1

	
	
	RETURN

	END


-- Qualitätssicherung bei den Buchungen aufrufen
IF	@intAufrufart = 99
	
	BEGIN

	SELECT		BU_ID, BK_ID, BUA_ID, BU_Datum, BU_Betrag, BU_Text,
				(CASE WHEN BK_ID IS NULL THEN 1 ELSE 0 END) AS BK_ID_leer,
				(CASE WHEN BUA_ID IS NULL THEN 1 ELSE 0 END) AS BUA_ID_leer,
				(CASE WHEN BU_Datum IS NULL THEN 1 ELSE 0 END) AS BU_Datum_leer,
				(CASE WHEN BU_Betrag IS NULL OR BU_Betrag = 0 THEN 1 ELSE 0 END) AS BU_Betrag_leer,
				(CASE WHEN BU_Text IS NULL OR BU_Betrag = 0 THEN 1 ELSE 0 END) AS BU_Text_leer
				   
	FROM		dbo.Buchungen BU
		   
	WHERE		FZ_ID IS NULL
			AND	(	
				BK_ID IS NULL
			OR	BK_ID IS NULL
			OR	BUA_ID IS NULL
			OR	BUA_ID IS NULL
			OR	BU_Betrag IS NULL
			OR	BU_Betrag = 0
			OR	BU_Datum IS NULL
			OR	BU_Text IS NULL
			OR	BU_Text = ''
				)

	RETURN

	END






RETURN



GO
