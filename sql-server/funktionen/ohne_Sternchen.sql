USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[ohne_Sternchen]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[ohne_Sternchen] (@Eingabestring varchar(150))  returns varchar(150)


AS  

BEGIN

Declare @strRückgabewert varchar(150);

SET @strRückgabewert = @Eingabestring
SET @strRückgabewert = REPLACE(@strRückgabewert,'*','')
SET @strRückgabewert = REPLACE(@strRückgabewert,'%','')


RETURN @strRückgabewert

END





GO
