USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungskategorien]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungskategorien] 
           
@intVER_ID			int				= 0,
@intAufrufart		int				= 1,
@dBeginn			datetime		= NULL,
@dEnde				datetime		= NULL
		

AS



-- Auflistung für Finanzmenü
If	@intAufrufart = 1
	
	BEGIN

	SELECT	BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BUK_Freizeiten, BUK_inaktuell, SUM(BU_Betrag) AS Summe_BU,
			COUNT(DISTINCT BK_ID) AS Anzahl_BK, COUNT(DISTINCT FZ_ID) AS Anzahl_Freizeiten
			
	FROM	Buchungskategorien BUK

			LEFT OUTER JOIN

			(		SELECT		BU.BU_ID, BU.BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, NULL AS FZ_ID,
								BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, 
								(CONVERT(nvarchar, BUK.BUK_Nummer) + ' ' + CONVERT(nvarchar, BK.BK_Nummer)  + ' ' + BK.BK_Titel) AS Buchungskonto
				   
					FROM		Buchungskategorien BUK
	
								INNER JOIN
								Buchungskonten BK		ON BK.BUK_ID = BUK.BUK_ID

								INNER JOIN
								dbo.Buchungen_EÜR(NULL, NULL) BU	ON BK.BK_ID = BU.BK_ID
		   
					WHERE		BU_Datum >= @dBeginn
							AND BU_Datum <= @dEnde


					UNION	

					SELECT		BU.BU_ID, BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, F.FZ_ID,
								FZ_Titel AS BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, 
								(CONVERT(nvarchar, BUK.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID)  + ' ' + FZ_Titel) AS Buchungskonto
				   
					FROM		Buchungskategorien BUK
	
								INNER JOIN
								Freizeiten F			ON		BUK.BUK_ID = F.BUK_ID_Einnahmen

								INNER JOIN
								dbo.Buchungen_EÜR(NULL, 100) BU	ON		BU.FZ_ID = F.FZ_ID
		   
					WHERE		BU_Datum >= @dBeginn
							AND BU_Datum <= @dEnde


					UNION	

					SELECT		BU.BU_ID, BK_ID, BUK.BUK_ID, BU.Ums_ID, BU.BUS_ID, F.FZ_ID,
								FZ_Titel AS BK_Titel, BU_Datum, BU_Betrag, BU_Text, BUA_Titel, 
								(CONVERT(nvarchar, BUK.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, F.FZ_ID)  + ' ' + FZ_Titel) AS Buchungskonto
				   
					FROM		Buchungskategorien BUK
	
								INNER JOIN
								Freizeiten F			ON		BUK.BUK_ID = F.BUK_ID_Ausgaben

								INNER JOIN
								dbo.Buchungen_EÜR(100, NULL) BU	ON BU.FZ_ID = F.FZ_ID
		   
					WHERE		BU_Datum >= @dBeginn
							AND BU_Datum <= @dEnde

			) AS ZR1	ON ZR1.BUK_ID = BUK.BUK_ID
	
	GROUP BY BUK.BUK_ID, BUK.BUK_Nummer, BUK_Titel, BUK_Freizeiten, BUK_inaktuell
			
	RETURN

	END



-- Auflistung für Freizeitmenü
If	@intAufrufart = 2
	
	BEGIN

	SELECT		BUK_ID, BUK_Nummer, BUK_Titel 
			   
	FROM		Buchungskategorien	BUK

	WHERE		BUK_Freizeiten = 1

	ORDER BY	BUK_Nummer

	END	




-- Freizeiten eines Jahres ohne Buchungskategorie
If	@intAufrufart = 3

	BEGIN

	SELECT		F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn, BUK_ID_Ausgaben, BUK_ID_Einnahmen, COUNT(BU_ID) AS Anzahl_Buchungen
			   
	FROM		Freizeiten F

				LEFT OUTER JOIN
				Buchungen BU	ON BU.FZ_ID = F.FZ_ID

	WHERE		FZ_Beginn >= @dBeginn
			AND FZ_Beginn <= @dEnde
			AND	(		BUK_ID_Ausgaben IS NULL
					OR	BUK_ID_Ausgaben = 0
					OR	BUK_ID_Einnahmen IS NULL
					OR	BUK_ID_Einnahmen = 0)

	GROUP BY	F.FZ_ID, FZ_Titel, FZ_Ort, FZ_Beginn, BUK_ID_Ausgaben, BUK_ID_Einnahmen

	ORDER BY	F.FZ_ID

	END

	



RETURN






GO
