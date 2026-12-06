USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Binär_zu_Dezimal]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Binär_zu_Dezimal] (@strEingabetext NVARCHAR(MAX))

RETURNS INT

AS

BEGIN

	DECLARE @intAusgabe		INT = 0
	DECLARE @i				INT = 1



WHILE	@i	< 9
		BEGIN

		IF	SUBSTRING(@strEingabetext, @i, 1) = 1
			SET @intAusgabe = @intAusgabe + POWER(2, (8 - @i))

		SET @i = @i + 1
		END



RETURN @intAusgabe

END
GO
