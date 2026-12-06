USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_LogBU]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_LogBU]

	@intBU_ID				int				= 0,
	@intLogBU_Art			int				= 0,
	@strLogBU_Aktion		nvarchar(255)	= NULL,
	@strLogBU_Hinweis		nvarchar(255)	= NULL,
	@intBenutzer_ID			int				= 0,
	@bRückgabeID			bit				= 1	


AS

SET NOCOUNT ON


DECLARE	@intVER_ID				int				= 0
DECLARE @intLogBU_ID			int


-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@intVER_ID			=	VER_ID
	FROM	Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END



-- Jetzt den Logeintrag erzeugen
INSERT INTO	LogBU		(	BU_ID, 
							LogBU_Art, 
							LogBU_Aktion, 
							LogBU_Hinweis, 
							LogBU_Auswirkung_EÜR,
							LogBU_Datum,
							LogBU_Zeit,
							LogBU_Benutzer_ID, 
							LogBU_Benutzer, 
							LogBU_VER_ID
						) 

VALUES					(	@intBU_ID, 
							@intLogBU_Art, 
							@strLogBU_Aktion, 
							@strLogBU_Hinweis, 
							[dbo].[Buchungsrelevanz](@intBU_ID),
							CONVERT(DATE, GETDATE()), 
							CONVERT(TIME, GETDATE()), 
							@intBenutzer_ID,
							@intBenutzer_ID, 
							@intVER_ID)


SET @intLogBU_ID = SCOPE_IDENTITY()


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intLogBU_ID
	END

	ELSE

	BEGIN
	SELECT @intLogBU_ID AS LogBU_ID
	END



RETURN



GO
