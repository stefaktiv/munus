USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_Emailadressen]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Benutzer_Emailadressen]

AS

BEGIN

SET NOCOUNT ON

-- Aktive Benutzer aller angeschlossenen Datenbanken mit E-Mail-Adresse
DECLARE @SQL nvarchar(MAX) = N''

SELECT	@SQL = @SQL + CASE WHEN @SQL = N'' THEN N'' ELSE N' UNION ' END +
		N'SELECT Benutzer_Nachname, Benutzer_Vorname, Benutzer_Emailadresse, ' +
		N'CONVERT(nvarchar(100), ' + QUOTENAME(ISNULL(Mand_Bezeichnung, Mand_Datenbank), '''') + N') AS Verband ' +
		N'FROM ' + QUOTENAME(Mand_Datenbank) + N'.dbo.Benutzer WHERE Benutzer_inaktiv = 0'
FROM	[dbo].[Mandanten]
WHERE	Mand_aktiv = 1
ORDER BY Mand_ID

IF @SQL = N''
	RETURN

SET @SQL = @SQL + N' ORDER BY Benutzer_Nachname, Benutzer_Vorname'
EXEC sp_executesql @SQL

END
GO
