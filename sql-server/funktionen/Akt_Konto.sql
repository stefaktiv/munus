USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Akt_Konto]
	(	
	@intID						int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(



SELECT		P.Pers_ID, PK.PersKto_ID, PK.Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ
			   
FROM		dbo.Personen P
			
			INNER JOIN
			(SELECT PersKto_ID, Kto_ID, Pers_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PK	ON	PK.Pers_ID = P.Pers_ID 

			INNER JOIN
			(	SELECT		Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ
				FROM		dbo.Konten 
				WHERE		Kto_aktuell = 1

			)	AS E ON E.Kto_ID = PK.Kto_ID

  WHERE		(P.Pers_ID = @intID OR @intID=0)
		
		AND
		
			((PK.PersKto_TS IS NULL) OR
			(PK.PersKto_ID =	(	SELECT TOP 1	PersKto_ID
									FROM		(SELECT PersKto_ID, Pers_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto3		
									WHERE		Pers_ID = P.Pers_ID
											AND PersKto_TS = (		SELECT		MAX(PersKto_TS) AS Expr1
																	FROM		(SELECT PersKto_ID, Pers_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto2
																	WHERE		Pers_ID = P.Pers_ID))))


)
GO
