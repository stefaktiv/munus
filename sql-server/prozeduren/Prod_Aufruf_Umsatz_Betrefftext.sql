USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Umsatz_Betrefftext]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Umsatz_Betrefftext] 
           
		@intUms_ID			int = 0,
		@intPersFZ_ID		int	= 0
		

AS

DECLARE @strBetrefftext			nvarchar(255)
DECLARE @strBetrefftext_Zahlen	nvarchar(255)
DECLARE @strBetrefftext_Wörter	nvarchar(255)
DECLARE	@intUms_Betrag			money
DECLARE @intTreffer_PersFZ_ID	int


SET NOCOUNT ON



-- Sonderbehandlung, falls eine eindeutige Anmelde-ID übergeben wurde
IF	@intPersFZ_ID > 0
	BEGIN
	
	-- Zur Sicherheit noch einmal prüfen, ob die Anmelde-ID überhaupt vorhanden ist
	IF	(	SELECT	COUNT(*)
			FROM	PersFZ
			WHERE	PersFZ_ID = @intPersFZ_ID
		)	= 0

		BEGIN
		RETURN
		END

	IF	@intUms_ID > 0
		BEGIN

		IF	(	SELECT	COUNT(*)
				FROM	Umsätze
				WHERE	Ums_ID = @intUms_ID
			)	> 0

			BEGIN
			
			SELECT	@intUms_Betrag	=	Ums_Betrag
			FROM	Umsätze
			WHERE	Ums_ID = @intUms_ID
			
			 
			END
		END



--TODO: hier berücksichtigen, wenn eine UMS-ID übergeben wurde

	SELECT		PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, 
				1 AS Trefferzahl, 1 AS Rückgabeart, (CASE WHEN PersFZ_Stornierung = 0 AND PersFZ_Absage = 0 AND PersFZ_Warteliste = 0 THEN 11 ELSE 13 END ) AS Buchungsart,
				(CASE WHEN PersFZ_Stornierung = 0 AND PersFZ_Absage = 0 AND PersFZ_Warteliste = 0 THEN 'Teilnehmergebühren Geldeingang' ELSE 'Stornogebühren Geldeingang' END ) AS BU_Text
					
	
	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, PersFZ_Stornierung, PersFZ_Absage, PersFZ_Status_Person, PersFZ_Warteliste,
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
						THEN - 1 
						ELSE 0 
						END AS Offene_Anzahlungen, 

						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen

				FROM	PersFZ PFZ

						INNER JOIN 
						Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
							
						INNER JOIN
						Personen P ON P.Pers_ID = PFZ.Pers_ID

						LEFT OUTER JOIN
						(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
							FROM		Buchungen
							WHERE		BUA_ID IN (11, 111)
							GROUP BY	PersFZ_ID
						) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

						LEFT OUTER JOIN
						(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
							FROM		Buchungen
							WHERE		BUA_ID = 51
							GROUP BY	PersFZ_ID
						) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

						LEFT OUTER JOIN
						(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
							FROM		Buchungen
							WHERE		BUA_ID = 52
							GROUP BY	PersFZ_ID
						) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

						LEFT OUTER JOIN
						(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
							FROM		Buchungen
							WHERE		BUA_ID > 150
							GROUP BY	PersFZ_ID
						) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

					WHERE		PFZ.PersFZ_ID = @intPersFZ_ID) TEMP
										
	WHERE		PersFZ_ID = @intPersFZ_ID
		

	END





SET @strBetrefftext = (SELECT Ums_Verwendungszweck FROM Umsätze WHERE Ums_ID = @intUms_ID)
SET @strBetrefftext = dbo.ZeichenEntfernen(@strBetrefftext)



-- Prüfen, ob eine Anmeldung-ID vorhanden ist, für die noch Geldbeträge offen sind // ohne Stornokosten
SET @intTreffer_PersFZ_ID =	(	SELECT	COUNT(*)
								FROM	(	SELECT		PFZ.PersFZ_ID, 
														(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

														CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
																  (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
														THEN - 1 
														ELSE 0 
														END AS Offene_Anzahlungen, 

  														CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
														THEN - 1 ELSE 0 END AS Offene_Restzahlungen

											FROM		PersFZ PFZ

														INNER JOIN 
														Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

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

											WHERE			PersFZ_Absage = 0
														AND PersFZ_Stornierung = 0
														AND PersFZ_Warteliste = 0) TEMP

								WHERE		Offene_Restzahlung <> 0
										AND PersFZ_ID IN (SELECT CAST(Data AS bigint) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8)))



IF	@intTreffer_PersFZ_ID > 0
	BEGIN
	SELECT		PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, 
				@intTreffer_PersFZ_ID AS Trefferzahl, 1 AS Rückgabeart, 11 AS Buchungsart, 'Teilnehmergebühren Geldeingang' AS BU_Text
	
	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art,
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
						THEN - 1 
						ELSE 0 
						END AS Offene_Anzahlungen, 

  						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen

				FROM	PersFZ PFZ

						INNER JOIN 
						Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

						INNER JOIN
						Personen P ON P.Pers_ID = PFZ.Pers_ID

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

				WHERE		PersFZ_Status_Person < 300
						AND PersFZ_Absage = 0
						AND PersFZ_Stornierung = 0
						AND PersFZ_Warteliste = 0) TEMP
										
	WHERE		Offene_Restzahlung <> 0
			AND	PersFZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8))
	
	RETURN
	END




