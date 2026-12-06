USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Umsätze]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO








CREATE PROCEDURE [dbo].[Prod_Aufruf_Umsätze] 
           
@intUms_ID				int,
@Ums_bearbeitet			bit,
@intAufrufart			int,
@dUms_Anlagedatum		datetime		= NULL,
@dBeginn				datetime		= NULL,
@dEnde					datetime		= NULL,
@strUms_Kontonummer		nvarchar(10)	= NULL,
@intKto_ID				int				= 0
		


AS



-- Ruft die Umsatzliste für die Onlinebanking-Komponente auf
IF	@intAufrufart = 0
	BEGIN
	SELECT		Ums_ID, BU_ID, Ums_Kontonummer, Ums_BLZ, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_bearbeitet
	FROM		Umsätze
	WHERE		(Ums_Anlagedatum>@dUms_Anlagedatum OR @dUms_Anlagedatum IS NULL)
	END



-- Ruft die Umsatzliste für das Finanzmenü auf
IF	@intAufrufart = 1
	BEGIN
	SELECT		Ums_ID, Ums.Kto_ID, Kto_Nr, BU_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_bearbeitet
	
	FROM		dbo.Umsätze Ums

				INNER JOIN
				dbo.Konten K	ON		Ums.Kto_ID = K.Kto_ID
									AND	K.Kto_Barkonto = 0
	
	WHERE		Ums_bearbeitet = 0
			OR	Ums_Buchungsdatum > GETDATE() - 60
	
	END


-- Ruft die Umsatzinformationen zu einem bestimmten Umsatz auf
IF	@intAufrufart = 2
	BEGIN
	SELECT		Ums_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, Ums_BLZ_Partner, Ums_IBAN_Partner,
				Ums_Verwendungszweck, Ums_bearbeitet, Ums_Anlagedatum, Ums_angelegt_durch, Ums_letzte_Änderung, Ums_geändert_durch
	FROM		dbo.Umsätze
	WHERE		Ums_ID = @intUms_ID
	END


IF	@intAufrufart = 3
	BEGIN
	SELECT		*
	FROM		dbo.Umsätze
	WHERE		Ums_bearbeitet = @Ums_bearbeitet
			AND	Ums_Betrag > 0
	END


-- Ruft die Umsatzinformationen eines bestimmten Jahres auf
IF	@intAufrufart = 4
	BEGIN

	SELECT		Ums.Ums_ID, Ums.Kto_ID, Ums_BLZ, Ums_Kontonummer, Ums_Buchungsdatum, Ums.Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, 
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
			AND	Kto_Barkonto = 0

	END


-- Ruft die Finanzkonten auf
IF	@intAufrufart = 5
	BEGIN
	SELECT		Kto_ID, Kto_BLZ, Kto_Nr
	FROM		dbo.Konten
	WHERE		Kto_Onlinebanking = 1
			AND	Kto_aktuell = 1
	END


-- Ruft die Umsätze eines bestimmten Kontos auf
IF	@intAufrufart = 6
	BEGIN
	SELECT		*
	FROM		dbo.Umsätze
	WHERE		Ums_Kontonummer = @strUms_Kontonummer
			AND	(Ums_Buchungsdatum >= @dBeginn OR @dBeginn IS NULL)
			AND	(Ums_Buchungsdatum <= @dEnde OR @dEnde IS NULL)
	ORDER BY Ums_ID
	END


-- Ruft die Umsätze anhand der ID eines Kontos auf
IF	@intAufrufart = 7
	BEGIN
	SELECT		Ums_ID, Kto_ID, BU_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_bearbeitet, Ums_Kontostand_laufend, Ums_Kontostand_Datum
	FROM		dbo.Umsätze
	WHERE		Kto_ID = @intKto_ID
	ORDER BY Ums_ID
	END


-- Ruft die Umsätze eines Kontos bzw. einer Barkasse auf, die größer als eine bestimmte ID sind (Benötigt für Änderungen bei Umsätzen der Barkasse)
IF	@intAufrufart = 8
	BEGIN
	SELECT			Ums_ID, Kto_ID, BU_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_bearbeitet, Ums_Kontostand_laufend, Ums_Kontostand_Datum
	FROM			dbo.Umsätze
	WHERE			Kto_ID = @intKto_ID
				AND	Ums_ID > @intUms_ID
	ORDER BY	Ums_ID
	END



-- Ruft die Umsatzinformationen eines Kontos mit Buchungen auf 
IF	@intAufrufart = 9
	BEGIN

	SELECT		Ums.Ums_ID, Ums.Kto_ID, Ums_BLZ, Ums_Kontonummer, Ums_Buchungsdatum, Ums.Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, 
				Ums_BLZ_Partner, Ums_IBAN_Partner, Ums_Verwendungszweck, Ums_Kontostand_laufend, Ums_Kontostand_Datum,
				BU_Datum, BU_Betrag, BU_Belegnummer, BU_Text
	
	FROM		dbo.Umsätze Ums
				
				LEFT OUTER JOIN				
				dbo.Buchungen BU	ON	Ums.Ums_ID = BU.Ums_ID

	WHERE		Ums_Buchungsdatum >= @dBeginn
			AND	Ums_Buchungsdatum <= @dEnde
			AND	Kto_ID = @intKto_ID

	END




-- QS-Liste doppelte Umsätze -- Letzte Änderung: 29.01.2020
IF	@intAufrufart = 98
	BEGIN

	SELECT	ZR1.Ums_ID, Anzahl_Buchungen, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_IBAN_Partner

	FROM	(	SELECT	Ums_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Verwendungszweck, Ums_IBAN_Partner
		
				FROM	dbo.Umsätze U

				WHERE	U.Ums_ID IN	(	SELECT	U.Ums_ID
										FROM	dbo.Umsätze U
		
												INNER JOIN
												dbo.Umsätze Um	ON			ISNULL(U.Ums_Buchungsdatum, 0) = ISNULL(Um.Ums_Buchungsdatum, 0)
																AND		ISNULL(U.Ums_Betrag, 0) = ISNULL(Um.Ums_Betrag, 0)
																AND		ISNULL(U.Ums_Verwendungszweck, 0) = ISNULL(Um.Ums_Verwendungszweck, 0)
																AND		ISNULL(U.Ums_Verwendungszweck_Sepa, 0) = ISNULL(Um.Ums_Verwendungszweck_Sepa, 0)
																AND		ISNULL(U.Ums_Auftraggeber, 0) = ISNULL(Um.Ums_Auftraggeber, 0)
																AND		U.Ums_Kontonummer = Um.Ums_Kontonummer
																AND		U.Ums_ID <> Um.Ums_ID

										WHERE U.Ums_Kontonummer = @strUms_Kontonummer)

			) AS ZR1


			LEFT OUTER JOIN
			(	SELECT	U.Ums_ID, Count(Bu.Bu_ID) AS Anzahl_Buchungen
				FROM	dbo.Umsätze U
					
						LEFT OUTER JOIN
						dbo.Buchungen Bu ON U.Ums_ID = Bu.Ums_ID

				GROUP BY U.Ums_ID

			) AS ZR2

			ON ZR1.Ums_ID = ZR2.Ums_ID


	END




-- Ruft die Umsätze auf, bei denen zwar ein Endstand eingetragen ist, nicht jedoch ein laufender Kontostand
IF	@intAufrufart = 99
	BEGIN
	SELECT		*
	FROM		dbo.Umsätze
	WHERE		Ums_Kontostand_Nachher_Betrag <> 0
			AND Ums_Kontostand_laufend IS NULL
	END



		   

RETURN












GO
