USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Bezahldaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Bezahldaten]
           
@intPersFZ_ID		int,
@intAusgabeformat	int = 1
		


AS  




IF	@intAusgabeformat = 1

	BEGIN

	SELECT  PFZ.PersFZ_ID, F.FZ_ID, PersFZ_Status_Person, Pers_ID, ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag,  (CASE WHEN ISNULL(Rabatt, 0) > 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - FZ_Anzahlung) AS Preis_ohne_Anzahlung, 
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,  
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0)) AS Fällige_Gebühren,
			(Stornogebühren - Bezahlter_Storno) AS Offene_Stornozahlung, Stornogebühren AS PersFZ_Stornokosten, FZ_Preis, FZ_Anzahlung

	FROM	dbo.PersFZ PFZ

			INNER JOIN
			dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (51, 54)
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (52, 55)
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Storno
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (13, 113)
				GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 53
				GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

	RETURN

	END



-- Gibt eine Liste aus, in der auch Namen enthalten sind
IF	@intAusgabeformat = 2

	BEGIN

	SELECT  P.Pers_ID, Pers_Nachname, Pers_Vorname, F.FZ_ID, FZ_Preis, FZ_Anzahlung,
			PFZ.PersFZ_ID, PersFZ_Anmeldedatum, PersFZ_Anmeldezeit, PersFZ_Status_Person,
			ISNULL(Bezahlter_Betrag, 0) AS Bezahlter_Betrag,  (CASE WHEN ISNULL(Rabatt, 0) > 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, 
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0)) AS Fällige_Gebühren,
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - FZ_Anzahlung) AS Preis_ohne_Anzahlung, 
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,  
			(Stornogebühren - Bezahlter_Storno) AS Offene_Stornozahlung, Stornogebühren AS PersFZ_Stornokosten, FZ_Preis, FZ_Anzahlung,
			PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung

	FROM	dbo.PersFZ PFZ

			INNER JOIN
			dbo.Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID

			INNER JOIN
			dbo.Personen P		ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 51
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 52
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Storno
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (13, 113)
				GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 53
				GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID


	RETURN

	END




-- Gibt den reinen Betrefftext und Betrag für eine Überweisung bzw. einen QR-Code dafür aus
IF	@intAusgabeformat = 3

	BEGIN

	SELECT	'Anmeldung ' + CONVERT(nvarchar, @intPersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, PFZ.FZ_ID) + 
			' - TN ' + Pers_Vorname + ' ' + Pers_Nachname AS Überweisungstext,
			(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung

	FROM	dbo.PersFZ PFZ

			INNER JOIN
			dbo.Personen P		ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
				FROM		dbo.Buchungen
				WHERE		BUA_ID IN (11, 111)
				GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 51
				GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
				FROM		dbo.Buchungen
				WHERE		BUA_ID = 52
				GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
				FROM		dbo.Buchungen
				WHERE		BUA_ID > 150
				GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID


	RETURN

	END






RETURN







GO
