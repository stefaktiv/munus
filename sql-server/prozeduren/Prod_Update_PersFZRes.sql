USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersFZRes]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersFZRes]

	@intPersFZRes_ID				int				= 0,
	@intRes_ID						int				= NULL,
	@intPersFZ_ID					int				= NULL,
	@strPersFZRes_Hinweistext		nvarchar(255)	= NULL,
	@bPersFZRes_inaktuell			bit				= NULL,
	@dPersFZRes_inaktuell_seit		datetime		= NULL,
	@intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON

IF  @intPersFZRes_ID = 0
    RETURN


UPDATE PersFZRes

SET		Res_ID						= COALESCE(@intRes_ID, Res_ID), 
		PersFZ_ID					= COALESCE(@intPersFZ_ID, PersFZ_ID), 
		PersFZRes_Hinweistext		= COALESCE(@strPersFZRes_Hinweistext, PersFZRes_Hinweistext), 
		PersFZRes_inaktuell			= COALESCE(@bPersFZRes_inaktuell, PersFZRes_inaktuell), 
		PersFZRes_inaktuell_seit	= COALESCE(@dPersFZRes_inaktuell_seit, PersFZRes_inaktuell_seit), 
		PersFZRes_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		PersFZRes_geändert_durch	= @intBenutzer_ID 

WHERE PersFZRes_ID= @intPersFZRes_ID


SELECT @@ROWCOUNT AS Treffer

RETURN




GO
