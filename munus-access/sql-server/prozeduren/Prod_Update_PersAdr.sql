USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersAdr] 

           
		@intPersAdr_ID					int				= 0,
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intJUR_ID						int				= NULL,  
		@intVER_ID						int				= NULL,  
		@intAdr_ID 						int				= NULL,
		@strPersAdr_Quelle  			nvarchar(250)	= NULL,
		@strPersAdr_Hinweistext			nvarchar(250)	= NULL,
		@bPersAdr_inaktuell				bit				= NULL,
		@dPersAdr_inaktuell_seit		date			= NULL,
		@intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON


DECLARE @strPersAdr_TS	datetime2(7)


SET	@strPersAdr_TS = sysdatetime()


--Fehler abfangen
If @intPersAdr_ID = 0
   RETURN



UPDATE	PersAdr 

SET		Pers_ID						= COALESCE(@intPers_ID, Pers_ID),
		Gmd_ID						= COALESCE(@intGmd_ID, Gmd_ID),
		JUR_ID						= COALESCE(@intJUR_ID, JUR_ID),
		VER_ID						= COALESCE(@intVER_ID, VER_ID),
		Adr_ID						= COALESCE(@intAdr_ID, Adr_ID),
		PersAdr_Quelle				= COALESCE(@strPersAdr_Quelle, PersAdr_Quelle),
		PersAdr_Hinweistext			= COALESCE(@strPersAdr_Hinweistext, PersAdr_Hinweistext),
		PersAdr_inaktuell			= COALESCE(@bPersAdr_inaktuell, PersAdr_inaktuell),
		PersAdr_inaktuell_seit		= COALESCE(@dPersAdr_inaktuell_seit, PersAdr_inaktuell_seit),
		PersAdr_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		PersAdr_geändert_durch		= @intBenutzer_ID,
		PersAdr_Änderungshinweis = NULL,
		PersAdr_TS					= @strPersAdr_TS


WHERE PersAdr_ID = @intPersAdr_ID


-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl



RETURN





GO
