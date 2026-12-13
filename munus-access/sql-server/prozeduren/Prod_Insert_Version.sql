USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Version]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Version] 
           
		@intVersion_Nr						int				= 0, 
		@dVersion_Datum						datetime		= NULL, 
		@strVersion_Zusatz					nvarchar(4000)	= NULL,
		@intBenutzer_ID					int	= NULL,
		@bRückgabeID						bit				= 0



AS


SET NOCOUNT ON


DECLARE @intVersion_ID	int


-- Zuerst einmal muss ein ggf. zuvor eingetragener Text mit gleicher Versionsnummer gelöscht werden
DELETE FROM dbo.Version WHERE Version_NR = @intVersion_Nr


-- Dann kann der Eintrag mit dem neuen Text zur Versionsnummer hinzugefügt werden
INSERT INTO Version (Version_Nr, Version_Datum, Version_Zusatz)

VALUES (@intVersion_Nr, @dVersion_Datum, @strVersion_Zusatz)


SET  @intVersion_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intVersion_ID
	END

	ELSE

	BEGIN
	SELECT @intVersion_ID as Version_ID
	END



RETURN @intVersion_ID





GO
