USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Rufnummer_Nutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Rufnummer_Nutzer] 
           
@intTel_ID		int
		

AS


SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, PersTel_Letzte_Änderung
			   
FROM		Personen P 

			INNER JOIN
			PersTel PT ON P.Pers_ID = PT.Pers_ID
		   
WHERE		Tel_ID = @intTel_ID

ORDER BY	Pers_Nachname, Pers_Vorname



RETURN






GO
