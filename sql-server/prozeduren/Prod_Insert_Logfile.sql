USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Logfile]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_Logfile] 
           
		@intPers_ID						int					= NULL,
		@intFZ_ID						int					= NULL,
		@intPersFZ_ID					int					= NULL,
		@intBU_ID						int					= NULL,
		@intFÜZ_ID						int					= NULL,
		@intVER_ID						int					= NULL,
		@intBenutzer_ID					int					= NULL,
		@intLog_Art						int					= 0,
		@strLog_Art_Klartext			nvarchar(100)		= NULL,
		@bLog_Wert_1					bit					= 0,
		@intLog_Wert_2					int					= NULL,
		@intLog_Wert_3					int					= NULL,
		@strLog_Logtext					nvarchar(255)		= NULL,
		@bRückgabeID					bit					= 1



AS  


DECLARE @intLog_ID			int





INSERT INTO	dbo.Logfile		(	Pers_ID, 
								FZ_ID,
								PersFZ_ID,
								BU_ID,
								FÜZ_ID,
								VER_ID,
								Benutzer_ID,
								Log_Art, 
								Log_Art_Klartext, 
								Log_Wert_1,
								Log_Wert_2,
								Log_Wert_3,
								Log_Logtext, 
								Log_Datum, 
								Log_Zeit, 
								Log_Benutzer
							)

VALUES						(	@intPers_ID, 
								@intFZ_ID, 
								@intPersFZ_ID, 
								@intBU_ID, 
								@intFÜZ_ID, 
								@intVER_ID, 
								@intBenutzer_ID, 
								@intLog_Art, 
								@strLog_Art_Klartext, 
								@bLog_Wert_1,
								@intLog_Wert_2,
								@intLog_Wert_3,
								@strLog_Logtext, 
								CONVERT(DATE, GETDATE()), 
								CONVERT(time, GETDATE()), 
								@intBenutzer_ID
							)


SET @intLog_ID = SCOPE_IDENTITY() 



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intLog_ID
	END

	ELSE

	BEGIN
	SELECT @intLog_ID AS Log_ID
	RETURN
	END




GO
