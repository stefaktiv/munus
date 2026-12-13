USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person_Buchungen_Summe]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Person_Buchungen_Summe]
           
@intPers_ID		int
		

AS


SELECT	(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0) +
		(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Storno, 0))) AS Offene_Zahlungen

FROM	Personen P

		LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
			FROM		Buchungen
			WHERE		BUA_ID IN (11, 111)
			GROUP BY	Pers_ID) AS BB ON BB.Pers_ID = P.Pers_ID

		LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS TN_Gebühren
			FROM		Buchungen
			WHERE		BUA_ID = 51
			GROUP BY	Pers_ID) AS TNG ON TNG.Pers_ID = P.Pers_ID

		LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
			FROM		Buchungen
			WHERE		BUA_ID = 52
			GROUP BY	Pers_ID) AS TNGE ON TNGE.Pers_ID = P.Pers_ID

		LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS Rabatt
			FROM		Buchungen
			WHERE		BUA_ID > 150
			GROUP BY	Pers_ID) AS RA ON RA.Pers_ID = P.Pers_ID

        LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS Bezahlter_Storno
			FROM		Buchungen
			WHERE		BUA_ID IN (13, 113)
			GROUP BY	Pers_ID) AS BS ON BS.Pers_ID = P.Pers_ID

		LEFT OUTER JOIN
		(	SELECT		Pers_ID, SUM(BU_Betrag) AS Stornogebühren
			FROM		Buchungen
			WHERE		BUA_ID = 53
			GROUP BY	Pers_ID) AS SG ON SG.Pers_ID = P.Pers_ID


WHERE	P.Pers_ID = @intPers_ID



RETURN






GO
