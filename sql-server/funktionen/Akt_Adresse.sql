USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Akt_Adresse]
	(	
	@intID											int		= 0,
	@intAdr_Newslettersperre						int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(



SELECT		P.Pers_ID, PA.PersAdr_ID, PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
			Adr_Gemeinde_Schlüssel, Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
			   
FROM		dbo.Personen P
			
			INNER JOIN
			(SELECT PersAdr_ID, Adr_ID, Pers_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PA	ON	PA.Pers_ID = P.Pers_ID 

			INNER JOIN
			(	SELECT		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
							Adr_Gemeinde_Schlüssel, Adr_Kreis_Klartext, Adr_Bezirk_Klartext, Adr_Bundesland_Klartext, Adr_Newslettersperre
				FROM		dbo.Adressen 
				WHERE		Adr_aktuell = 1
						AND	(Adr_Newslettersperre = @intAdr_Newslettersperre OR @intAdr_Newslettersperre IS NULL)

			)	AS E ON E.Adr_ID = PA.Adr_ID

  WHERE		(P.Pers_ID = @intID OR @intID=0)
		
		AND
		
			((PA.PersAdr_TS IS NULL) OR
			(PA.PersAdr_ID =	(	SELECT TOP 1	PersAdr_ID
									FROM		(SELECT PersAdr_ID, Pers_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr3		
									WHERE		Pers_ID = P.Pers_ID
											AND PersAdr_TS = (		SELECT		MAX(PersAdr_TS) AS Expr1
																	FROM		(SELECT PersAdr_ID, Pers_ID, PersAdr_TS FROM dbo.PersAdr WHERE PersAdr_inaktuell = 0) AS PersAdr2
																	WHERE		Pers_ID = P.Pers_ID))))


)
GO
