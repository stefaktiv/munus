USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersTel]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_PersTel] 

           
		@intPersTel_ID				int				= 0,
		@intPers_ID					int				= NULL,  
		@intGmd_ID					int				= NULL,  
		@intJUR_ID					int				= NULL,  
		@intVER_ID					int				= NULL,  
		@intTel_ID 					int				= NULL,
		@strPersTel_Quelle  		nvarchar(250)	= NULL,
		@strPersTel_Hinweistext		nvarchar(250)	= NULL,
		@bPersTel_inaktuell			bit				= NULL,
		@dPersTel_inaktuell_seit	date			= NULL,
		@intBenutzer_ID			int	= NULL


AS


SET NOCOUNT ON


DECLARE @strPersTel_TS	datetime2(7)

SET	@strPersTel_TS = sysdatetime()


--Fehler abfangen
If @intPersTel_ID = 0
   RETURN



UPDATE	PersTel 

SET		Pers_ID						= COALESCE(@intPers_ID, Pers_ID),
		Gmd_ID						= COALESCE(@intGmd_ID, Gmd_ID),
		JUR_ID						= COALESCE(@intJUR_ID, JUR_ID),
		VER_ID						= COALESCE(@intVER_ID, VER_ID),
		Tel_ID						= COALESCE(@intTel_ID, Tel_ID),
		PersTel_Quelle				= COALESCE(@strPersTel_Quelle, PersTel_Quelle),
		PersTel_Hinweistext			= COALESCE(@strPersTel_Hinweistext, PersTel_Hinweistext),
		PersTel_inaktuell			= COALESCE(@bPersTel_inaktuell, PersTel_inaktuell),
		PersTel_inaktuell_seit		= COALESCE(@dPersTel_inaktuell_seit, PersTel_inaktuell_seit),
		PersTel_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		PersTel_geändert_durch		= @intBenutzer_ID,
		PersTel_Änderungshinweis = NULL,
		PersTel_TS					= @strPersTel_TS

WHERE	PersTel_ID = @intPersTel_ID



-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl


RETURN





GO
