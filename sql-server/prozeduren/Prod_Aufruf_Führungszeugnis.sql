USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Führungszeugnis] 
           
@intFÜZ_ID		int,
@intAufrufart	int	= 1
		

AS



-- Standardaufruf der FÜZ-Daten
IF	@intAufrufart = 1

	BEGIN
	
	SELECT	*
		   
	FROM	Führungszeugnisse
		   
	WHERE	FÜZ_ID = @intFÜZ_ID

	END





RETURN





GO
