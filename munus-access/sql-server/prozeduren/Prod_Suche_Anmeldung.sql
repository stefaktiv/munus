USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Anmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Suche_Anmeldung] 
           
		@intAufrufart						int				= 1,    --  0
		@intPersFZ_ID						int				= NULL, --  1
		@intFZ_ID							int				= NULL, --  2
		@strFZ_Titel						nvarchar(100)	= NULL, --  3 
		@strFZ_Ort							nvarchar(50)	= NULL, --  4
		@intFZ_Art							nvarchar(20)	= NULL, --  5
		@strPers_Vorname					nvarchar(50)	= NULL, --  6 
		@strPers_Nachname					nvarchar(50)	= NULL, --  7
		@dPers_Geburtsdatum					date			= NULL, --  8
		@intPersFZ_Status_Person			int				= NULL, --  9
		@dPersFZ_Anmeldedatum				date			= NULL, -- 10
		@dFZ_Beginn							date			= NULL, -- 11
		@dFZ_Beginn_Von						date			= NULL, -- 12
		@dFZ_Beginn_Bis						date			= NULL, -- 13
		@bPersFZ_Freizeitbrief_verschickt	bit				= NULL  -- 14



AS

SET NOCOUNT ON



-- Suche nach einer Anmeldung aus dem Hauptmenü heraus
IF	@intAufrufart = 1

	BEGIN

	SELECT PersFZ_ID, F.FZ_ID, FZ_Titel, FZ_Ort, P.Pers_ID, Pers_Nachname, Pers_Vorname

	FROM	Freizeiten F 
		
			INNER JOIN 
			PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID 
		
			INNER JOIN 
			Personen P ON PFZ.Pers_ID = P.Pers_ID

	WHERE		(PersFZ_ID = @intPersFZ_ID OR @intPersFZ_ID IS NULL)
			AND	(PersFZ_Status_Person = @intPersFZ_Status_Person OR @intPersFZ_Status_Person IS NULL)
			AND	(F.FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
			AND	(FZ_Titel LIKE [dbo].[Suchstring](@strFZ_Titel) OR @strFZ_Titel IS NULL)
			AND	(FZ_Ort LIKE [dbo].[Suchstring](@strFZ_Ort) OR @strFZ_Ort IS NULL)
			AND	(FZ_Art = @intFZ_Art OR @intFZ_Art IS NULL)
			AND	(Pers_Vorname LIKE [dbo].[Suchstring](@strPers_Vorname)  OR @strPers_Vorname IS NULL)        
			AND	(Pers_Nachname LIKE [dbo].[Suchstring](@strPers_Nachname)  OR @strPers_Nachname IS NULL)
			AND	(Pers_Geburtsdatum = @dPers_Geburtsdatum OR @dPers_Geburtsdatum IS NULL)
			AND	(PersFZ_Anmeldedatum > @dPersFZ_Anmeldedatum OR @dPersFZ_Anmeldedatum IS NULL)
			AND	(FZ_Beginn = @dFZ_Beginn OR @dFZ_Beginn IS NULL)
			AND	(FZ_Beginn >= @dFZ_Beginn_Von OR @dFZ_Beginn_Von IS NULL)
			AND	(FZ_Beginn <= @dFZ_Beginn_Bis OR @dFZ_Beginn_Bis IS NULL)
			AND (PersFZ_Freizeitbrief_verschickt = @bPersFZ_Freizeitbrief_verschickt OR @bPersFZ_Freizeitbrief_verschickt IS NULL)

	END



-- Suche nach einer Anmeldung aus dem Finanzmenü heraus
IF	@intAufrufart = 2

	BEGIN

	SELECT	PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, Offene_Anzahlung, Offene_Anzahlungen, Offene_Restzahlung, 
			Offene_Restzahlungen, FZ_Art, Bezahlter_Betrag, PersFZ_Rabattberechtigt, Count(*) AS Trefferzahl, 2 AS Rückgabeart

	FROM	(	SELECT		PFZ.PersFZ_ID, PFZ.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, FZ_Titel, FZ_Ort, Bezahlter_Betrag,
							
							(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,
							
							(CASE WHEN Rabatt <> 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt,

							(	CASE	WHEN FZ_Preis - Rabatt < FZ_Anzahlung 
										THEN FZ_Preis - Rabatt - Bezahlter_Betrag
										ELSE FZ_Anzahlung - Bezahlter_Betrag END) AS Offene_Anzahlung,

							(	CASE	WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
												(ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
										THEN - 1 
										ELSE 0 
										END) AS Offene_Anzahlungen, 

							(	CASE	WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
										THEN - 1 
										ELSE 0 
										END) AS Offene_Restzahlungen

				FROM		PersFZ PFZ
					
							INNER JOIN 
							Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

							INNER JOIN
							Personen P ON P.Pers_ID = PFZ.Pers_ID

							LEFT OUTER JOIN
							(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
								FROM		Buchungen
								WHERE		BUA_ID IN (11, 13, 111, 113)
								GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

							LEFT OUTER JOIN
							(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
								FROM		Buchungen
								WHERE		BUA_ID IN (51, 53, 54)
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
								
				WHERE			PersFZ_Absage = 0
							AND PersFZ_Warteliste = 0) TEMP
										
	WHERE 		(PersFZ_ID = @intPersFZ_ID OR @intPersFZ_ID IS NULL)
			AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
			AND	(FZ_Titel LIKE [dbo].[Suchstring](@strFZ_Titel) OR @strFZ_Titel IS NULL)
			AND	(FZ_Ort LIKE [dbo].[Suchstring](@strFZ_Ort) OR @strFZ_Ort IS NULL)
			AND	(FZ_Art = @intFZ_Art OR @intFZ_Art IS NULL)
			AND	(Pers_Vorname LIKE [dbo].[Suchstring](@strPers_Vorname)  OR @strPers_Vorname IS NULL)        
			AND	(Pers_Nachname LIKE [dbo].[Suchstring](@strPers_Nachname)  OR @strPers_Nachname IS NULL)
			AND Offene_Restzahlung <> 0

	GROUP BY	PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, Offene_Anzahlung, Offene_Anzahlungen, 
				Offene_Restzahlung, Offene_Restzahlungen, FZ_Art, Bezahlter_Betrag, PersFZ_Rabattberechtigt

	RETURN
	END



RETURN





GO
