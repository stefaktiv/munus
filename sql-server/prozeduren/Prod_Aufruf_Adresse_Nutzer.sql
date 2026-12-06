USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Adresse_Nutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Adresse_Nutzer] 
           
@intAdr_ID		int
		


AS  


SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, PersAdr_Letzte_Änderung
			   
FROM		dbo.Personen P 

			INNER JOIN
			dbo.PersAdr PA ON P.Pers_ID = PA.Pers_ID
		   
WHERE		Adr_ID = @intAdr_ID


RETURN




GO
