USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Emailadresse]
	(	
	@intID											int		= 0,
	@intEmail_Newslettersperre						int		= NULL,
	@intEmail_Sperre_Geburtstagsmails				int		= NULL,
	@intEmail_Sperre_Mitarbeiteraktualisierung		int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(


SELECT		P.Pers_ID, PE.PersEmail_ID, PE.Email_ID, Email_Adresse
			   
FROM		dbo.Personen P
			
			INNER JOIN
			(SELECT PersEmail_ID, Email_ID, Pers_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS PE	ON	PE.Pers_ID = P.Pers_ID 

			INNER JOIN
			(	SELECT		Email_ID, Email_Adresse
				FROM		dbo.Emailadressen 
				WHERE		Email_Aktuell = 1
						AND	(Email_Newslettersperre = @intEmail_Newslettersperre OR @intEmail_Newslettersperre IS NULL)
						AND	(Email_Sperre_Geburtstagsmails = @intEmail_Sperre_Geburtstagsmails OR @intEmail_Sperre_Geburtstagsmails IS NULL)
						AND	(Email_Sperre_Mitarbeiteraktualisierung = @intEmail_Sperre_Mitarbeiteraktualisierung OR @intEmail_Sperre_Mitarbeiteraktualisierung IS NULL)

			)	AS E ON E.Email_ID = PE.Email_ID

  WHERE		(P.Pers_ID = @intID OR @intID=0)
		
		AND
		
			((PE.PersEmail_TS IS NULL) OR
			(PE.PersEmail_ID =	(	SELECT TOP 1	PersEmail_ID
									FROM		(SELECT PersEmail_ID, Pers_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail3		
									WHERE		Pers_ID = P.Pers_ID
											AND PersEmail_TS = (	SELECT		MAX(PersEmail_TS) AS Expr1
																	FROM		(SELECT PersEmail_ID, Pers_ID, PersEmail_TS FROM dbo.PersEmail WHERE PersEmail_inaktuell = 0) AS persemail2
																	WHERE		Pers_ID = P.Pers_ID))))


)

GO