-- Prüfen, ob eine Anmeldung-ID vorhanden ist, für die noch Geldbeträge offen sind // Nur Stornokosten
SET @intTreffer_PersFZ_ID =	(	SELECT	COUNT(*)
								FROM	(	SELECT		PFZ.PersFZ_ID, 
														(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

														CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
																  (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
														THEN - 1 
														ELSE 0 
														END AS Offene_Anzahlungen, 

  														CASE WHEN	(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0
														THEN - 1 ELSE 0 END AS Offene_Restzahlungen

											FROM		PersFZ PFZ

														INNER JOIN 
														Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

														LEFT OUTER JOIN
													(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
														FROM		Buchungen
														WHERE		BUA_ID IN (11, 13, 111, 113)
														GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

														LEFT OUTER JOIN
													(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
														FROM		Buchungen
														WHERE		BUA_ID = 53
														GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

											WHERE			PersFZ_Status_Person < 300
														AND PersFZ_Absage = 0
														AND PersFZ_Stornierung = 1
														AND PersFZ_Warteliste = 0) TEMP

								WHERE		Offene_Restzahlung <> 0
										AND PersFZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8)))



IF	@intTreffer_PersFZ_ID > 0
	BEGIN
	SELECT		PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, 
				@intTreffer_PersFZ_ID AS Trefferzahl, 1 AS Rückgabeart, 13 AS Buchungsart, 'Stornogebühren Geldeingang' AS BU_Text
	
	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art,
						(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
						THEN - 1 
						ELSE 0 
						END AS Offene_Anzahlungen, 

  						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen

						FROM		PersFZ PFZ
						
									INNER JOIN 
									Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

									INNER JOIN
									Personen P ON P.Pers_ID = PFZ.Pers_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
										FROM		Buchungen
										WHERE		BUA_ID IN (11, 13, 113, 111)
										GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
										FROM		Buchungen
										WHERE		BUA_ID = 53
										GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

						WHERE			PersFZ_Status_Person < 300
									AND PersFZ_Absage = 0
									AND PersFZ_Stornierung = 1
									AND PersFZ_Warteliste = 0) TEMP
										
	WHERE		Offene_Restzahlung <> 0
			AND	PersFZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8))
	
	RETURN
	END





-- Prüfen, ob eine Anmeldung-ID vorhanden ist, für die noch Geldbeträge offen sind // Nur abgesagte Anmeldungen
SET @intTreffer_PersFZ_ID =	(	SELECT	COUNT(*)
								FROM	(	SELECT		PFZ.PersFZ_ID, 
														(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

														CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
																  (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
														THEN - 1 
														ELSE 0 
														END AS Offene_Anzahlungen, 

  														CASE WHEN	(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0
														THEN - 1 ELSE 0 END AS Offene_Restzahlungen

											FROM		PersFZ PFZ

														INNER JOIN 
														Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

														LEFT OUTER JOIN
													(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
														FROM		Buchungen
														WHERE		BUA_ID IN (11, 13, 111, 113)
														GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

														LEFT OUTER JOIN
													(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
														FROM		Buchungen
														WHERE		BUA_ID = 53
														GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

											WHERE			PersFZ_Status_Person < 300
														AND PersFZ_Absage = 1
														AND PersFZ_Stornierung = 0
														AND PersFZ_Warteliste = 0) TEMP

								WHERE		Offene_Restzahlung <> 0
										AND PersFZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8)))



IF	@intTreffer_PersFZ_ID > 0
	BEGIN
	SELECT		PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, 
				@intTreffer_PersFZ_ID AS Trefferzahl, 1 AS Rückgabeart, 111 AS Buchungsart, 'Teilnehmergebühren Rückzahlung' AS BU_Text
	
	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art,
						(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
						THEN - 1 
						ELSE 0 
						END AS Offene_Anzahlungen, 

  						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen

						FROM		PersFZ PFZ
						
									INNER JOIN 
									Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

									INNER JOIN
									Personen P ON P.Pers_ID = PFZ.Pers_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
										FROM		Buchungen
										WHERE		BUA_ID IN (11, 13, 113, 111)
										GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
										FROM		Buchungen
										WHERE		BUA_ID = 53
										GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

						WHERE			PersFZ_Status_Person < 300
									AND PersFZ_Absage = 1
									AND PersFZ_Stornierung = 0
									AND PersFZ_Warteliste = 0) TEMP
										
	WHERE		Offene_Restzahlung <> 0
			AND	PersFZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8))
	
	RETURN
	END




-- Prüfen, ob eine Freizeit-ID vorhanden ist, für die noch Geldbeträge offen sind
SET @intTreffer_PersFZ_ID =	(	SELECT	COUNT(*)
								FROM	(	SELECT		PFZ.PersFZ_ID, F.FZ_ID,
														(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

														CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
																  (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
														THEN - 1 
														ELSE 0 
														END AS Offene_Anzahlungen, 

  														CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
														THEN - 1 ELSE 0 END AS Offene_Restzahlungen

											FROM		PersFZ PFZ

														INNER JOIN 
														Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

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

											WHERE			PersFZ_Status_Person < 300
														AND PersFZ_Absage = 0
														AND PersFZ_Stornierung = 0
														AND PersFZ_Warteliste = 0) TEMP

								WHERE		Offene_Restzahlung > 0
										AND	FZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8)))





IF	@intTreffer_PersFZ_ID > 0
	BEGIN
	SELECT	PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, FZ_Art,
			ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag, PersFZ_Rabattberechtigt, Fällige_Gebühren, @intTreffer_PersFZ_ID AS Trefferzahl, 2 AS Rückgabeart,
			11 AS Buchungsart, 'Teilnehmergebühren Geldeingang' AS BU_Text

	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag,
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
						THEN - 1 ELSE 0 END AS Offene_Anzahlungen, 

  						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen,

						(CASE WHEN ISNULL(Rabatt, 0) > 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
						
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0)) AS Fällige_Gebühren

						FROM	PersFZ PFZ

								INNER JOIN 
								Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

								INNER JOIN
								Personen P ON P.Pers_ID = PFZ.Pers_ID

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

						WHERE		PersFZ_Status_Person < 300
								AND PersFZ_Absage = 0
								AND PersFZ_Stornierung = 0
								AND PersFZ_Warteliste = 0) TEMP

	WHERE		Offene_Restzahlung > 0
			AND	FZ_ID IN (SELECT CONVERT(bigint, Data) AS Data FROM dbo.Split(@strBetrefftext, ' ', 8))
	
	RETURN
	END



