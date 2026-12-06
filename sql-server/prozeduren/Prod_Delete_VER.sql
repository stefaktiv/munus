USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_VER]    neu für Munus ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Löscht einen Verband, wenn er nirgends mehr verwendet wird. Die eigenen Adressen,
-- E-Mail-Adressen, Rufnummern und Konten des Verbands werden mitgelöscht (nur die
-- Verknüpfungen). Rückgabe: 1 = gelöscht, 0 = nicht gelöscht (mit Begründung).
CREATE PROCEDURE [dbo].[Prod_Delete_VER]

    @intVER_ID			int

AS

SET NOCOUNT ON

DECLARE @strGrund nvarchar(500) = N''

IF EXISTS (SELECT 1 FROM dbo.PersVER WHERE VER_ID = @intVER_ID)				SET @strGrund = @strGrund + N', Personen'
IF EXISTS (SELECT 1 FROM dbo.Benutzer WHERE VER_ID = @intVER_ID)				SET @strGrund = @strGrund + N', Benutzer'
IF EXISTS (SELECT 1 FROM dbo.Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)	SET @strGrund = @strGrund + N', Datenbankeinstellungen'
IF EXISTS (SELECT 1 FROM dbo.Freizeiten WHERE VER_ID = @intVER_ID)				SET @strGrund = @strGrund + N', Freizeiten'
IF EXISTS (SELECT 1 FROM dbo.FZVER WHERE VER_ID = @intVER_ID)					SET @strGrund = @strGrund + N', weitere Veranstalter von Freizeiten'
IF EXISTS (SELECT 1 FROM dbo.Buchungen WHERE VER_ID = @intVER_ID)				SET @strGrund = @strGrund + N', Buchungen'
IF EXISTS (SELECT 1 FROM dbo.Dokumentenspeicher WHERE VER_ID = @intVER_ID)		SET @strGrund = @strGrund + N', Dokumente'
IF EXISTS (SELECT 1 FROM dbo.Führungszeugnisse WHERE VER_ID = @intVER_ID)		SET @strGrund = @strGrund + N', Führungszeugnisse'
IF EXISTS (SELECT 1 FROM dbo.Qualifikationen WHERE VER_ID = @intVER_ID)			SET @strGrund = @strGrund + N', Qualifikationen'
IF EXISTS (SELECT 1 FROM dbo.KalVerknüpfung WHERE VER_ID = @intVER_ID)			SET @strGrund = @strGrund + N', Kalendereinträge'
IF EXISTS (SELECT 1 FROM dbo.Newsletter WHERE VER_ID = @intVER_ID)				SET @strGrund = @strGrund + N', Newsletter'

IF	@strGrund <> N''
	BEGIN
	SELECT 0 AS Treffer, N'Der Verband wird noch verwendet: ' + STUFF(@strGrund, 1, 2, N'') AS Meldung
	RETURN
	END

BEGIN TRANSACTION

DELETE FROM dbo.PersAdr		WHERE VER_ID = @intVER_ID
DELETE FROM dbo.PersEmail	WHERE VER_ID = @intVER_ID
DELETE FROM dbo.PersTel		WHERE VER_ID = @intVER_ID
DELETE FROM dbo.PersKto		WHERE VER_ID = @intVER_ID
DELETE FROM dbo.Verbände	WHERE VER_ID = @intVER_ID

COMMIT TRANSACTION

SELECT 1 AS Treffer, N'' AS Meldung

RETURN

GO
