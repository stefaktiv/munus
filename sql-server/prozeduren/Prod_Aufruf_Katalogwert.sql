USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Katalogwert]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Katalogwert] 
           
	@intKat_ID				int		= 0,
	@intAufrufart			int		= 1
		

AS


-- Aufruf eines bestimmten Katalogwertes
IF	@intAufrufart = 1
	
	BEGIN

	SELECT	*

	FROM	Katalogwerte

	WHERE	Kat_ID = @intKat_ID

	RETURN

	END

	



RETURN





GO
