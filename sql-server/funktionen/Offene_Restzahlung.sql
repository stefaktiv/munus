USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Offene_Restzahlung]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Offene_Restzahlung] (@intPersFZ_ID int)

RETURNS money

AS

BEGIN
    
DECLARE @intOffene_Restzahlung as money



SET @intOffene_Restzahlung =	(	SELECT	(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0))
									FROM	PersFZ PFZ

                    				LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
										FROM		Buchungen
										WHERE		BUA_ID IN (11, 111)
										GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
										FROM		Buchungen
										WHERE		BUA_ID IN (51, 54)
										GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
										FROM		Buchungen
										WHERE		BUA_ID IN (52, 55)
										GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
										FROM		Buchungen
										WHERE		BUA_ID > 150
										GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

									WHERE	PFZ.PersFZ_ID = @intPersFZ_ID)



RETURN @intOffene_Restzahlung  

END




GO
