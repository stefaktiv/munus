USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Newsletter] 
           
		@intVER_ID					int					= 0,
		@strNL_Titel				nvarchar(250)		= NULL,
		@strNL_Beschreibung			nvarchar(255)		= NULL,
		@bNL_aktuell				bit					= 1,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1
		

AS


SET NOCOUNT ON

DECLARE @intNL_ID	int	

-- Fehler abfangen
IF	@intVER_ID = 0
	RETURN



INSERT INTO Newsletter (	VER_ID, 
							NL_Titel, 
							NL_Beschreibung, 
							NL_aktuell, 
							NL_Anlagedatum, 
							NL_angelegt_durch, 
							NL_Letzte_Änderung,
							NL_geändert_durch)

VALUES (					@intVER_ID, 
							@strNL_Titel, 
							@strNL_Beschreibung, 
							@bNL_aktuell, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID)


SET  @intNL_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intNL_ID
	END

	ELSE

	BEGIN
	SELECT @intNL_ID AS NL_ID
	RETURN
	END




RETURN @intNL_ID






GO
