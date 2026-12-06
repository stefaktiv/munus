USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[AlterInJahren]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[AlterInJahren] (@dZeitpunkt date, @dGeburtsdatum date)

returns int


AS

BEGIN

DECLARE @intAlterInJahren int



SET @intAlterInJahren = DATEDIFF(YY, @dGeburtsdatum, @dZeitpunkt) - CASE WHEN (MONTH(@dGeburtsdatum) = MONTH(@dZeitpunkt) AND DAY(@dGeburtsdatum) > DAY(@dZeitpunkt) OR MONTH(@dGeburtsdatum) > MONTH(@dZeitpunkt)) THEN 1 ELSE 0 END


RETURN @intAlterInJahren


END
GO
