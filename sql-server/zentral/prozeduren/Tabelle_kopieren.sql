USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Tabelle_kopieren]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Tabelle_kopieren]

@strDB_Quelle			nvarchar(50) = NULL,
@strTabelle_Quelle		nvarchar(50) = NULL,
@strDB_Ziel				nvarchar(50) = NULL,
@strTabelle_Ziel		nvarchar(50) = NULL

AS

BEGIN

IF		@strDB_Quelle		IS NULL
	OR	@strTabelle_Quelle	IS NULL
	OR	@strDB_Ziel			IS NULL
	OR	@strTabelle_Ziel	IS NULL
	BEGIN
	SELECT 'Fehler - Eingabewert ist Null' as Fehler
	RETURN
	END



DECLARE @SQL nvarchar(Max),
        @Parameter nvarchar(4000),
		@debug bit = 0



SELECT @SQL = '	SELECT * INTO [' + @strDB_Ziel + '].dbo.' +  @strTabelle_Ziel + '
				FROM [' + @strDB_Quelle + '].dbo.' + @strTabelle_Quelle



If @debug = 1
   Print @SQL



EXEC sp_executesql @SQL



END
GO
