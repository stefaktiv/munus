USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Buchhaltung_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Bericht_Buchhaltung_Listen] 
           
@intID					int,
@intBericht				int,
@strBetreff				nvarchar(Max)	= NULL,
@strAusgabetext			nvarchar(Max)	= NULL,
@intBenutzer_ID			int				= 0,
@dBeginn				datetime		= NULL,
@dEnde					datetime		= NULL,
@strUms_Kontonummer		nvarchar(10)	= NULL,
@strEÜR_BUK_Einnahmen	int				= 0
		

AS



DECLARE	@strBenutzer				nvarchar(250)
DECLARE @intVER_ID					int
DECLARE	@strVER_Bezeichnung_mittel	nvarchar(100)


-- Zuerst einmal den Benutzer und seine Funktion bestimmen
SELECT		@strBenutzer =		CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
								(SELECT Benutzer_Vorname + ' ' + Benutzer_Nachname + CHAR(13) + CHAR(10) + Benutzer_Funktion FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann den Verband zum Benutzer bestimmen
SELECT		@intVER_ID =		(SELECT VER_ID FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann die Bezeichnung des Verbands bestimmen
SELECT		@strVER_Bezeichnung_mittel =	(SELECT DE_VER_Bezeichnung_mittel FROM Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)




-- Einahmen-Überschuss-Rechnung EÜR
IF	@intBericht = 400

	BEGIN

	SELECT	Sortierung, BK_ID, BUK_ID, BUK_Nummer, BUK_Titel, BK_Nummer, BK_Titel, BU_Betrag AS Summe
	
	FROM	(		-- *** Hier kommt der Teil mit den Einnahmen
			
					SELECT			1 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen allgemeine Buchungen
							
								SELECT	BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
										SUM(BU_Betrag) AS BU_Betrag
			
								FROM	dbo.Buchungskategorien	BUK

										INNER JOIN
										dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

										INNER JOIN
										dbo.Buchungen BU	ON	BU.BK_ID = BK.BK_ID
															AND	BU_Datum >= @dBeginn
															AND BU_Datum <= @dEnde
															AND FZ_ID IS NULL
															AND BUA_ID < 100
															AND BUA_ID IN (	SELECT		BUA_ID
																			FROM		dbo.Buchungsart
																			WHERE		BUA_EÜR = 1
																					AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					
								
								-- Einnahmen Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Einnahmen

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID < 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							)	AS ZRE
					
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRE.BK_ID, BK_Nummer, BK_Titel



					-- *** Hier kommt der Teil mit den Ausgaben
					UNION


					-- Ausgaben allgemeine Buchungen
					SELECT			2 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen allgemeine Buchungen
					
								SELECT			BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
												SUM(BU_Betrag) AS BU_Betrag
			
								FROM			dbo.Buchungskategorien	BUK
												
												INNER JOIN
												dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

												INNER JOIN
												dbo.Buchungen BU	ON	BU.BK_ID = BK.BK_ID
																	AND	BU_Datum >= @dBeginn
																	AND BU_Datum <= @dEnde
																	AND FZ_ID IS NULL
																	AND BUA_ID > 100
																	AND BUA_ID IN (	SELECT		BUA_ID
																					FROM		dbo.Buchungsart
																					WHERE		BUA_EÜR = 1
																							AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					

								-- Ausgaben Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Ausgaben

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID > 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							) AS ZRA

		
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRA.BK_ID, BK_Nummer, BK_Titel
			
			) AS ZR2

	END



-- Erzeugt die Personenliste der Personen mit Spendenquittung des übergebenen Jahres
IF	@intBericht = 401

	BEGIN

	SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname
	
	FROM		dbo.Personen P
			
				INNER JOIN
				dbo.Buchungen BU ON P.Pers_ID = BU.Pers_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	P.Pers_ID, Pers_Vorname, Pers_Nachname

	RETURN

	END


-- Erzeugt die Spendenquittung der übergebenen Person für das übergebene Jahr
IF	@intBericht = 402

	BEGIN

	SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geschlecht, (Pers_Vorname + ' ' + Pers_Nachname) AS Anrede,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
				SUM(BU_Betrag) AS BU_Betrag, CONVERT(date, @dBeginn, 102) AS Beginn, CONVERT(date, @dEnde, 102) AS Ende
	
	FROM		dbo.Personen P
			
				INNER JOIN
				dbo.Buchungen BU ON P.Pers_ID = BU.Pers_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

	WHERE		P.Pers_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geschlecht, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land

	RETURN

	END



-- Liste der Einzelbuchungen eines Buchungskontos
IF	@intBericht = 404

	BEGIN

	SELECT		BU_ID, BU.BK_ID, Ums_ID, BU.BUS_ID, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUA_Kostenvoranschlag, BUS_Titel
				   
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

				INNER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

	WHERE		BU.BK_ID = @intID
			AND BU.BUA_ID <> 100
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	RETURN

	END


-- Die Buchungen mit Gegenkonto ausgeben 
IF	@intBericht = 405
	
	BEGIN
	
	SELECT		Ums.Ums_ID, Ums.Ums_Betrag, Gesamtsumme
	
	FROM		dbo.Umsätze Ums

				INNER JOIN
			(	SELECT		Ums.Ums_ID, Ums_Betrag, ISNULL(SUM(BU_Betrag), 0) AS Gesamtsumme
	
					FROM		dbo.Umsätze Ums
					
								LEFT OUTER JOIN
								dbo.Buchungen BU ON BU.Ums_ID = Ums.Ums_ID

					WHERE		Ums_Buchungsdatum >= @dBeginn
							AND	Ums_Buchungsdatum <= @dEnde

					GROUP BY	Ums.Ums_ID, Ums_Betrag

				) AS ZR ON Ums.Ums_ID = ZR.Ums_ID

	WHERE		ZR.Ums_Betrag <> Gesamtsumme

	END	




-- Die Umsatzliste für ein bestimmtes Jahr eines bestimmten Finanzkontos ausgeben
IF	@intBericht = 406
	
	BEGIN

	SELECT		Ums.Ums_ID, Ums_BLZ, Ums_Kontonummer, Ums_Buchungsdatum, Ums.Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, 
				Ums_BLZ_Partner, Ums_IBAN_Partner, Ums_Verwendungszweck, Ums_Kontostand_laufend, Ums_Kontostand_Datum, Verbuchte_Summe,
				korrekt_verbucht
	
	FROM		dbo.Umsätze Ums

				INNER JOIN
				dbo.Konten K ON Ums.Kto_ID = K.Kto_ID

				LEFT OUTER JOIN				
				(	SELECT		U.Ums_ID, Gesamtsumme AS Verbuchte_Summe, (CASE WHEN ZR.Ums_Betrag = Gesamtsumme THEN 1 ELSE 0 END) AS korrekt_verbucht
	
					FROM		dbo.Umsätze U

								INNER JOIN
								(	SELECT		Ums.Ums_ID, Ums_Betrag, ISNULL(SUM(BU_Betrag), 0) AS Gesamtsumme
	
									FROM		dbo.Umsätze Ums
					
												LEFT OUTER JOIN
												dbo.Buchungen BU ON BU.Ums_ID = Ums.Ums_ID

									WHERE		Ums_Buchungsdatum >= @dBeginn
											AND	Ums_Buchungsdatum <= @dEnde

									GROUP BY	Ums.Ums_ID, Ums_Betrag

								) AS ZR ON U.Ums_ID = ZR.Ums_ID

				) AS ZR1 ON ZR1.Ums_ID = Ums.Ums_ID

	WHERE		Ums_Buchungsdatum >= @dBeginn
			AND	Ums_Buchungsdatum <= @dEnde
			AND	Ums.Kto_ID = @intID


	END



-- Einahmen-Überschuss-Rechnung EÜR Spezial nach Buchungskategorie
IF	@intBericht = 407

	BEGIN

	SELECT	Sortierung, BK_ID, BUK_ID, BUK_Nummer, BUK_Titel, BK_Nummer, BK_Titel, BU_Betrag AS Summe
	
	FROM	(		-- *** Hier kommt der Teil mit den Einnahmen
			
					SELECT			1 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen allgemeine Buchungen
							
								SELECT	BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
										SUM(BU_Betrag) AS BU_Betrag
			
								FROM	dbo.Buchungskategorien	BUK

										INNER JOIN
										dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

										INNER JOIN
										dbo.Buchungen BU	ON	BU.BK_ID = BK.BK_ID
															AND	BU_Datum >= @dBeginn
															AND BU_Datum <= @dEnde
															AND FZ_ID IS NULL
															AND BUA_ID IN (	SELECT		BUA_ID
																			FROM		dbo.Buchungsart
																			WHERE		BUA_EÜR = 1
																					AND BUA_Kostenvoranschlag = 0)


								WHERE			BK.BK_ID > 0
											AND	BUK_Nummer >= 80
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					
								
								-- Einnahmen Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Einnahmen

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID < 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							)	AS ZRE
					
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRE.BK_ID, BK_Nummer, BK_Titel



					-- *** Hier kommt der Teil mit den Ausgaben
					UNION


					-- Ausgaben allgemeine Buchungen
					SELECT			2 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Ausgabe allgemeine Buchungen
					
								SELECT			BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
												SUM(BU_Betrag) AS BU_Betrag
			
								FROM			dbo.Buchungskategorien	BUK
												
												INNER JOIN
												dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

												INNER JOIN
												dbo.Buchungen BU	ON	BU.BK_ID = BK.BK_ID
																	AND	BU_Datum >= @dBeginn
																	AND BU_Datum <= @dEnde
																	AND FZ_ID IS NULL
																	AND BUA_ID IN (	SELECT		BUA_ID
																					FROM		dbo.Buchungsart
																					WHERE		BUA_EÜR = 1
																							AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BUK_Nummer < 80
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					

								-- Ausgaben Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Ausgaben

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID > 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							) AS ZRA

		
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRA.BK_ID, BK_Nummer, BK_Titel
			
			) AS ZR2

	END



-- EÜR ausgebuchter Beträge
IF	@intBericht = 408

	BEGIN

	SELECT	Sortierung, BK_ID, BUK_ID, BUK_Nummer, BUK_Titel, BK_Nummer, BK_Titel, BU_Betrag AS Summe
	
	FROM	(		-- *** Hier kommt der Teil mit den Einnahmen
			
					SELECT			1 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen allgemeine Buchungen
							
								SELECT	BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
										SUM(BU_Betrag) AS BU_Betrag
			
								FROM	dbo.Buchungskategorien	BUK

										INNER JOIN
										dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

										INNER JOIN
										dbo.Buchungen BU		ON	BU.BK_ID = BK.BK_ID
															AND	BU_Datum >= @dBeginn
															AND BU_Datum <= @dEnde
															AND FZ_ID IS NULL
															AND BUA_ID < 100
															AND BUA_ID IN (	SELECT		BUA_ID
																			FROM		dbo.Buchungsart
																			WHERE		BUA_EÜR = 1
																					AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer = 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					


								
								-- Einnahmen Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Einnahmen

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID < 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer = 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							)	AS ZRE
					
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRE.BK_ID, BK_Nummer, BK_Titel



					-- *** Hier kommt der Teil mit den Ausgaben
					UNION


					-- Ausgaben allgemeine Buchungen
					SELECT			2 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen allgemeine Buchungen
					
								SELECT			BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
												SUM(BU_Betrag) AS BU_Betrag
			
								FROM			dbo.Buchungskategorien	BUK
												
												INNER JOIN
												dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

												INNER JOIN
												dbo.Buchungen BU	ON	BU.BK_ID = BK.BK_ID
																	AND	BU_Datum >= @dBeginn
																	AND BU_Datum <= @dEnde
																	AND FZ_ID IS NULL
																	AND BUA_ID > 100
																	AND BUA_ID IN (	SELECT		BUA_ID
																					FROM		dbo.Buchungsart
																					WHERE		BUA_EÜR = 1
																							AND BUA_Kostenvoranschlag = 0)


								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer = 99
						
								GROUP BY		BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel
					

								-- Ausgaben Freizeiten
								UNION
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Ausgaben

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID > 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer = 99

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							) AS ZRA

		
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRA.BK_ID, BK_Nummer, BK_Titel
			
			) AS ZR2

	END


