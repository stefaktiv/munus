USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Zusatzdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Zusatzdaten] 
           
@intPersFZ_ID		int
		


AS  




SELECT  P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
		(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - FZ_Anzahlung) AS Preis_ohne_Anzahlung,
		(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung, 
		
		DATEDIFF(YY, Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR
                         MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END AS Alter_bei_Freizeitbeginn, 

		CASE WHEN (DATEDIFF(dd , { fn NOW() } , FZ_Beginn)) > 0 THEN DATEDIFF(dd , { fn NOW() } , FZ_Beginn) ELSE 0 END AS Tage_bis_FZ_Beginn,
		
		Bezahlter_Betrag AS PersFZ_Gesamtzahlung, 
		CASE WHEN PersFZ_Stornierung = 1 THEN (Stornogebühren - Bezahlter_Storno) ELSE 0 END AS PersFZ_Storno_offener_Betrag, 
		Stornogebühren AS PersFZ_Stornokosten


FROM	dbo.PersFZ PFZ
		
		INNER JOIN
		dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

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







GO
