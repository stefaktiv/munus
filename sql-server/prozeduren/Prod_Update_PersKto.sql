USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersKto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_PersKto] 

           
		@intPersKto_ID					int				= 0,
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intJUR_ID						int				= NULL,  
		@intVER_ID						int				= NULL,  
		@intKto_ID 						int				= NULL,
		@strPersKto_Hinweistext			nvarchar(250)	= NULL,
		@bPersKto_inaktuell				bit				= NULL,
		@dPersKto_inaktuell_seit		date			= NULL,
		@intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON


DECLARE @strPersKto_TS	datetime2(7)

SET	@strPersKto_TS = sysdatetime()



--Fehler abfangen
If @intPersKto_ID = 0
   RETURN


UPDATE	PersKto 

SET		Pers_ID					= COALESCE(@intPers_ID, Pers_ID),
		Gmd_ID					= COALESCE(@intGmd_ID, Gmd_ID),
		JUR_ID					= COALESCE(@intJUR_ID, JUR_ID),
		VER_ID					= COALESCE(@intVER_ID, VER_ID),
		Kto_ID					= COALESCE(@intKto_ID, Kto_ID),
		PersKto_inaktuell		= COALESCE(@bPersKto_inaktuell, PersKto_inaktuell),
		PersKto_inaktuell_seit	= COALESCE(@dPersKto_inaktuell_seit, PersKto_inaktuell_seit),
		PersKto_Hinweistext		= COALESCE(@strPersKto_Hinweistext, PersKto_Hinweistext),
		PersKto_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		PersKto_geändert_durch	= @intBenutzer_ID,
		PersKto_Änderungshinweis = NULL,
		PersKto_TS				= @strPersKto_TS

WHERE PersKto_ID = @intPersKto_ID


-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl


RETURN





GO
