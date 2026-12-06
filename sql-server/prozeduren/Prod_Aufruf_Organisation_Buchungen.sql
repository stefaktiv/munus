USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Organisation_Buchungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Organisation_Buchungen]
           
@intAufrufart		int				= 1,
@intOrg_ID			int,
@dBeginn			datetime		= NULL,
@dEnde				datetime		= NULL

		

AS


IF	@intAufrufart = 1
	BEGIN

	SELECT		BU_ID, BU.BUA_ID, 0 AS PersFZ_ID, BU_Datum, BU_Betrag, BU_Text, (CASE WHEN BUA_Spendenquittung = 1 THEN 4 ELSE 5 END) AS Art
				
	FROM		Buchungen BU
								
				INNER JOIN
				Buchungsart BUA		ON BU.BUA_ID = BUA.BUA_ID

	WHERE		Org_ID = @intOrg_ID
			AND BUA_Kostenvoranschlag = 0
			AND	BU_Datum >= @dBeginn
			AND BU_Datum <= @dEnde

	END





RETURN






GO
