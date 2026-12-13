USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_LogSys]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_LogSys]

	@intLogSys_Art					int				= 0,
	@strLogSys_Art_Klartext			nvarchar(100)	= NULL,
	@intLogSys_VER_ID				int				= 0,
	@intLogSys_Benutzer_ID			int				= 0,
	@strLogSys_Benutzer_Klartext	nvarchar(100)	= NULL,
	@strLogSys_Zusatztext			nvarchar(255)	= NULL,
	@bRückgabeID					int				= 1


AS

SET NOCOUNT ON


DECLARE	@intPersFZ_ID	int



-- Jetzt den Logeintrag erzeugen
INSERT INTO	Zentraldateien.dbo.LogSys		(	LogSys_Art, 
												LogSys_Art_Klartext, 
												LogSys_VER_ID, 
												LogSys_Benutzer_ID, 
												LogSys_Benutzer_Klartext,
												LogSys_Zusatztext
											)	 

VALUES										(	@intLogSys_Art, 
												@strLogSys_Art_Klartext, 
												@intLogSys_VER_ID, 
												@intLogSys_Benutzer_ID, 
												@strLogSys_Benutzer_Klartext,
												@strLogSys_Zusatztext
											)


SET @intPersFZ_ID = SCOPE_IDENTITY()


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersFZ_ID
	END

	ELSE

	BEGIN
	SELECT @intPersFZ_ID AS LogSys_ID
	END



RETURN



GO
