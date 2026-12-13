USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Eckdaten] 
           
	@intFZ_ID		int,
	@intAufrufart	int = 1
		

AS


-- Ruft die Eckdaten als Recordset ab
IF	@intAufrufart = 1
	BEGIN

	SELECT	COALESCE(FZ_Ort, '') AS FZ_Ort, COALESCE(FZ_Titel, '') AS FZ_Titel
	FROM	Freizeiten	   
	WHERE	FZ_ID = @intFZ_ID
	RETURN

	END


	-- Ruft die Eckdaten als zusammengefasster Text ab
IF	@intAufrufart = 2
	BEGIN

	SELECT	COALESCE(FZ_Titel, '') + ' in ' + COALESCE(FZ_Ort, '') AS Freizeit
	FROM	Freizeiten	   
	WHERE	FZ_ID = @intFZ_ID
	RETURN

	END





RETURN





GO
