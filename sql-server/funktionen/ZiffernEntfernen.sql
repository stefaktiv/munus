USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[ZiffernEntfernen]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[ZiffernEntfernen](@strEingabetext varchar(1000))

RETURNS VARCHAR(1000)

BEGIN

DECLARE @pos INT


SET @strEingabetext = REPLACE(@strEingabetext, 'Anmeldung', '')
SET @strEingabetext = REPLACE(@strEingabetext, 'Teilnehmer', '')
SET @strEingabetext = REPLACE(@strEingabetext, 'Freizeit', '')
SET @strEingabetext = REPLACE(@strEingabetext, '/', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, ':', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, ' Nr. ', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, ' ID ', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, ' FZ ', ' ')



SET @Pos = PATINDEX('%[^A-Z ]%',@strEingabetext)

WHILE	@Pos > 0
		BEGIN
		SET @strEingabetext = STUFF(@strEingabetext,@pos,1,' ')
		SET @Pos = PATINDEX('%[^A-Z ]%',@strEingabetext)
		END


SET @strEingabetext = REPLACE(@strEingabetext, ' Nr. ', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, ' ID ', ' ')
SET @strEingabetext = REPLACE(@strEingabetext, 'FZ ', ' ')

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
