USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Offene_Anzahlung]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Offene_Anzahlung] (@intPersFZ_ID int)

RETURNS money

AS

BEGIN
    
DECLARE @intOffene_Anzahlung as money



SET @intOffene_Anzahlung =	(		SELECT	(CASE	WHEN FZ_Preis - ISNULL(Rabatt, 0) < FZ_Anzahlung 
													THEN FZ_Preis - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
													ELSE FZ_Anzahlung - ISNULL(Bezahlter_Betrag, 0) END)
									
									FROM	PersFZ PFZ

									INNER JOIN
									Freizeiten F ON PFZ.FZ_ID = F.FZ_ID

                    				LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
										FROM		Buchungen
										WHERE		BUA_ID IN (11, 111)
										GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

									LEFT OUTER JOIN
									(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
										FROM		Buchungen
										WHERE		BUA_ID > 150
										GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

									WHERE	PFZ.PersFZ_ID = @intPersFZ_ID)



RETURN @intOffene_Anzahlung  

END




GO
