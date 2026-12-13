USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungsart_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Prod_Insert_Buchungsart_Zentral]

	@intBUA_ID					int				= NULL,
	@strBUA_Titel				nvarchar(50)	= NULL,
	@intBUA_Wert				int				= 0,
	@bBUA_PersFZ				bit				= 0,
	@bBUA_PersFZ_manuell		bit				= 0,
	@bBUA_PersFZ_Storno			bit				= 0,
	@intBUA_PersFZ_Zielgruppe	int				= 0,
	@bBUA_pro_PersFZ			bit				= 0,
	@bBUA_Titelübernahme		bit				= 0,
	@bBUA_FZ					bit				= 0,
	@bBUA_JUR					bit				= 0,
	@bBUA_Pers					bit				= 0,
	@bBUA_Pers_Pflicht			bit				= 0,
	@bBUA_EÜR					bit				= 0,
	@bBUA_Spendenquittung		bit				= 0,
	@bBUA_Kostenvoranschlag		bit				= 0,
	@strBenutzername			nvarchar(100)	= NULL,
	@bRückgabeID				bit				= 1

-- Legt eine Buchungsart mit derselben BUA_ID in allen aktiven Datenbanken an
-- (eine vorhandene Buchungsart mit dieser ID wird ersetzt).

AS

SET NOCOUNT ON

DECLARE @strDatenbank	sysname
DECLARE @SQL			nvarchar(MAX)
DECLARE @Parameter		nvarchar(4000) =
		N'@ID int, @Titel nvarchar(50), @Wert int, @PersFZ bit, @PersFZ_manuell bit, @PersFZ_Storno bit, @Zielgruppe int, ' +
		N'@pro_PersFZ bit, @Titelübernahme bit, @FZ bit, @JUR bit, @Pers bit, @Pers_Pflicht bit, @EÜR bit, @Spendenquittung bit, @Kostenvoranschlag bit'

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'DELETE FROM ' + QUOTENAME(@strDatenbank) + N'.dbo.Buchungsart WHERE BUA_ID = @ID; ' +
			   N'INSERT INTO ' + QUOTENAME(@strDatenbank) + N'.dbo.Buchungsart ' +
			   N'(BUA_ID, BUA_Titel, BUA_Wert, BUA_PersFZ, BUA_PersFZ_manuell, BUA_PersFZ_Storno, BUA_PersFZ_Zielgruppe, BUA_pro_PersFZ, ' +
			   N'BUA_Titelübernahme, BUA_FZ, BUA_JUR, BUA_Pers, BUA_Pers_Pflicht, BUA_EÜR, BUA_Spendenquittung, BUA_Kostenvoranschlag) ' +
			   N'VALUES (@ID, @Titel, @Wert, @PersFZ, @PersFZ_manuell, @PersFZ_Storno, @Zielgruppe, @pro_PersFZ, ' +
			   N'@Titelübernahme, @FZ, @JUR, @Pers, @Pers_Pflicht, @EÜR, @Spendenquittung, @Kostenvoranschlag)'
	EXEC sp_executesql @SQL, @Parameter,
					   @ID = @intBUA_ID, @Titel = @strBUA_Titel, @Wert = @intBUA_Wert, @PersFZ = @bBUA_PersFZ,
					   @PersFZ_manuell = @bBUA_PersFZ_manuell, @PersFZ_Storno = @bBUA_PersFZ_Storno,
					   @Zielgruppe = @intBUA_PersFZ_Zielgruppe, @pro_PersFZ = @bBUA_pro_PersFZ,
					   @Titelübernahme = @bBUA_Titelübernahme, @FZ = @bBUA_FZ, @JUR = @bBUA_JUR, @Pers = @bBUA_Pers,
					   @Pers_Pflicht = @bBUA_Pers_Pflicht, @EÜR = @bBUA_EÜR, @Spendenquittung = @bBUA_Spendenquittung,
					   @Kostenvoranschlag = @bBUA_Kostenvoranschlag
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

IF @bRückgabeID = 1
	SELECT @intBUA_ID AS BUA_ID

RETURN

GO
