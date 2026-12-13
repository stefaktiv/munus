USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_aufrufen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Benutzer_aufrufen]

	@intVER_ID				int				= NULL,
	@intBenutzer_ID			int				= NULL,
	@strBenutzer_Klartext	nvarchar(100)	= NULL,
	@dTimestamp				nvarchar(20)	= NULL


AS

BEGIN

SELECT			LogSys_ID, LogSys_Art, LogSys_Art_Klartext, VER_Name, LogSys_Benutzer_ID,
				LogSys_Benutzer_Klartext, LogSys_Zusatztext, LogSys_Timestamp

FROM			LogSys LS

				LEFT OUTER JOIN
				Verbände G	ON	LS.LogSys_VER_ID = G.VER_ID

WHERE			(LogSys_Benutzer_ID = @intBenutzer_ID OR @intBenutzer_ID IS NULL)
			AND	(LogSys_VER_ID = @intVER_ID OR @intVER_ID IS NULL)
			AND	(LogSys_Benutzer_Klartext = @strBenutzer_Klartext OR @strBenutzer_Klartext IS NULL)
			AND	(CONVERT(date, LogSys_Timestamp) = @dTimestamp OR @dTimestamp IS NULL)


ORDER BY		LogSys_ID


END

GO
