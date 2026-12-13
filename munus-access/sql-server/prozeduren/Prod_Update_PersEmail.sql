USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_PersEmail] 

           
		@intPersEmail_ID				int				= 0,
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intJUR_ID						int				= NULL,  
		@intVER_ID						int				= NULL,  
		@intEmail_ID 					int				= NULL,
		@strPersEmail_Quelle  			nvarchar(250)	= NULL,
		@strPersEmail_Hinweistext		nvarchar(250)	= NULL,
		@bPersEmail_inaktuell			bit				= NULL,
		@dPersEmail_inaktuell_seit		date			= NULL,
		@intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON

DECLARE @strPersEmail_TS	datetime2(7)


--Fehler abfangen
If @intPersEmail_ID = 0
   RETURN


SET	@strPersEmail_TS = sysdatetime()



UPDATE	PersEmail 

SET		Pers_ID						= COALESCE(@intPers_ID, Pers_ID),
		Gmd_ID						= COALESCE(@intGmd_ID, Gmd_ID),
		JUR_ID						= COALESCE(@intJUR_ID, JUR_ID),
		VER_ID						= COALESCE(@intVER_ID, VER_ID),
		Email_ID					= COALESCE(@intEmail_ID, Email_ID),
		PersEmail_Quelle			= COALESCE(@strPersEmail_Quelle, PersEmail_Quelle),
		PersEmail_Hinweistext		= COALESCE(@strPersEmail_Hinweistext, PersEmail_Hinweistext),
		PersEmail_inaktuell			= COALESCE(@bPersEmail_inaktuell, PersEmail_inaktuell),
		PersEmail_inaktuell_seit	= COALESCE(@dPersEmail_inaktuell_seit, PersEmail_inaktuell_seit),
		PersEmail_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		PersEmail_geändert_durch	= @intBenutzer_ID,
		PersEmail_Änderungshinweis = NULL,
		PersEmail_TS				= @strPersEmail_TS

WHERE	PersEmail_ID = @intPersEmail_ID


-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl


RETURN





GO
