USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Textersetzer]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Textersetzer](@strEingabetext varchar(8000), @strGesuchterText varchar(12), @returnItem int)

RETURNS varchar(8000)

AS
BEGIN

DECLARE @id int
DECLARE @idx int
DECLARE @slice varchar(8000)
DECLARE @returnslice varchar(8000)

set @id = 0
set @idx = 1
set @returnslice = null

WHILE	@idx!= 0
		BEGIN
		SET @id = @id + '1'
		SET @idx = charindex(@strGesuchterText,@strEingabetext)
		
		IF	@idx!=0
			SET @slice = left(@strEingabetext,@idx - 1)
			ELSE
			SET @slice = @strEingabetext

		IF @id = @returnItem set @returnslice = @slice

		SET @strEingabetext = SUBSTRING(right(@strEingabetext,len(@strEingabetext) - @idx),len(@strGesuchterText) + 1, len(@strEingabetext))

		IF len(@strEingabetext) = 0 break
		END

RETURN @returnslice

END
GO
