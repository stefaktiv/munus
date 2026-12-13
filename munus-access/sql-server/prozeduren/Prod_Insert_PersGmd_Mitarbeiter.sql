USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_PersGmd_Mitarbeiter] 
           
		@intPersGmd_ID				int				= NULL,
		@intPGMA_Art				int				= 10,
		@intPGMA_Funktion			int				= 0,
		@strPGMA_Funktion_Freitext	nvarchar(50)	= NULL,
		@dPGMA_Beginn				date			= NULL,
		@dPGMA_Ende					date			= NULL,
		@bPGMA_inaktuell			bit				= 0,
		@intBenutzer_ID				int				= 0,
		@bRückgabeID				bit				= 1




AS  

	DECLARE	@intPGMA_ID				int
	DECLARE @strPGMA_TS				datetime2(7)




IF 	@intBenutzer_ID = 0
	RETURN


SET	@strPGMA_TS = sysdatetime()




INSERT INTO dbo.PersGmd_Mitarbeiter (	PersGmd_ID, 
										PGMA_Art, 
										PGMA_Funktion, 
										PGMA_Funktion_Freitext, 
										PGMA_Beginn, 
										PGMA_Ende, 
										PGMA_inaktuell,
										PGMA_Anlagedatum, 
										PGMA_angelegt_durch,
										PGMA_Letzte_Änderung,
										PGMA_geändert_durch,
										PGMA_TS

									)
						                          
VALUES								(	@intPersGmd_ID,
										@intPGMA_Art, 
										@intPGMA_Funktion, 
										@strPGMA_Funktion_Freitext, 
										@dPGMA_Beginn, 
										@dPGMA_Ende,
										@bPGMA_inaktuell,
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID,
										@strPGMA_TS
									)




SET  @intPGMA_ID = SCOPE_IDENTITY();        

IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPGMA_ID
	END

	ELSE

	BEGIN
	SELECT @intPGMA_ID AS PGMA_ID
	RETURN
	END



RETURN
GO
