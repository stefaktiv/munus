USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Tabelle_Timestamp]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Tabelle_Timestamp]

@strVER_Quelle				nvarchar(50)	= NULL,
@str_Tabelle				nvarchar(50)	= NULL,
@strTimestamp				nvarchar(50)	= NULL

AS


DECLARE @SQL nvarchar(Max)
DECLARE	@Parameter nvarchar(4000)
DECLARE	@debug bit = 0



SELECT @SQL = '	SELECT * 
				FROM	' + QUOTENAME(@strVER_Quelle) + '.[dbo].[' + @str_Tabelle + ']

				ORDER BY ' + @strTimestamp



If @debug = 1
   Print @SQL


EXEC sp_executesql @SQL


RETURN


GO
