USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Präp_Freizeit]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Präp_Freizeit] (@intFZ_ID int)

RETURNS NVARCHAR(10)


AS

BEGIN

DECLARE @strAnrede nvarchar(10)


IF	((SELECT FZ_Titel_Geschlecht FROM Freizeiten WHERE FZ_ID = @intFZ_ID) = 'die')
	BEGIN
	SET @strAnrede = 'zur'
	RETURN @strAnrede
	END

IF	((SELECT FZ_Titel_Geschlecht FROM Freizeiten WHERE FZ_ID = @intFZ_ID) = 'der')
	BEGIN
	SET @strAnrede = 'zum'
	RETURN @strAnrede
	END

IF	((SELECT FZ_Titel_Geschlecht FROM Freizeiten WHERE FZ_ID = @intFZ_ID) = 'das')
	BEGIN
	SET @strAnrede = 'zum'
	RETURN @strAnrede
	END

IF	@strAnrede = '' OR @strAnrede IS NULL
	BEGIN
	SET @strAnrede = 'zur/zum'
	RETURN @strAnrede
	END


RETURN @strAnrede


END
GO
