USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Update_PersGmd_Mitarbeiter] 
           

		@intPGMA_ID					int				= NULL,
		@intPersGmd_ID				int				= NULL,
		@intPGMA_Art				int				= NULL,
		@intPGMA_Funktion			int				= NULL,
		@strPGMA_Funktion_Freitext	nvarchar(50)	= NULL,
		@dPGMA_Beginn				date			= NULL,
		@dPGMA_Ende					date			= NULL,
		@bPGMA_inaktuell			bit				= 0,
		@intBenutzer_ID				int				= 0



AS  


	DECLARE @strPGMA_TS				datetime2(7)


IF 	@intBenutzer_ID = 0
	RETURN


SET	@strPGMA_TS = sysdatetime()

			   

UPDATE	dbo.PersGmd_Mitarbeiter 

SET		PersGmd_ID					=	COALESCE(@intPersGmd_ID, PersGmd_ID),
		PGMA_Art					=	COALESCE(@intPGMA_Art, PGMA_Art),
		PGMA_Funktion				=	COALESCE(@intPGMA_Funktion, PGMA_Funktion),
		PGMA_Funktion_Freitext		=	COALESCE(@strPGMA_Funktion_Freitext, PGMA_Funktion_Freitext),
		PGMA_Beginn					=	COALESCE(@dPGMA_Beginn, PGMA_Beginn),
		PGMA_Ende					=	COALESCE(@dPGMA_Ende, PGMA_Ende),
		PGMA_inaktuell				=	COALESCE(@bPGMA_inaktuell, PGMA_inaktuell),
		PGMA_Letzte_Änderung		=	CONVERT(DATE, GETDATE()), 
		PGMA_geändert_durch			=	@intBenutzer_ID,
		PGMA_TS						=	@strPGMA_TS

WHERE	PGMA_ID = @intPGMA_ID



-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl

  

RETURN

GO
