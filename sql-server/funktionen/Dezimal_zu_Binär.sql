USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Dezimal_zu_Binär]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Dezimal_zu_Binär] (@intEingabe AS BIGINT)

RETURNS VARCHAR(255)

AS

BEGIN

DECLARE @strAusgabe AS VARCHAR(255) = ''


WHILE	@intEingabe > 0 
		
		BEGIN

		SET @strAusgabe = @strAusgabe + CAST((@intEingabe % 2) AS VARCHAR)
		SET @intEingabe = @intEingabe / 2

	END


RETURN REVERSE(@strAusgabe)


END
GO
