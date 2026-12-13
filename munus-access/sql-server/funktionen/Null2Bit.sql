USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Null2Bit]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Null2Bit] (@bPrüfstring int)

returns bit


AS

BEGIN

IF @bPrüfstring IS NULL
   SET @bPrüfstring = 0



RETURN @bPrüfstring

END

GO
