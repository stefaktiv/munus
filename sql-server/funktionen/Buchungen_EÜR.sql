USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Buchungen_EÜR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Buchungen_EÜR]
	(	
	@intBUA_ID_größer				int		= NULL,
	@intBUA_ID_kleiner				int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING 

AS  
RETURN 

(


	SELECT		BU_ID, BK_ID, FZ_ID, PersFZ_ID, Pers_ID, Gmd_ID, Res_ID, Org_ID, VER_ID, 
				BU.BUA_ID, UMS_ID, BUS_ID, BU_Datum, BU_Betrag, BU_Text, BU_Belegnummer, BU_Beleg_fehlt, 
				BU_Zusatztext, BU_gesperrt, BUA_Titel
				   
	FROM		dbo.Buchungen BU

				INNER JOIN
				dbo.Buchungsart BUA			ON BU.BUA_ID = BUA.BUA_ID
		   
	WHERE		BU.BUA_ID <> 100
			AND	(BU.BUA_ID > @intBUA_ID_größer OR @intBUA_ID_größer IS NULL)
			AND	(BU.BUA_ID < @intBUA_ID_kleiner OR @intBUA_ID_kleiner IS NULL)
			AND	BUA_EÜR = 1

)
GO
