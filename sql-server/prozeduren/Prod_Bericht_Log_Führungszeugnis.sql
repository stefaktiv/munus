USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Log_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Bericht_Log_Führungszeugnis] 


@intPers_ID				int
		

AS


SELECT		LogFÜZ_ID, Pers_ID, FÜZ_ID, FZ_ID, LogFÜZ_Datum, LogFÜZ_Zeit, dbo.Benutzer_Name(LogFÜZ_Benutzer) AS LogFÜZ_Benutzer,
			LogFÜZ_Art, LogFÜZ_Logtext

FROM		LogFÜZ

WHERE		dbo.LogFÜZ.Pers_ID = @intPers_ID

RETURN






GO
