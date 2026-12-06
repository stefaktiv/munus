USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[ZeichenEntfernen]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[ZeichenEntfernen](@strEingabetext varchar(1000))

RETURNS VARCHAR(1000)

BEGIN

DECLARE @pos INT

SET @Pos = PATINDEX('%[^0-9 ]%',@strEingabetext)

WHILE	@Pos > 0
		BEGIN
		SET @strEingabetext = STUFF(@strEingabetext,@pos,1,' ')
		SET @Pos = PATINDEX('%[^0-9 ]%',@strEingabetext)
		END

SET @strEingabetext = RTRIM(@strEingabetext)
SET @strEingabetext = LTRIM(@strEingabetext)


SET @Pos = PATINDEX('%  %',@strEingabetext)

WHILE	@Pos > 0
		BEGIN
		SET @strEingabetext = STUFF(@strEingabetext,@pos,2,' ')
		SET @Pos = PATINDEX('%  %',@strEingabetext)
		END


RETURN @strEingabetext

END



GO
