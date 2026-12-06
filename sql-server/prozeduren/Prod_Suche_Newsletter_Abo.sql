USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_Abo]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_Abo] 
           
		@intNL_ID		int
	

AS


SELECT		E.Email_ID, Email_Adresse, NL_Titel
			   
FROM		Emailadressen E

			INNER JOIN
			EmailNL ENL ON E.Email_ID = ENL.Email_ID 
		
			INNER JOIN
			Newsletter NL ON ENL.NL_ID = NL.NL_ID
		   
WHERE		ENL.NL_ID = @intNL_ID 
		AND	Email_Aktuell = 1 
		AND	EmailNL_inaktuell = 0
		   
GROUP BY E.Email_ID, Email_Adresse, NL_Titel

OPTION (RECOMPILE)



RETURN






GO
