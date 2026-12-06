USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Adresse_Org]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Adresse_Org]
	(	
	@intID											int		= 0,
	@intAdr_Newslettersperre						int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(


SELECT		O.Org_ID, OA.PersAdr_ID, OA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
			Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
			   
FROM		dbo.Organisationen O
			
			INNER JOIN
			(SELECT PersAdr_ID, Adr_ID, Org_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS OA	ON	OA.Org_ID = O.Org_ID 

			INNER JOIN
			(	SELECT		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
							Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
				FROM		dbo.Adressen 
				WHERE		Adr_aktuell = 1
						AND	(Adr_Newslettersperre = @intAdr_Newslettersperre OR @intAdr_Newslettersperre IS NULL)

			)	AS E ON E.Adr_ID = OA.Adr_ID

  WHERE		(O.Org_ID = @intID OR @intID=0)
		
		AND
		
			((OA.PersAdr_TS IS NULL) OR
			(OA.PersAdr_ID =	(	SELECT TOP 1	PersAdr_ID
									FROM		(SELECT PersAdr_ID, Org_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr3		
									WHERE		Org_ID = O.Org_ID
											AND PersAdr_TS = (		SELECT		MAX(PersAdr_TS) AS Expr1
																	FROM		(SELECT PersAdr_ID, Org_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr2
																	WHERE		Org_ID = O.Org_ID))))


)
GO
