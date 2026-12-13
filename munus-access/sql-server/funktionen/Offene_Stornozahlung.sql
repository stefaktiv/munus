USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Offene_Stornozahlung]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Offene_Stornozahlung] (@intPersFZ_ID int)

RETURNS money

AS

BEGIN
    
DECLARE @intOffene_Storno as money



SET @intOffene_Storno =			(	SELECT	(ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Storno, 0))
									FROM	PersFZ PFZ

                    				LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Storno
										FROM		Buchungen
										WHERE		BUA_ID IN (13, 113)
										GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
										FROM		Buchungen
										WHERE		BUA_ID = 53
										GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

									WHERE	PFZ.PersFZ_ID = @intPersFZ_ID)



RETURN @intOffene_Storno  

END




GO
