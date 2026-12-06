USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Neue_Datensätze_anzeigen]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Neue_Datensätze_anzeigen]

@dStartdatum	datetime	= NULL

-- Anzahl der seit @dStartdatum geänderten Datensätze je Tabelle, eine Zeile je aktiver Datenbank

AS

BEGIN

SET NOCOUNT ON

IF	@dStartdatum IS NULL
	SET @dStartdatum = GETDATE()-1

DECLARE @strDB			nvarchar(260)
DECLARE @strBezeichnung	nvarchar(100)
DECLARE @SQL			nvarchar(MAX) = N''

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT QUOTENAME(Mand_Datenbank), ISNULL(Mand_Bezeichnung, Mand_Datenbank) FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDB, @strBezeichnung
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = @SQL + CASE WHEN @SQL = N'' THEN N'' ELSE N' UNION ALL ' END +
		N'SELECT CONVERT(nvarchar(100), ' + QUOTENAME(@strBezeichnung, '''') + N') AS Verband, ' +
		CONCAT_WS(CONVERT(nvarchar(MAX), N', '),
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Adressen] WHERE Adr_Letzte_Änderung >= @Start) AS Adressen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Benutzer] WHERE Benutzer_Letzte_Änderung >= @Start) AS Benutzer',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Jugendringe] WHERE JUR_Letzte_Änderung >= @Start) AS Jugendringe',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Buchungen] WHERE BU_Letzte_Änderung >= @Start) AS Buchungen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Emailadressen] WHERE Email_Letzte_Änderung >= @Start) AS Emailadressen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Freizeiten] WHERE FZ_Letzte_Änderung >= @Start) AS Freizeiten',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Freizeitoptionen] WHERE FZO_Letzte_Änderung >= @Start) AS Freizeitoptionen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Führungszeugnisse] WHERE FÜZ_Letzte_Änderung >= @Start) AS Führungszeugnisse',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Gemeinden] WHERE Gmd_Letzte_Änderung >= @Start) AS Gemeinden',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[GmdJUR] WHERE GmdJUR_Letzte_Änderung >= @Start) AS GmdJUR',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Konten] WHERE Kto_Letzte_Änderung >= @Start) AS Konten',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[LogFüz] WHERE LogFüz_Datum >= @Start) AS LogFüz',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[LogPersFZ] WHERE LogPersFZ_Datum >= @Start) AS LogPersFZ',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Newsletter] WHERE NL_Letzte_Änderung >= @Start) AS Newsletter',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[NLA_XML] WHERE NLA_Anlagedatum >= @Start) AS NLA_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[NLS_XML] WHERE NLS_Datum >= @Start) AS NLS_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersAdr] WHERE PersAdr_Letzte_Änderung >= @Start) AS PersAdr',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersJUR] WHERE PersJUR_Letzte_Änderung >= @Start) AS PersJUR',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersEmail] WHERE PersEmail_Letzte_Änderung >= @Start) AS PersEmail',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersFZ] WHERE PersFZ_Letzte_Änderung >= @Start) AS PersFZ',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersFZRes] WHERE PersFZRes_Letzte_Änderung >= @Start) AS PersFZRes',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersVER] WHERE PersVER_Letzte_Änderung >= @Start) AS PersVER',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersGmd] WHERE PersGmd_Letzte_Änderung >= @Start) AS PersGmd',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersGmd_XML] WHERE GM_importiert_am >= @Start) AS PersGmd_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersKto] WHERE PersKto_Letzte_Änderung >= @Start) AS PersKto',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Personen] WHERE Pers_Letzte_Änderung >= @Start) AS Personen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersTel] WHERE PersTel_Letzte_Änderung >= @Start) AS PersTel',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Ressourcen] WHERE Res_Letzte_Änderung >= @Start) AS Ressourcen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Rufnummern] WHERE Tel_Letzte_Änderung >= @Start) AS Rufnummern',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[TLA_XML] WHERE TLA_Datum >= @Start) AS TLA_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Umsätze] WHERE Ums_Letzte_Änderung >= @Start) AS Umsätze',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[XML] WHERE XML_Letzte_Änderung >= @Start) AS [XML]')
	FETCH NEXT FROM curMandanten INTO @strDB, @strBezeichnung
	END
CLOSE curMandanten
DEALLOCATE curMandanten

IF @SQL <> N''
	EXEC sp_executesql @SQL, N'@Start datetime', @Start = @dStartdatum

END
GO
