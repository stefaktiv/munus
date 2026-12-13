USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_LogFÜZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_LogFÜZ] 
           
		@intLogFÜZ						int					OUTPUT,
		@intPers_ID						int					= NULL,
		@intFÜZ_ID						int					= NULL,
		@intFZ_ID						int					= NULL,
        @intBenutzer_ID				int		= NULL,
		@intLogFÜZ_Art					int					= 0,
        @strLogFÜZ_Logtext				nvarchar(255)		= NULL



AS


SET NOCOUNT ON


INSERT INTO LogFÜZ (Pers_ID, FÜZ_ID, FZ_ID, LogFÜZ_Datum, LogFÜZ_Zeit, LogFÜZ_Benutzer, LogFÜZ_Art, LogFÜZ_Logtext)

VALUES (@intPers_ID, @intFÜZ_ID, @intFZ_ID, CONVERT(DATE, GETDATE()), CONVERT(time, GETDATE()), @intBenutzer_ID, @intLogFÜZ_Art, @strLogFÜZ_Logtext)



SET  @intLogFÜZ = SCOPE_IDENTITY();        



RETURN @intLogFÜZ






GO
