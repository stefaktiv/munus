USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Beziehung_gedreht]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE function [dbo].[Beziehung_gedreht] (@intPersPers_Beziehung int)

RETURNS int

AS

BEGIN
    
DECLARE @intBeziehung_gedreht as int
 
 

IF	(@intPersPers_Beziehung BETWEEN 100 AND 199)
	BEGIN
	SET @intBeziehung_gedreht = @intPersPers_Beziehung + 100
	END

IF	(@intPersPers_Beziehung BETWEEN 200 AND 299)
	BEGIN
	SET @intBeziehung_gedreht = @intPersPers_Beziehung - 100
	END

IF	(@intPersPers_Beziehung BETWEEN 300 AND 499)
	BEGIN
	SET @intBeziehung_gedreht = @intPersPers_Beziehung
	END




RETURN @intBeziehung_gedreht  

END


GO
