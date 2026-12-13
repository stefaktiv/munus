USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungsschlagworte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungsschlagworte]
           
@intAufrufart			int = 1
		

AS




-- Es sollen die aktiven Buchungsschlagworte aufgerufen werden
IF	@intAufrufart = 1
	BEGIN
	
	SELECT	BUS_ID, BUS_Titel
	FROM	Buchungsschlagworte
	WHERE	BUS_inaktuell = 0

	RETURN
	
	END


-- Es sollen die Buchungsschlagworte aufgerufen werden
IF	@intAufrufart = 2
	BEGIN
	
	SELECT	BUS_ID, BUS_Titel, BUS_Beschreibung, BUS_inaktuell
	FROM	Buchungsschlagworte
	
	RETURN

	END





RETURN










GO
