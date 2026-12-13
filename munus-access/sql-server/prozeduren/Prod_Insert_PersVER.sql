USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_PersVER] 
           
		@intVER_ID					int					= NULL,
		@intPers_ID					int					= NULL,
		@bPersVER_inaktuell			bit					= 0,
		@dPersVER_inaktuell_seit	datetime			= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 0



AS


SET NOCOUNT ON


DECLARE @intPersVER_ID	int


INSERT INTO PersVER (	VER_ID,
						Pers_ID,
						PersVER_inaktuell,
						PersVER_inaktuell_seit,
						PersVER_Anlagedatum,
						PersVER_angelegt_durch,
						PersVER_Letzte_Änderung,
						PersVER_geändert_durch)

VALUES (				@intVER_ID,
						@intPers_ID,   
						@bPersVER_inaktuell,
						@dPersVER_inaktuell_seit,
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID)


SET @intPersVER_ID = SCOPE_IDENTITY()



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersVER_ID
	END

	ELSE

	BEGIN
	SELECT @intPersVER_ID as PersVER_ID
	END



RETURN







GO
