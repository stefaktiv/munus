USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Stornokosten]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Stornokosten] (@intPersFZ_ID int)

RETURNS money

AS

BEGIN
    
DECLARE @intStornokosten as money



SET @intStornokosten =			(	SELECT	(ISNULL(Stornogebühren, 0))
									FROM	PersFZ PFZ

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
										FROM		Buchungen
										WHERE		BUA_ID = 53
										GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

									WHERE	PFZ.PersFZ_ID = @intPersFZ_ID)



RETURN @intStornokosten  

END



GO
