USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Buchungskonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Buchungskonto]

	@intBK_ID				int				= NULL,
	@intBUK_ID				int				= NULL,
	@intBK_Nummer			int				= NULL,
	@strBK_Titel			nvarchar(150)	= NULL,
	@strBK_Zusatztext		nvarchar(255)	= NULL,
	@bBK_inaktuell			bit				= NULL,
	@intBenutzer_ID			int				= 0,
	@intAufrufart			int				= 1




AS  





--Fehler abfangen
IF 	@intBK_ID IS NULL OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Buchungskonten

	SET	BUK_ID				= COALESCE(@intBUK_ID, BUK_ID), 
		BK_Nummer			= COALESCE(@intBK_Nummer, BK_Nummer), 
		BK_Titel			= COALESCE(@strBK_Titel, BK_Titel), 
		BK_Zusatztext		= COALESCE(@strBK_Zusatztext, BK_Zusatztext), 
		BK_inaktuell		= COALESCE(@bBK_inaktuell, BK_inaktuell), 
		BK_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BK_geändert_durch	= @intBenutzer_ID 

	WHERE BK_ID= @intBK_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Buchungskonten

	SET	BUK_ID				= @intBUK_ID,
		BK_Nummer			= @intBK_Nummer,
		BK_Titel			= @strBK_Titel,
		BK_Zusatztext		= @strBK_Zusatztext,
		BK_inaktuell		= @bBK_inaktuell,
		BK_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BK_geändert_durch	= @intBenutzer_ID 

	WHERE BK_ID= @intBK_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



GO
