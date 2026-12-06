USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungsschlagwort]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungsschlagwort]
           
	@intBUS_ID			int = 0,
	@intAufrufart		int = 1
		

AS




-- Es soll ein konkretes Buchungsschlagwort aufgerufen werden
IF	@intAufrufart = 1
	BEGIN
	
	SELECT	*
	FROM	Buchungsschlagworte
	WHERE	BUS_ID = @intBUS_ID

	RETURN
	
	END







RETURN










GO