-- Übersicht des Kontostandes der Finanzkonten und Barkassen zum jeweils 01.01. und 31.12.
IF	@intBericht = 409
	
	BEGIN

	SELECT		Ums.Kto_ID, Kto_Nr, Kontostand_Beginn, Kontostand_Ende, (Kontostand_Ende - Kontostand_Beginn) AS Differenz, 
				@dBeginn AS Zeitraum_ab, @dEnde AS Zeitraum_bis, ISNULL(SUM(Ums.Ums_Betrag), 0) AS Gesamtsumme_Umsätze, 
				ISNULL(SUM(Verbuchte_Summe), 0) AS Verbuchte_Summe

	FROM		dbo.Umsätze Ums

				INNER JOIN
				dbo.Konten K ON Ums.Kto_ID = K.Kto_ID
	
				LEFT OUTER JOIN
	
				(	SELECT		Kto_ID, (isnull(Ums_Kontostand_laufend, 0) - ISNULL(Ums_Betrag, 0)) AS Kontostand_Beginn
	
					FROM		dbo.Umsätze Ums

					WHERE		Ums_Buchungsdatum >= @dBeginn
							AND	Ums_Buchungsdatum <= @dEnde
			
							AND	UMS_ID IN			( 	SELECT		Min(Ums_ID) AS Ums_ID
	
														FROM		dbo.Umsätze Ums

														WHERE		Ums_Buchungsdatum >= @dBeginn
																AND	Ums_Buchungsdatum <= @dEnde

														GROUP BY	Kto_ID)

					GROUP BY	Kto_ID, Ums_Kontostand_laufend, Ums_Betrag
				
				)	AS Mini ON Ums.Kto_ID = Mini.Kto_ID
				


				LEFT OUTER JOIN

				(	SELECT		Kto_ID, (isnull(Ums_Kontostand_laufend, 0)) AS Kontostand_Ende
	
					FROM		dbo.Umsätze Ums

					WHERE		Ums_Buchungsdatum >= @dBeginn
							AND	Ums_Buchungsdatum <= @dEnde
			
							AND	UMS_ID IN			( 	SELECT		Max(Ums_ID) AS Ums_ID
	
														FROM		dbo.Umsätze Ums

														WHERE		Ums_Buchungsdatum >= @dBeginn
																AND	Ums_Buchungsdatum <= @dEnde

														GROUP BY	Kto_ID)

					GROUP BY	Kto_ID, Ums_Kontostand_laufend, Ums_Betrag
				
				)	AS Maxi	ON Ums.Kto_ID = Maxi.Kto_ID


				LEFT OUTER JOIN

				(	SELECT		U.Ums_ID, Gesamtsumme AS Verbuchte_Summe, (CASE WHEN ZR.Ums_Betrag = Gesamtsumme THEN 1 ELSE 0 END) AS korrekt_verbucht
	
					FROM		dbo.Umsätze U

								INNER JOIN
								(	SELECT		Ums.Ums_ID, Ums_Betrag, ISNULL(SUM(BU_Betrag), 0) AS Gesamtsumme
	
									FROM		dbo.Umsätze Ums
					
												LEFT OUTER JOIN
												dbo.Buchungen BU ON BU.Ums_ID = Ums.Ums_ID

									WHERE		Ums_Buchungsdatum >= @dBeginn
											AND	Ums_Buchungsdatum <= @dEnde

									GROUP BY	Ums.Ums_ID, Ums_Betrag

								) AS ZR ON U.Ums_ID = ZR.Ums_ID

				) AS ZR1 ON ZR1.Ums_ID = Ums.Ums_ID


	WHERE		Ums_Buchungsdatum >= @dBeginn
			AND	Ums_Buchungsdatum <= @dEnde

	GROUP BY	Ums.Kto_ID, Kto_Nr, Kontostand_Beginn, Kontostand_Ende

	END



