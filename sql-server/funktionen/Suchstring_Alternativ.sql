USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Suchstring_Alternativ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Suchstring_Alternativ] (@Eingabestring NVARCHAR(150)) RETURNS NVARCHAR(150) WITH SCHEMABINDING

AS

BEGIN

DECLARE @strRückgabewert nvarchar(150);


SET @strRückgabewert = '%' + REPLACE(@Eingabestring,'*','%') + '%'


RETURN @strRückgabewert

END




GO
