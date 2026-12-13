USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeinde_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeinde_Eckdaten] 
           
	@intID				int,
	@intAufrufart		int	= 1
		

AS



-- Zum Aufruf wurde die Gemeinde-ID übergeben
IF	@intAufrufart = 1
	
	BEGIN
	SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession
	FROM	Gemeinden
	WHERE	Gmd_ID = @intID
	END



-- Zum Aufruf wurde die ID einer Gemeindemitarbeit übergeben
IF	@intAufrufart = 2
	
	BEGIN
	SELECT	G.Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession
	FROM	Gemeinden G
			INNER JOIN
			PersGmd PG ON G.Gmd_ID = PG.Gmd_ID
	WHERE	PersGmd_ID = @intID
	END





RETURN





GO