-- Einahmen-Überschuss-Rechnung EÜR - Ausgabe der Einzelposten
IF	@intBericht = 410

	BEGIN

	SELECT	Sortierung, ZR2.BU_ID, BK_ID, BUK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, BU_Betrag, BU_Datum, BU_Text, ZR2.Ums_ID, Ums_Verwendungszweck, Ums_Betrag, Ums_Auftraggeber
	
	FROM	(		-- *** Hier kommt der Teil mit den Einnahmen
			
					SELECT		1 AS Sortierung, BU_ID, Ums_ID, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, isnull(BU_Betrag, 0) AS BU_Betrag, BU_Datum, BU_Text

					FROM	(	-- Einnahmen allgemeine Buchungen
							
								SELECT	BU.BU_ID, BU.Ums_ID, BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
										BU_Betrag, BU_Datum, BU_Text
			
								FROM	dbo.Buchungskategorien	BUK

										INNER JOIN
										dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

										INNER JOIN
										dbo.Buchungen BU		ON	BU.BK_ID = BK.BK_ID
															AND	BU_Datum >= @dBeginn
															AND BU_Datum <= @dEnde
															AND FZ_ID IS NULL
															AND BUA_ID < 100
															AND BUA_ID IN (	SELECT		BUA_ID
																			FROM		dbo.Buchungsart
																			WHERE		BUA_EÜR = 1
																					AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BU.BU_ID, Ums_ID, BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel, BU_Betrag, BU_Datum, BU_Text
					
								
								-- Einnahmen Freizeiten
								UNION
	
								SELECT			BU.BU_ID, BU.Ums_ID, BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, BU_Betrag, BU_Datum, BU_Text
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Einnahmen

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID < 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BU.BU_ID, Ums_ID, BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn, BU_Betrag, BU_Datum, BU_Text
			
							)	AS ZRE
					
					GROUP BY	BU_ID, Ums_ID, BUK_ID, BUK_Nummer, BUK_Titel, ZRE.BK_ID, BK_Nummer, BK_Titel, BU_Betrag, BU_Datum, BU_Text



					-- *** Hier kommt der Teil mit den Ausgaben
					UNION


					-- Ausgaben allgemeine Buchungen
					SELECT		2 AS Sortierung, BU_ID, Ums_ID, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, BU_Betrag, BU_Datum, BU_Text

					FROM	(	-- Einnahmen allgemeine Buchungen
					
								SELECT			BU.BU_ID, BU.Ums_ID, BUK.BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
												BU_Betrag, BU_Datum, BU_Text
			
								FROM			dbo.Buchungskategorien	BUK
												
												INNER JOIN
												dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

												INNER JOIN
												dbo.Buchungen BU		ON	BU.BK_ID = BK.BK_ID
																	AND	BU_Datum >= @dBeginn
																	AND BU_Datum <= @dEnde
																	AND FZ_ID IS NULL
																	AND BUA_ID > 100
																	AND BUA_ID IN (	SELECT		BUA_ID
																					FROM		dbo.Buchungsart
																					WHERE		BUA_EÜR = 1
																							AND BUA_Kostenvoranschlag = 0)

								WHERE			BK.BK_ID > 0
											AND	BK.BK_Nummer <> 99
						
								GROUP BY		BU.BU_ID, BU.Ums_ID, BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel, BU_Betrag, BU_Datum, BU_Text
					

								-- Ausgaben Freizeiten
								UNION
	
								SELECT			BU.BU_ID, BU.Ums_ID, BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CASE WHEN YEAR(FZ_Beginn) <> YEAR(@dBeginn)	THEN FZ_Titel + ' in ' + FZ_Ort + ' (Jahr ' + CONVERT(nvarchar, YEAR(FZ_Beginn)) + ')'
																								ELSE FZ_Titel + ' in ' + FZ_Ort END) AS BK_Titel, BU_Betrag, BU_Datum, BU_Text
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Ausgaben

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID > 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99

								GROUP BY		BU.BU_ID, BU.Ums_ID, BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn, BU_Betrag, BU_Datum, BU_Text
			
							) AS ZRA

		
					GROUP BY	BU_ID, Ums_ID, BUK_ID, BUK_Nummer, BUK_Titel, ZRA.BK_ID, BK_Nummer, BK_Titel, BU_Betrag, BU_Datum, BU_Text
			
			) AS ZR2

			LEFT OUTER JOIN
			dbo.Umsätze U ON U.Ums_ID = ZR2.Ums_ID

	END




