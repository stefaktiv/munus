USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Datenbankanmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Datenbankanmeldung] 
           
@strSystemname		nvarchar(50),
@strComputername    nvarchar(50)
		

AS


DECLARE @intAnzahl_Benutzer		int


/*SELECT	@intAnzahl_Benutzer	=	SELECT COUNT(Benutzer_ID)
								FROM	
								*/




SELECT		B.Benutzer_ID, B.Benutzer_Vorname + ' ' + B.Benutzer_Nachname AS Benutzer_Name,
			(CASE WHEN B1.Benutzer_ID IS NOT NULL THEN 1 ELSE 0 END) AS Standardbenutzer

FROM		Benutzer B
      
			LEFT OUTER JOIN
			Benutzer B1 ON	(		B.Benutzer_ID = B1.Benutzer_ID 
							AND		B1.Benutzer_Computername = @strComputername 
							AND		B1.Benutzer_Systemname = @strSystemname)
		   
WHERE		B.Benutzer_inaktiv = 0 

ORDER BY	B1.Benutzer_ID DESC, Benutzer_Name




RETURN





GO
