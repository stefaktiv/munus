USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchung_Buchungskonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchung_Buchungskonto]
           
@intBU_ID		int
		


AS  




SELECT		BK_ID, BUK_Nummer, BK_Nummer, BK_Titel, BUK_Titel
			   
FROM		dbo.Buchungskonten BK
		
			LEFT OUTER JOIN
			dbo.Buchungskategorien	BUK	ON	BK.BUK_ID = BUK.BUK_ID

WHERE		BK_inaktuell=0

ORDER BY	BUK_Nummer, BK_Nummer



RETURN





GO