-- Auflistung aller aktiven Buchungskonten in der Datenbank
IF	@intBericht = 411

	BEGIN

	SELECT		BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel

	FROM		dbo.Buchungskonten BK

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

	WHERE		BK_inaktuell = 0
			AND BUK_inaktuell = 0


	END



-- Die Buchungsliste für ein bestimmtes Jahr eines bestimmten Schlagwortes
IF	@intBericht = 412
	
	BEGIN

	SELECT		BU_ID, BU.BK_ID, Ums_ID, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUA_Kostenvoranschlag
				   
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungsschlagworte BUS	ON BUS.BUS_ID = BU.BUS_ID

				LEFT OUTER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				LEFT OUTER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

				LEFT OUTER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

	WHERE		BUS.BUS_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	END


-- Übersicht über alle Buchungsschlagworte für einen bestimmten Zeitraum
IF	@intBericht = 413
	
	BEGIN

	SELECT		B.BUS_ID, B.BUS_Titel, ISNULL(Gesamtsumme, 0) AS Gesamtsumme, 
				ISNULL(Einnahme, 0) AS Einnahme, ISNULL(Ausgabe, 0) AS Ausgabe, ISNULL(KV, 0) AS KV

	FROM		dbo.Buchungsschlagworte B

				LEFT OUTER JOIN
			(	SELECT		GS.BUS_ID, GS.BUS_Titel, ISNULL(SUM(GS.BU_Betrag), 0) AS Gesamtsumme, 
							ISNULL(Einnahme, 0) AS Einnahme, ISNULL(Ausgabe, 0) AS Ausgabe, ISNULL(KV, 0) AS KV

				FROM	(	SELECT		BUS.BUS_ID, BUS_Titel, BU_Betrag, BU.BUA_ID
				   
							FROM		dbo.Buchungsschlagworte BUS

										INNER JOIN
										dbo.Buchungen BU			ON	BUS.BUS_ID = BU.BUS_ID

										INNER JOIN
										dbo.Buchungsart BUA			ON	BU.BUA_ID = BUA.BUA_ID
													

							WHERE		BUS.BUS_ID IN	(	SELECT	BUS_ID	
															FROM	dbo.Buchungsschlagworte
															WHERE	BUS_inaktuell = 0)

									AND BU.BU_Datum >= @dBeginn
									AND BU.BU_Datum <= @dEnde
									AND	BUA_Kostenvoranschlag = 0

						) AS GS

						LEFT OUTER JOIN

						(	SELECT		BUS.BUS_ID, SUM(BU_Betrag) AS Einnahme
				   
							FROM		dbo.Buchungsschlagworte BUS

										INNER JOIN
										dbo.Buchungen BU			ON	BUS.BUS_ID = BU.BUS_ID

										INNER JOIN
										dbo.Buchungsart BUA			ON	BU.BUA_ID = BUA.BUA_ID

							WHERE		BUS.BUS_ID IN	(	SELECT	BUS_ID	
															FROM	dbo.Buchungsschlagworte
															WHERE	BUS_inaktuell = 0)

									AND BU.BU_Datum >= @dBeginn
									AND BU.BU_Datum <= @dEnde
									AND	BUA_Kostenvoranschlag = 0
									AND BUA.BUA_ID < 100
				
							GROUP BY	BUS.BUS_ID

						) AS E	ON GS.BUS_ID = E.BUS_ID


						LEFT OUTER JOIN

						(	SELECT		BUS.BUS_ID, SUM(BU_Betrag) AS Ausgabe
				   
							FROM		dbo.Buchungsschlagworte BUS

										INNER JOIN
										dbo.Buchungen BU			ON	BUS.BUS_ID = BU.BUS_ID

										INNER JOIN
										dbo.Buchungsart BUA			ON	BU.BUA_ID = BUA.BUA_ID

							WHERE		BUS.BUS_ID IN	(	SELECT	BUS_ID	
															FROM	dbo.Buchungsschlagworte
															WHERE	BUS_inaktuell = 0)

									AND BU.BU_Datum >= @dBeginn
									AND BU.BU_Datum <= @dEnde
									AND	BUA_Kostenvoranschlag = 0
									AND BUA.BUA_ID > 100
				
							GROUP BY	BUS.BUS_ID

						) AS A	ON GS.BUS_ID = A.BUS_ID


						LEFT OUTER JOIN

						(	SELECT		BUS.BUS_ID, SUM(BU_Betrag) AS KV
				   
							FROM		dbo.Buchungsschlagworte BUS

										INNER JOIN
										dbo.Buchungen BU			ON	BUS.BUS_ID = BU.BUS_ID

										INNER JOIN
										dbo.Buchungsart BUA			ON	BU.BUA_ID = BUA.BUA_ID

							WHERE		BUS.BUS_ID IN	(	SELECT	BUS_ID	
															FROM	dbo.Buchungsschlagworte
															WHERE	BUS_inaktuell = 0)

									AND BU.BU_Datum >= @dBeginn
									AND BU.BU_Datum <= @dEnde
				
							GROUP BY	BUS.BUS_ID

						) AS KV	ON GS.BUS_ID = KV.BUS_ID


				GROUP BY GS.BUS_ID, GS.BUS_Titel, Einnahme, Ausgabe, KV

			) AS GR	ON B.BUS_ID = GR.BUS_ID

	WHERE BUS_inaktuell = 0

	END



