USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Adresse_DE]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Adresse_DE]
	(	
	@intID											int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(


SELECT		DE.DE_ID, DA.PersAdr_ID, DA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
			Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
			   
FROM		dbo.Datenbankeinstellungen DE
			
			INNER JOIN
			(SELECT PersAdr_ID, Adr_ID, DE_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS DA	ON	DA.DE_ID = DE.DE_ID 

			INNER JOIN
			(	SELECT		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
							Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
				FROM		dbo.Adressen 
				WHERE		Adr_aktuell = 1

			)	AS E ON E.Adr_ID = DA.Adr_ID

  WHERE		(DE.DE_ID = @intID OR @intID=0)
		
		AND
		
			((DA.PersAdr_TS IS NULL) OR
			(DA.PersAdr_ID =	(	SELECT TOP 1	PersAdr_ID
									FROM		(SELECT PersAdr_ID, DE_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr3		
									WHERE		DE_ID = DE.DE_ID
											AND PersAdr_TS = (		SELECT		MAX(PersAdr_TS) AS Expr1
																	FROM		(SELECT PersAdr_ID, DE_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr2
																	WHERE		DE_ID = DE.DE_ID))))


)
GO
