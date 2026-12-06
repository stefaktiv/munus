USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_VER]    neu für Munus ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Legt einen neuen Verband an und gibt die neue VER_ID zurück
CREATE PROCEDURE [dbo].[Prod_Insert_VER]

    @strVER_Name				nvarchar(50),
    @intVER_Art					int				= NULL,
    @intBenutzer_ID			int	= NULL

AS

SET NOCOUNT ON

DECLARE @intVER_ID int

IF	LTRIM(RTRIM(ISNULL(@strVER_Name, ''))) = ''
	BEGIN
	SELECT 0 AS VER_ID, N'Es wurde keine Bezeichnung angegeben' AS Meldung
	RETURN
	END

INSERT INTO	dbo.Verbände	(VER_Name, VER_Art, VER_Zentralaustausch, VER_Anlagedatum, VER_angelegt_durch, VER_Letzte_Änderung, VER_geändert_durch)
VALUES						(@strVER_Name, @intVER_Art, 1, CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID)

SET @intVER_ID = SCOPE_IDENTITY()

SELECT @intVER_ID AS VER_ID, N'' AS Meldung

RETURN

GO
