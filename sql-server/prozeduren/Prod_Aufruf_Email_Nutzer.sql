USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Email_Nutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Email_Nutzer] 
           
@intEmail_ID		int
		

AS


SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, PersEmail_Letzte_Änderung
			   
FROM		Personen P
		
			INNER JOIN
			PersEmail PE ON P.Pers_ID = PE.Pers_ID
		   
WHERE		Email_ID = @intEmail_ID 
		AND	PersEmail_inaktuell = 0



RETURN






GO
