USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Konto_Nutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Konto_Nutzer] 
           
@intKto_ID		int
		

AS


SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, PersKto_Letzte_Änderung
			   
FROM		Personen P
		
			INNER JOIN
			PersKto PE ON P.Pers_ID = PE.Pers_ID
		   
WHERE		Kto_ID = @intKto_ID 
		AND	PersKto_inaktuell = 0



RETURN






GO