-- Ruft die Umsatzinformationen eines Kontos mit Buchungen auf 
IF	@intBericht = 414
	BEGIN

	SELECT		Ums.Ums_ID, Ums.Kto_ID, Ums_BLZ, Ums_Kontonummer, Ums_Buchungsdatum, Ums.Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, 
				Ums_BLZ_Partner, Ums_IBAN_Partner, Ums_Verwendungszweck, Ums_Kontostand_laufend, Ums_Kontostand_Datum,
				BU.BU_ID, BU_Datum, BU_Betrag, BU_Belegnummer, BU_Text, BUA_Titel, 
			(	CASE WHEN BU.FZ_ID > 0 
				THEN	CASE WHEN	BU.BUA_ID < 100
						THEN		CONVERT(nvarchar, BUKE.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID) + ' ' + BUKE.BUK_Titel + ' // ' + FZ_Titel
						ELSE		CONVERT(nvarchar, BUKA.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID) + ' ' + BUKA.BUK_Titel + ' // ' + FZ_Titel
						END
				ELSE	CONVERT(nvarchar, BUK.BUK_Nummer) + ' ' + (RIGHT('00' + CONVERT(nvarchar, BK_Nummer), 2)) + ' ' + BUK.BUK_Titel + ' // ' + BK_Titel
				END	) AS Buchungskonto

	FROM		dbo.Umsätze Ums
				
				LEFT OUTER JOIN				
				dbo.Buchungen BU			ON	Ums.Ums_ID = BU.Ums_ID
										AND	BU.BUA_ID NOT IN	(	SELECT	BUA_ID
																	FROM	dbo.Buchungsart
																	WHERE	BUA_Kostenvoranschlag <> 0)

				LEFT OUTER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID
				
				LEFT OUTER JOIN
				dbo.Buchungskonten BK		ON BK.BK_ID = BU.BK_ID

				LEFT OUTER JOIN
				dbo.Buchungskategorien BUK	ON BUK.BUK_ID = BK.BUK_ID

				LEFT OUTER JOIN
				dbo.Freizeiten F			ON BU.FZ_ID = F.FZ_ID

				LEFT OUTER JOIN
				dbo.Buchungskategorien BUKA	ON BUKA.BUK_ID = F.BUK_ID_Ausgaben
										AND BU.BUA_ID > 100

				LEFT OUTER JOIN
				dbo.Buchungskategorien BUKE	ON	BUKE.BUK_ID = F.BUK_ID_Einnahmen
										AND	BU.BUA_ID < 100

	WHERE		Ums_Buchungsdatum >= @dBeginn
			AND	Ums_Buchungsdatum <= @dEnde
			AND	Kto_ID = @intID

	END



