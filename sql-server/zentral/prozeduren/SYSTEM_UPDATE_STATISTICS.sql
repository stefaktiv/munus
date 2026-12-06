USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_UPDATE_STATISTICS]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[SYSTEM_UPDATE_STATISTICS]

AS

BEGIN

SET NOCOUNT ON

-- Statistiken aller Tabellen in allen aktiven Datenbanken und in der Zentraldatei aktualisieren
DECLARE @strDatenbank	sysname
DECLARE @SQL			nvarchar(MAX)

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1
	UNION
	SELECT DB_NAME()

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'EXEC ' + QUOTENAME(@strDatenbank) + N'.sys.sp_updatestats'
	EXEC sp_executesql @SQL
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

END
GO
