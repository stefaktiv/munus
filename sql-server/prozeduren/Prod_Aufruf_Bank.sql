USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Bank]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Bank] 
           
	@intBank_ID			int	= 0,
	@intAufrufart		int = 0
		

AS



IF	@intAufrufart = 0
	RETURN


-- Ein einzelnes Konto aufrufen
IF	@intAufrufart = 1
	BEGIN
	SELECT *
	FROM	[Zentraldateien].[dbo].Banken
	WHERE	Bank_ID = @intBank_ID
	RETURN
	END


-- Alle Konten aufrufen
IF	@intAufrufart = 2
	BEGIN
	SELECT *
	FROM	[Zentraldateien].[dbo].Banken
	RETURN
	END




RETURN






GO