-- Einahmen-Überschuss-Rechnung EÜR mit Gegenüberstellung des Kostenrahmens
IF	@intBericht = 415

	BEGIN

	SELECT			BUK_ID, ZR.BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(ZR.BU_Betrag), 0) AS BU_Betrag, ISNULL(SUM(BU1.BU_Betrag), 0) AS Kostenrahmen

	FROM		(	-- Allgemeine Buchungen
							
					SELECT		BUK.BUK_ID, RIGHT('00' + BUK_Nummer, 2) AS BUK_Nummer, BUK_Titel, ISNULL(BK.BK_ID, 0) AS BK_ID, 
					RIGHT('00' + CONVERT(nvarchar, ISNULL(BK_Nummer, 0)), 2) AS BK_Nummer, BK_Titel,
					SUM(BU_Betrag) AS BU_Betrag
			
					FROM		dbo.Buchungskategorien	BUK

								INNER JOIN
								dbo.Buchungskonten BK	ON BUK.BUK_ID = BK.BUK_ID

								INNER JOIN
								dbo.Buchungen BU		ON	BU.BK_ID = BK.BK_ID
													AND	BU_Datum >= @dBeginn
													AND BU_Datum <= @dEnde
													AND FZ_ID IS NULL
													AND BUA_ID IN (	SELECT		BUA_ID
																	FROM		dbo.Buchungsart
																	WHERE		BUA_EÜR = 1
																			AND BUA_Kostenvoranschlag = 0)

					WHERE		BK.BK_ID > 0
							AND	BK.BK_Nummer <> 99
						
					GROUP BY	BUK.BUK_ID, BUK_Nummer, BUK_Titel, BK.BK_ID, BK_Nummer, BK_Titel

				) AS ZR


				LEFT OUTER JOIN
				dbo.Buchungen BU1	ON ZR.BK_ID = BU1.BK_ID
													AND	BU_Datum >= @dBeginn
													AND BU_Datum <= @dEnde
													AND FZ_ID IS NULL
													AND BUA_ID = 100

	GROUP BY BUK_ID, ZR.BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel
	
	RETURN
	END



-- EÜR - Vorjahres- und Nachjahreswerte von Freizeiten
IF	@intBericht = 416

	BEGIN

	SELECT	Sortierung, BK_ID, BUK_ID, BUK_Nummer, BUK_Titel, BK_Nummer, BK_Titel, BU_Betrag AS Summe
	
	FROM	(		-- *** Hier kommt der Teil mit den Einnahmen
			
					SELECT			1 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Einnahmen Freizeiten
	
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CONVERT(nvarchar, YEAR(FZ_Beginn)) + ': ' + FZ_Titel + ' in ' + FZ_Ort) AS BK_Titel, 
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Einnahmen

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID < 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99
											AND	YEAR(FZ_Beginn) <> YEAR(@dBeginn)

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							)	AS ZRE
					
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRE.BK_ID, BK_Nummer, BK_Titel



					-- *** Hier kommt der Teil mit den Ausgaben
					UNION


					-- Ausgaben allgemeine Buchungen
					SELECT			2 AS Sortierung, BUK_ID, BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag

					FROM	(	-- Ausgaben Freizeiten
					
								SELECT			BUK_ID, BUK_Nummer, BUK_Titel, ISNULL(BK_ID, 0) AS BK_ID, ('00-' + CONVERT(nvarchar, F.FZ_ID)) AS BK_Nummer, 
												(CONVERT(nvarchar, YEAR(FZ_Beginn)) + ': ' + FZ_Titel + ' in ' + FZ_Ort) AS BK_Titel,  
												SUM(BU_Betrag) AS BU_Betrag
				   
								FROM			dbo.Buchungen BU
						
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
				
												INNER JOIN
												dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

												LEFT OUTER JOIN
												dbo.Buchungskategorien BUK ON BUK.BUK_ID = F.BUK_ID_Ausgaben

								WHERE			F.FZ_ID > 0
											AND	BUA_Kostenvoranschlag = 0
											AND BUA.BUA_ID > 100
											AND	BU_Datum >= @dBeginn
											AND BU_Datum <= @dEnde
											AND BUK_Nummer > 0
											AND BUK_Nummer <> 99
											AND	YEAR(FZ_Beginn) <> YEAR(@dBeginn)

								GROUP BY		BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BK_ID, F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn
			
							) AS ZRA

		
					GROUP BY	BUK_ID, BUK_Nummer, BUK_Titel, ZRA.BK_ID, BK_Nummer, BK_Titel
			
			) AS ZR2

	END



