USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Emailadresse_DE]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Emailadresse_DE]
	(	
	@intID							int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS

RETURN 

(



SELECT		DE.DE_ID, PE.PersEmail_ID, PE.Email_ID, Email_Adresse
			   
FROM		dbo.Datenbankeinstellungen DE
			
			INNER JOIN
			(SELECT PersEmail_ID, Email_ID, DE_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS PE	ON	PE.DE_ID = DE.DE_ID

			INNER JOIN
			(	SELECT		Email_ID, Email_Adresse 
				FROM		dbo.Emailadressen 
				WHERE		Email_Aktuell = 1
			)	AS E ON E.Email_ID = PE.Email_ID

  WHERE		(DE.DE_ID= @intID OR @intID=0)
		
		AND
		
			((PE.PersEmail_TS IS NULL) OR
			(PE.PersEmail_ID =	(	SELECT TOP 1	PersEmail_ID
									FROM		(SELECT PersEmail_ID, DE_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail3		
									WHERE		DE_ID = DE.DE_ID
											AND PersEmail_TS = (	SELECT		MAX(PersEmail_TS) AS Expr1
																	FROM		(SELECT PersEmail_ID, DE_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail2
																	WHERE		DE_ID = DE.DE_ID))))




)
GO
