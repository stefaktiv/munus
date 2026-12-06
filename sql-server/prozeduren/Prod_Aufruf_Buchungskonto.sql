USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungskonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungskonto] 
           
@intBK_ID			int,
@intAufrufart		int = 1
		

AS


IF	@intAufrufart = 1
	BEGIN
	SELECT	*
	FROM	Buchungskonten
	WHERE	BK_ID = @intBK_ID
	END


IF	@intAufrufart = 2
	BEGIN
	SELECT	1 AS Treffer, (CONVERT(NVARCHAR, BUK_Nummer)  + ' ' + CONVERT(NVARCHAR, BK_Nummer) + ' ' + BK_Titel) AS BK_Titel
	FROM	Buchungskonten BK
			INNER JOIN
			Buchungskategorien BUK ON BK.BUK_ID = BUK.BUK_ID
	WHERE	BK_ID = @intBK_ID
	END


RETURN





GO