-- Kostenrahmen eines bestimmten Zeitraums
IF	@intBericht = 417

	BEGIN

	SELECT		BUK.BUK_ID, BU.BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel, ISNULL(SUM(BU_Betrag), 0) AS BU_Betrag, ISNULL(SUM(BU_Betrag), 0) AS Kostenrahmen

	FROM		dbo.Buchungen BU
			
				INNER JOIN
				dbo.Buchungskonten	BK	ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien	BUK	ON BUK.BUK_ID = BK.BUK_ID

	WHERE		BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND FZ_ID IS NULL
			AND BUA_ID = 100

	GROUP BY	BUK.BUK_ID, BU.BK_ID, BUK_Nummer, BK_Nummer, BUK_Titel, BK_Titel
	
	RETURN
	END
	


-- Logeinträge der gelöschten Buchungen eines Jahres / Zeitraums
IF	@intBericht = 418

	BEGIN

	SELECT		LogBU_ID, BU_ID, LogBU_Hinweis, LogBU_Auswirkung_EÜR, LogBU_Datum, LogBU_Zeit, LogBU_Benutzer_ID, dbo.Benutzer_Name(LogBU_Benutzer) AS LogBU_Benutzer, LogBU_VER_ID

	FROM		dbo.LogBu LB
			
	WHERE		LogBU_Art = 11	
			AND LogBU_Datum >= @dBeginn
			AND LogBU_Datum <= @dEnde
	
	RETURN
	END



-- Liste der Einzelbuchungen eines Buchungskontos EÜR mit zugehörigen Umsatzdaten
IF	@intBericht = 419

	BEGIN

	SELECT		BU.BU_ID, BU.BK_ID, BU.Ums_ID, BU.BUS_ID, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUS_Titel,
				Ums_Auftraggeber, Ums_Betrag, Ums_Buchungsdatum
				   
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungskonten BK		ON BU.BK_ID = BK.BK_ID

				INNER JOIN
				dbo.Buchungskategorien BUK	ON BK.BUK_ID = BUK.BUK_ID

				INNER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				dbo.Umsätze Ums				ON Ums.Ums_ID = BU.Ums_ID
		   
	WHERE		BU.BK_ID = @intID
			AND BU.BUA_ID <> 100
			AND	BUA_EÜR = 1
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	RETURN

	END


-- Erzeugt die Liste der Organisationen mit Spendenquittung des übergebenen Jahres
IF	@intBericht = 420

	BEGIN

	SELECT		O.Org_ID, O.Org_Name
	
	FROM		dbo.Organisationen O
			
				INNER JOIN
				dbo.Buchungen BU ON O.Org_ID = BU.Org_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	O.Org_ID, Org_Name

	RETURN

	END


-- Erzeugt die Spendenquittung der übergebenen Organisation für das übergebene Jahr
IF	@intBericht = 421

	BEGIN

	SELECT		O.Org_ID, O.Org_Name, O.Org_Art, O.Org_Name AS Anrede, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
				SUM(BU_Betrag) AS BU_Betrag, CONVERT(date, @dBeginn, 102) AS Beginn, CONVERT(date, @dEnde, 102) AS Ende
	
	FROM		dbo.Organisationen O
			
				INNER JOIN
				dbo.Buchungen BU ON O.Org_ID = BU.Org_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Akt_Adresse_Org(0, NULL) AS OA ON OA.Org_ID = O.Org_ID  

	WHERE		O.Org_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	O.Org_ID, Org_Name, Org_Art, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land

	RETURN

	END


-- Erzeugt die Liste der Gemeinden mit Spendenquittung des übergebenen Jahres
IF	@intBericht = 422

	BEGIN

	SELECT		G.Gmd_ID, Gmd_Name, Gmd_Ort
	
	FROM		dbo.Gemeinden G
			
				INNER JOIN
				dbo.Buchungen BU ON G.Gmd_ID = BU.Gmd_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	G.Gmd_ID, Gmd_Name, Gmd_Ort

	RETURN

	END



-- Erzeugt die Spendenquittung der übergebenen Gemeinde für das übergebene Jahr
IF	@intBericht = 423

	BEGIN

	SELECT		G.Gmd_ID, G.Gmd_Name, G.Gmd_Ort, G.Gmd_Name AS Anrede,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
				SUM(BU_Betrag) AS BU_Betrag, CONVERT(date, @dBeginn, 102) AS Beginn, CONVERT(date, @dEnde, 102) AS Ende
	
	FROM		dbo.Gemeinden G
			
				INNER JOIN
				dbo.Buchungen BU ON G.Gmd_ID = BU.Gmd_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

				LEFT OUTER JOIN
				dbo.Akt_Adresse_Gmd(0, NULL) AS GA ON GA.Gmd_ID = G.Gmd_ID  

	WHERE		G.Gmd_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	GROUP BY	G.Gmd_ID, Gmd_Name, Gmd_Ort, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land

	RETURN

	END



-- Erzeugt die Einzelübersicht der Spenden der übergebenen Person für das übergebene Jahr
IF	@intBericht = 424

	BEGIN

	SELECT		P.Pers_ID, BU_ID, BU_Datum, BU_Betrag, (CASE WHEN BUA.BUA_ID = 22 THEN 'Ja' ELSE 'Nein' END) AS Verzicht_Aufwandsersatz
	
	FROM		dbo.Personen P
			
				INNER JOIN
				dbo.Buchungen BU ON P.Pers_ID = BU.Pers_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		P.Pers_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	RETURN

	END


