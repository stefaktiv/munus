USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_LogPersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_LogPersFZ] 
           
		@intPersFZ_ID					int					= NULL,
		@strLogPersFZ_Aktion			nvarchar(255)		= NULL,
		@intLogPersFZ_Art				int					= 0,
		@strLogPersFZ_Hinweis			nvarchar(1000)		= NULL,
		@intBenutzer_ID					int					= 0,
		@bRückgabeID					bit					= 1



AS

DECLARE @intLogPersFZ_ID		int

SET NOCOUNT ON





INSERT INTO	LogPersFZ	(	PersFZ_ID, 
							LogPersFZ_Aktion, 
							LogPersFZ_Art, 
							LogPersFZ_Hinweis, 
							LogPersFZ_Datum, 
							LogPersFZ_Zeit, 
							LogPersFZ_Benutzer)

VALUES					(	@intPersFZ_ID, 
							@strLogPersFZ_Aktion, 
							@intLogPersFZ_Art, 
							@strLogPersFZ_Hinweis, 
							CONVERT(DATE, GETDATE()), 
							CONVERT(time, GETDATE()), 
							@intBenutzer_ID)



SET @intLogPersFZ_ID = SCOPE_IDENTITY() 



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intLogPersFZ_ID
	END

	ELSE

	BEGIN
	SELECT @intLogPersFZ_ID AS LogPersFZ_ID
	END



RETURN @intLogPersFZ_ID







GO
