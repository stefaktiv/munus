USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungskonten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungskonten] 
           
@intVER_ID		int				= NULL,
@dBeginn		datetime		= NULL,
@dEnde			datetime		= NULL

		

AS


SELECT			BK.BK_ID, BUK_Nummer, BK_Nummer, BK_Titel, BK_inaktuell, BUK_Titel, BUK.BUK_ID,
				COUNT(BU.BU_ID) AS Anzahl_BU, SUM(BU.BU_Betrag) AS Summe_BU,
				(CASE WHEN SUM(BUKR.BU_Betrag) <> 0 THEN -1 ELSE 0 END) AS Kostenrahmen 
			   
FROM			Buchungskonten BK
		
				LEFT OUTER JOIN
				Buchungskategorien	BUK	ON	BK.BUK_ID = BUK.BUK_ID

				LEFT OUTER JOIN
				Buchungen BU ON		BK.BK_ID = BU.BK_ID
								AND	BU.BU_Datum >= @dBeginn
								AND BU.BU_Datum <= @dEnde
								AND BU.BUA_ID IN (	SELECT	BUA_ID
													FROM	Buchungsart
													WHERE	BUA_EÜR = 1)

				LEFT OUTER JOIN
				Buchungen BUKR ON		BK.BK_ID = BUKR.BK_ID
									AND	BUKR.BU_Datum >= @dBeginn
									AND BUKR.BU_Datum <= @dEnde
									AND BUKR.BUA_ID = 100


GROUP BY		BK.BK_ID, BUK_Nummer, BK_Nummer, BK_Titel, BK_inaktuell, BUK_Titel, BUK.BUK_ID

ORDER BY		BUK_Nummer, BK_Nummer

		


RETURN





GO