-- Betreff neu holen und um Ziffern bereinigen
SET @strBetrefftext = (SELECT Ums_Verwendungszweck FROM Umsätze WHERE Ums_ID = @intUms_ID)
SET @strBetrefftext = dbo.ZiffernEntfernen(@strBetrefftext)



-- Prüfen, ob eine Person mit einem enthaltenen Nachnamen vorhanden ist, für die noch Geldbeträge offen sind
SET @intTreffer_PersFZ_ID =	(	SELECT	COUNT(*)
								FROM	(	SELECT		PFZ.PersFZ_ID, F.FZ_ID, Pers_Nachname, 
														(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

														CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND 
																  (ISNULL(Bezahlter_Betrag, 0) < FZ_Anzahlung) 
														THEN - 1 
														ELSE 0 
														END AS Offene_Anzahlungen, 

  														CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
														THEN - 1 ELSE 0 END AS Offene_Restzahlungen

											FROM		PersFZ PFZ

														INNER JOIN 
														Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

														INNER JOIN 
														Personen P ON P.Pers_ID = PFZ.Pers_ID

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

											WHERE			PersFZ_Status_Person < 300
														AND PersFZ_Absage = 0
														AND PersFZ_Stornierung = 0
														AND PersFZ_Warteliste = 0) TEMP

								WHERE		Offene_Restzahlung > 0 
										AND	Pers_Nachname IN (SELECT Data FROM dbo.Split(@strBetrefftext, ' ', 100)))




IF	@intTreffer_PersFZ_ID > 0
	BEGIN
	SELECT	PersFZ_ID, FZ_ID, Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, 
			ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag, PersFZ_Rabattberechtigt, Fällige_Gebühren, @intTreffer_PersFZ_ID AS Trefferzahl, 3 AS Rückgabeart,
			11 AS Buchungsart, 'Teilnehmergebühren Geldeingang' AS BU_Text

	FROM	(	SELECT	PFZ.PersFZ_ID, F.FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, FZ_Art, ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag,
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

						CASE WHEN ((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) OR (DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30)) AND (ISNULL(Bezahlter_Betrag,0) < FZ_Anzahlung) 
						THEN - 1 ELSE 0 END AS Offene_Anzahlungen, 

  						CASE WHEN	(DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
						THEN - 1 ELSE 0 END AS Offene_Restzahlungen,

						(CASE WHEN ISNULL(Rabatt, 0) > 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
						
						(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0)) AS Fällige_Gebühren

						FROM	PersFZ PFZ

								INNER JOIN 
								Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

								INNER JOIN
								Personen P ON P.Pers_ID = PFZ.Pers_ID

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

						WHERE		PersFZ_Status_Person < 300 
								AND PersFZ_Absage = 0
								AND PersFZ_Stornierung = 0
								AND PersFZ_Warteliste = 0) TEMP

	WHERE		Offene_Restzahlung > 0
			AND	Pers_Nachname IN (SELECT Data FROM dbo.Split(@strBetrefftext, ' ', 100))  
	RETURN
	END




SELECT 0 AS Trefferzahl, 4 AS Rückgabeart

		   

RETURN








GO
