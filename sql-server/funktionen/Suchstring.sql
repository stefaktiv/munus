USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Suchstring]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Suchstring] (@Eingabestring NVARCHAR(150)) RETURNS NVARCHAR(150) WITH SCHEMABINDING

AS

BEGIN

DECLARE @strRückgabewert NVARCHAR(150);


IF	LEN(ISNULL(@Eingabestring,'')) = 0
	RETURN NULL


SET @strRückgabewert = REPLACE(@Eingabestring,'*','%')

RETURN @strRückgabewert

END




GO
