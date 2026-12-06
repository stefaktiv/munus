USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person_Buchungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Person_Buchungen]
           
@intPers_ID			int,
@dBeginn			datetime		= NULL,
@dEnde				datetime		= NULL
		

AS


SELECT	*
FROM	(	SELECT	*
		
			FROM	(	SELECT		BU_ID, BU.BUA_ID, 0 AS PersFZ_ID, BU_Datum, BU_Betrag, BU_Text, (CASE WHEN BUA_Spendenquittung = 1 THEN 4 ELSE 5 END) AS Art

						FROM		Buchungen BU

									INNER JOIN
									Buchungsart BUA		ON BU.BUA_ID = BUA.BUA_ID

						WHERE		Pers_ID = @intPers_ID
								AND	BUA_PersFZ=0
								AND	BU_Datum >= @dBeginn
								AND BU_Datum <= @dEnde
		
					) AS Temp1


					UNION


					SELECT	0 AS BU_ID, -1 AS BUA_ID, PersFZ_ID, PersFZ_Anmeldedatum AS BU_Datum, Offene_Zahlungen AS BU_Betrag, 
							(CASE WHEN PersFZ_Stornierung = 0 THEN 'Anmeldung ' + CONVERT(NVARCHAR, PersFZ_ID) + ' ' + FZ_Titel + ' in ' + FZ_Ort
							      ELSE 'Stornokosten ' + CONVERT(NVARCHAR, PersFZ_ID) + ' ' + FZ_Titel + ' in ' + FZ_Ort END) AS BU_Text, Art

					FROM	(	SELECT	PFZ.PersFZ_ID, (ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0) +
										(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Storno, 0))) AS Offene_Zahlungen, FZ_Titel, FZ_Ort, PersFZ_Anmeldedatum, 
										PersFZ_Stornierung, (CASE WHEN FZ_Art = 1000 THEN 3 ELSE CASE WHEN FZ_Art = 2000 THEN 2 ELSE 1 END END) AS Art

								FROM	Personen P

										INNER JOIN
										PersFZ PFZ ON PFZ.Pers_ID = P.Pers_ID
			
										INNER JOIN
										Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
											FROM		Buchungen
											WHERE		BUA_ID IN (11, 111)
											GROUP BY	PersFZ_ID, Pers_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS TN_Gebühren
											FROM		Buchungen
											WHERE		BUA_ID = 51
											GROUP BY	PersFZ_ID, Pers_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
											FROM		Buchungen
											WHERE		BUA_ID = 52
											GROUP BY	PersFZ_ID, Pers_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS Rabatt
											FROM		Buchungen
											WHERE		BUA_ID > 150
											GROUP BY	PersFZ_ID, Pers_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS Bezahlter_Storno
											FROM		Buchungen
											WHERE		BUA_ID IN (13, 113)
											GROUP BY	PersFZ_ID, Pers_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

										LEFT OUTER JOIN
										(	SELECT		PersFZ_ID, Pers_ID, SUM(BU_Betrag) AS Stornogebühren
											FROM		Buchungen
											WHERE		BUA_ID = 53
											GROUP BY	PersFZ_ID, Pers_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

										WHERE	P.Pers_ID = @intPers_ID
			
										GROUP BY	PFZ.PersFZ_ID, TN_Gebühren, TN_Gebühren_Extra, Rabatt, Bezahlter_Betrag, 
										            Stornogebühren, Bezahlter_Storno, FZ_Titel, FZ_Ort, PersFZ_Anmeldedatum,
													PersFZ_Stornierung, FZ_Art
							
							) AS TEMP2
					
					WHERE		Offene_Zahlungen <> 0
							OR	(PersFZ_Anmeldedatum >= @dBeginn AND PersFZ_Anmeldedatum <= @dEnde)

		) Temp3

ORDER BY	BU_Datum




RETURN






GO
