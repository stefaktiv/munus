USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Emailadresse_Gmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Emailadresse_Gmd]
	(	
	@intID							int		= 0,
	@intEmail_Newslettersperre		int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS

RETURN 

(



SELECT		G.Gmd_ID, PE.PersEmail_ID, PE.Email_ID, Email_Adresse
			   
FROM		dbo.Gemeinden G
			
			INNER JOIN
			(SELECT PersEmail_ID, Email_ID, Gmd_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS PE	ON	PE.Gmd_ID = G.Gmd_ID

			INNER JOIN
			(	SELECT		Email_ID, Email_Adresse 
				FROM		dbo.Emailadressen 
				WHERE		Email_Aktuell = 1
						AND	(Email_Newslettersperre = @intEmail_Newslettersperre OR @intEmail_Newslettersperre IS NULL)
			)	AS E ON E.Email_ID = PE.Email_ID

  WHERE		(G.Gmd_ID= @intID OR @intID=0)
		
		AND
		
			((PE.PersEmail_TS IS NULL) OR
			(PE.PersEmail_ID =	(	SELECT TOP 1	PersEmail_ID
									FROM		(SELECT PersEmail_ID, Gmd_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail3		
									WHERE		Gmd_ID = G.Gmd_ID
											AND PersEmail_TS = (	SELECT		MAX(PersEmail_TS) AS Expr1
																	FROM		(SELECT PersEmail_ID, Gmd_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail2
																	WHERE		Gmd_ID = G.Gmd_ID))))




)
GO
