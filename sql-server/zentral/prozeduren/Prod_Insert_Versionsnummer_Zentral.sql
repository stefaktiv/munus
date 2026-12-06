USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Versionsnummer_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Prod_Insert_Versionsnummer_Zentral]

	@intVersion_Nr					int				= NULL,
	@strVersionsdatum				nvarchar(10)

-- Überträgt eine Versionsnummer samt Änderungstext aus der Vorlage-Datenbank
-- (Mandanten.Mand_Vorlage = 1) in alle übrigen aktiven Datenbanken.

AS

SET NOCOUNT ON

DECLARE @strVorlage		sysname
DECLARE @strDatenbank	sysname
DECLARE @strZusatz		nvarchar(4000)
DECLARE @SQL			nvarchar(MAX)

SELECT	TOP 1 @strVorlage = Mand_Datenbank
FROM	[dbo].[Mandanten]
WHERE	Mand_Vorlage = 1 AND Mand_aktiv = 1
ORDER BY Mand_ID

IF @strVorlage IS NULL
	BEGIN
	RAISERROR(N'In der Tabelle Mandanten ist keine Vorlage-Datenbank (Mand_Vorlage = 1) eingetragen.', 16, 1)
	RETURN
	END

SET @SQL = N'SELECT @Zusatz = Version_Zusatz FROM ' + QUOTENAME(@strVorlage) + N'.dbo.Version WHERE Version_Nr = @Nr'
EXEC sp_executesql @SQL, N'@Nr int, @Zusatz nvarchar(4000) OUTPUT', @Nr = @intVersion_Nr, @Zusatz = @strZusatz OUTPUT

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 AND Mand_Datenbank <> @strVorlage ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'DELETE FROM ' + QUOTENAME(@strDatenbank) + N'.dbo.Version WHERE Version_Nr = @Nr; ' +
			   N'INSERT INTO ' + QUOTENAME(@strDatenbank) + N'.dbo.Version (Version_Nr, Version_Datum, Version_Zusatz) VALUES (@Nr, @Datum, @Zusatz)'
	EXEC sp_executesql @SQL, N'@Nr int, @Datum nvarchar(10), @Zusatz nvarchar(4000)',
					   @Nr = @intVersion_Nr, @Datum = @strVersionsdatum, @Zusatz = @strZusatz
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

RETURN

GO
