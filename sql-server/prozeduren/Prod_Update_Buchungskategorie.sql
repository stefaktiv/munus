USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Buchungskategorie]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Buchungskategorie]

	@intBUK_ID				int				= 0,
	@intBUK_Nummer			int				= NULL,
	@strBUK_Titel			nvarchar(150)	= NULL,
	@strBUK_Zusatztext		nvarchar(255)	= NULL,
	@bBUK_Freizeiten		bit				= NULL,
	@bBUK_inaktuell			bit				= NULL,
	@intBenutzer_ID			int				= 0,
	@intAufrufart			int				= 1




AS  





--Fehler abfangen
IF 	@intBUK_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Buchungskategorien

	SET	BUK_Nummer			= COALESCE(@intBUK_Nummer, BUK_Nummer), 
		BUK_Titel			= COALESCE(@strBUK_Titel, BUK_Titel), 
		BUK_Zusatztext		= COALESCE(@strBUK_Zusatztext, BUK_Zusatztext), 
		BUK_Freizeiten		= COALESCE(@bBUK_Freizeiten, BUK_Freizeiten), 
		BUK_inaktuell		= COALESCE(@bBUK_inaktuell, BUK_inaktuell), 
		BUK_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BUK_geändert_durch	= @intBenutzer_ID 

	WHERE BUK_ID= @intBUK_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Buchungskategorien

	SET	BUK_Nummer			= @intBUK_Nummer,
		BUK_Titel			= @strBUK_Titel,
		BUK_Zusatztext		= @strBUK_Zusatztext,
		BUK_Freizeiten		= @bBUK_Freizeiten,
		BUK_inaktuell		= @bBUK_inaktuell,
		BUK_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BUK_geändert_durch	= @intBenutzer_ID 

	WHERE BUK_ID= @intBUK_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



GO
