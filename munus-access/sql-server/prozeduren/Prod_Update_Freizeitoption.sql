USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Freizeitoption]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_Freizeitoption]

	@intFZO_ID							int				= 0,
	@intFZ_ID							int				= NULL,
	@strFZO_Titel						nvarchar(255)	= NULL,
	@strFZO_Beschreibung				nvarchar(255)	= NULL,
	@intFZO_Anzahl_pro_Person			int				= NULL,
	@bFZO_Online						bit				= NULL,
	@intFZO_Anzahl_Felder_online		int				= NULL,
	@bFZO_oberste_Auswahl_als_Standard	bit				= NULL,
	@bFZO_Vorlage						bit				= NULL,
	@bFZO_aktuell						bit				= NULL,
	@intBenutzer_ID						int				= 0,
	@bRückgabeID						bit				= 1,
	@intAufrufart						int				= 1




AS  





IF 	@intFZO_ID = 0
	RETURN







-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN
	
	UPDATE dbo.Freizeitoptionen

	SET		FZ_ID								= COALESCE(@intFZ_ID, FZ_ID), 
			FZO_Titel							= COALESCE(@strFZO_Titel, FZO_Titel), 
			FZO_Beschreibung					= COALESCE(@strFZO_Beschreibung, FZO_Beschreibung), 
			FZO_Anzahl_pro_Person				= COALESCE(@intFZO_Anzahl_pro_Person, FZO_Anzahl_pro_Person), 
			FZO_Online							= COALESCE(@bFZO_Online, FZO_Online), 
			FZO_Anzahl_Felder_online			= COALESCE(@intFZO_Anzahl_Felder_online, FZO_Anzahl_Felder_online), 
			FZO_oberste_Auswahl_als_Standard	= COALESCE(@bFZO_oberste_Auswahl_als_Standard, FZO_Anzahl_Felder_online), 
			FZO_Vorlage							= COALESCE(@bFZO_Vorlage, FZO_Vorlage), 
			FZO_aktuell							= COALESCE(@bFZO_aktuell, FZO_aktuell), 
			FZO_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
			FZO_geändert_durch					= @intBenutzer_ID 

	WHERE	FZO_ID= @intFZO_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Freizeitoptionen

	SET		FZ_ID								= @intFZ_ID,  
			FZO_Titel							= @strFZO_Titel,  
			FZO_Beschreibung					= @strFZO_Beschreibung,  
			FZO_Anzahl_pro_Person				= @intFZO_Anzahl_pro_Person,  
			FZO_Online							= @bFZO_Online,  
			FZO_Anzahl_Felder_online			= @intFZO_Anzahl_Felder_online,  
			FZO_oberste_Auswahl_als_Standard	= @bFZO_oberste_Auswahl_als_Standard, 
			FZO_Vorlage							= @bFZO_Vorlage, 
			FZO_aktuell							= @bFZO_aktuell,  
			FZO_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
			FZO_geändert_durch					= @intBenutzer_ID 

	WHERE	FZO_ID= @intFZO_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END





GO
