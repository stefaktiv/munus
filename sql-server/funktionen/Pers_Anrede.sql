USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Pers_Anrede]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Pers_Anrede]
	(	
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(

SELECT		P.Pers_ID, (CASE	WHEN Pers_Geschlecht = 10 
								THEN 'Lieber ' + Pers_Vorname
								ELSE CASE	WHEN Pers_Geschlecht = 20
											THEN 'Liebe ' + Pers_Vorname
											ELSE 'Liebe/r ' + Pers_Vorname
											END
								END) AS Anrede
FROM		dbo.Personen P

)
GO