-- Erzeugt die Einzelübersicht der Spenden der übergebenen Organisation für das übergebene Jahr
IF	@intBericht = 425

	BEGIN

	SELECT		O.Org_ID, BU_ID, BU_Datum, BU_Betrag, (CASE WHEN BUA.BUA_ID = 22 THEN 'Ja' ELSE 'Nein' END) AS Verzicht_Aufwandsersatz
	
	FROM		dbo.Organisationen O
			
				INNER JOIN
				dbo.Buchungen BU ON O.Org_ID = BU.Org_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		O.Org_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	RETURN

	END


-- Erzeugt die Einzelübersicht der Spenden der übergebenen Gemeinde für das übergebene Jahr
IF	@intBericht = 426

	BEGIN

	SELECT		G.Gmd_ID, BU_ID, BU_Datum, BU_Betrag, (CASE WHEN BUA.BUA_ID = 22 THEN 'Ja' ELSE 'Nein' END) AS Verzicht_Aufwandsersatz
	
	FROM		dbo.Gemeinden G
			
				INNER JOIN
				dbo.Buchungen BU ON G.Gmd_ID = BU.Gmd_ID

				INNER JOIN
				dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

	WHERE		G.Gmd_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
			AND	BUA_Spendenquittung = 1

	RETURN

	END



-- Liste der Einzelbuchungen einer Buchungskategorie EÜR mit zugehörigen Umsatzdaten
IF	@intBericht = 427

	BEGIN

	SELECT		BU.BU_ID, BU.BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, 
				BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUS_Titel,
				(CONVERT(nvarchar, BUK.BUK_Nummer) + ' ' + CONVERT(nvarchar, BK.BK_Nummer)  + ' ' + BK.BK_Titel) AS Buchungskonto, 
				Ums_Auftraggeber, Ums_Betrag, Ums_Buchungsdatum
				   
	FROM		dbo.Buchungskategorien BUK
	
				INNER JOIN
				dbo.Buchungskonten BK		ON BK.BUK_ID = BUK.BUK_ID

				INNER JOIN
				dbo.Buchungen_EÜR(NULL, NULL) BU	ON BK.BK_ID = BU.BK_ID

				LEFT OUTER JOIN
				dbo.Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				dbo.Umsätze Ums				ON Ums.Ums_ID = BU.Ums_ID
		   
	WHERE		BUK.BUK_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	UNION	

	SELECT		BU.BU_ID, BU.BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, 
				FZ_Titel AS BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUS_Titel,
				(CONVERT(nvarchar, BUK.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID)  + ' ' + FZ_Titel) AS Buchungskonto, 
				Ums_Auftraggeber, Ums_Betrag, Ums_Buchungsdatum
				   
	FROM		dbo.Buchungskategorien BUK
	
				INNER JOIN
				dbo.Freizeiten F			ON		BUK.BUK_ID = F.BUK_ID_Einnahmen

				INNER JOIN
				dbo.Buchungen_EÜR(NULL, 100) BU	ON BU.FZ_ID = F.FZ_ID

				LEFT OUTER JOIN
				dbo.Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				dbo.Umsätze Ums				ON Ums.Ums_ID = BU.Ums_ID
		   
	WHERE		BUK.BUK_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde
		

	UNION	

	SELECT		BU.BU_ID, BU.BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, 
				FZ_Titel AS BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, BUS_Titel,
				(CONVERT(nvarchar, BUK.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID)  + ' ' + FZ_Titel) AS Buchungskonto, 
				Ums_Auftraggeber, Ums_Betrag, Ums_Buchungsdatum
				   
	FROM		dbo.Buchungskategorien BUK
	
				INNER JOIN
				dbo.Freizeiten F			ON		BUK.BUK_ID = F.BUK_ID_Ausgaben

				INNER JOIN
				dbo.Buchungen_EÜR(100, NULL) BU	ON BU.FZ_ID = F.FZ_ID

				LEFT OUTER JOIN
				dbo.Buchungsschlagworte BUS	ON BU.BUS_ID = BUS.BUS_ID

				LEFT OUTER JOIN
				dbo.Umsätze Ums				ON Ums.Ums_ID = BU.Ums_ID
		   
	WHERE		BUK.BUK_ID = @intID
			AND BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	RETURN

	END



-- Auflistung aller Logeinträge der Buchungen der letzten Woche
IF	@intBericht = 498

	BEGIN
	SELECT	LogBU_ID, BU_ID, LogBU_Art, LogBU_Aktion, LogBU_Hinweis, LogBU_Auswirkung_EÜR, LogBU_Datum, LogBU_Zeit, dbo.Benutzer_Name(LogBU_Benutzer) AS LogBU_Benutzer
	FROM	dbo.LogBU
	WHERE	LogBU_Datum > GETDATE() - 15
	END


-- Auflistung der Logeinträge für eine Buchung
IF	@intBericht = 499

	BEGIN
	SELECT	LogBU_ID, BU_ID, LogBU_Art, LogBU_Aktion, LogBU_Hinweis, LogBU_Auswirkung_EÜR, LogBU_Datum, LogBU_Zeit, dbo.Benutzer_Name(LogBU_Benutzer) AS LogBU_Benutzer
	FROM	dbo.LogBU
	WHERE	BU_ID = @intID
	END



	

RETURN









GO
