USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Ressource]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Ressource] 

           
		@intRes_ID						int				= 0,
		@intFZO_ID						int				= NULL,
		@intFZ_ID						int				= NULL,  
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intXML_ID 						int				= NULL,
		@intRes_Zielgruppe				int				= NULL, 
		@strRes_Zugangscode  			nvarchar(50)	= NULL,
		@intRes_max_gesamt				int				= NULL,  
		@intRes_max_männlich			int				= NULL,
		@intRes_max_weiblich			int				= NULL,
		@bRes_Geschlecht_egal			bit				= NULL,
		@bRes_nur_männlich				bit				= NULL,
		@bRes_nur_weiblich				bit				= NULL,
		@intRes_Kategorie  				int				= NULL,
		@strRes_Titel					nvarchar(250)	= NULL,
		@strRes_Beschreibung  			nvarchar(255)	= NULL,
		@bRes_Buchung					bit				= NULL,
		@intRes_Buchung_Betrag			money			= NULL, 
		@bRes_Onlinekomponente_sperren	bit				= NULL,
		@bRes_aktuell					bit				= NULL,
		@intBenutzer_ID  				int	= NULL,
		@intAufrufart					int				= 1



AS  



DECLARE @strRückmeldung		varchar(250)



--Fehler abfangen
If @intRes_ID = 0 OR @intBenutzer_ID IS NULL
   RETURN

IF	@intFZO_ID = 0
	SET @intFZO_ID = NULL





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Ressourcen

	SET		FZO_ID							= COALESCE(@intFZO_ID, FZO_ID),
			FZ_ID							= COALESCE(@intFZ_ID, FZ_ID),
			Pers_ID							= COALESCE(@intPers_ID, Pers_ID),
			Gmd_ID							= COALESCE(@intGmd_ID, Gmd_ID),
			XML_ID							= COALESCE(@intXML_ID, XML_ID),
			Res_Zielgruppe					= COALESCE(@intRes_Zielgruppe, Res_Zielgruppe),
			Res_Zugangscode					= COALESCE(@strRes_Zugangscode, Res_Zugangscode),
			Res_max_gesamt					= COALESCE(@intRes_max_gesamt, Res_max_gesamt),
			Res_max_männlich				= COALESCE(@intRes_max_männlich, Res_max_männlich),
			Res_max_weiblich				= COALESCE(@intRes_max_weiblich, Res_max_weiblich),
			Res_Geschlecht_egal				= COALESCE(@bRes_Geschlecht_egal, Res_Geschlecht_egal),
			Res_nur_männlich				= COALESCE(@bRes_nur_männlich, Res_nur_männlich),
			Res_nur_weiblich				= COALESCE(@bRes_nur_weiblich, Res_nur_weiblich),
			Res_Kategorie					= COALESCE(@intRes_Kategorie, Res_Kategorie),
			Res_Titel						= COALESCE(@strRes_Titel, Res_Titel),
			Res_Beschreibung				= COALESCE(@strRes_Beschreibung, Res_Beschreibung),
			Res_Buchung						= COALESCE(@bRes_Buchung, Res_Buchung),
			Res_Buchung_Betrag				= COALESCE(@intRes_Buchung_Betrag, Res_Buchung_Betrag),
			Res_Onlinekomponente_sperren	= COALESCE(@bRes_Onlinekomponente_sperren, Res_Onlinekomponente_sperren),
			Res_aktuell						= COALESCE(@bRes_aktuell, Res_aktuell),
			Res_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
			Res_geändert_durch				= @intBenutzer_ID
			
	WHERE Res_ID = @intRes_ID
	
	SELECT @@ROWCOUNT AS Geänderte_Zeilen

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Ressourcen

	SET		FZO_ID							= @intFZO_ID, 
			FZ_ID							= @intFZ_ID, 
			Pers_ID							= @intPers_ID, 
			Gmd_ID							= @intGmd_ID, 
			XML_ID							= @intXML_ID, 
			Res_Zielgruppe					= @intRes_Zielgruppe, 
			Res_Zugangscode					= @strRes_Zugangscode, 
			Res_max_gesamt					= @intRes_max_gesamt, 
			Res_max_männlich				= @intRes_max_männlich, 
			Res_max_weiblich				= @intRes_max_weiblich, 
			Res_Geschlecht_egal				= @bRes_Geschlecht_egal, 
			Res_nur_männlich				= @bRes_nur_männlich, 
			Res_nur_weiblich				= @bRes_nur_weiblich, 
			Res_Kategorie					= @intRes_Kategorie, 
			Res_Titel						= @strRes_Titel, 
			Res_Beschreibung				= @strRes_Beschreibung, 
			Res_Buchung						= @bRes_Buchung, 
			Res_Buchung_Betrag				= @intRes_Buchung_Betrag, 
			Res_Onlinekomponente_sperren	= @bRes_Onlinekomponente_sperren, 
			Res_aktuell						= @bRes_aktuell, 
			Res_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
			Res_geändert_durch				= @intBenutzer_ID
			
	WHERE Res_ID = @intRes_ID
	
	SELECT @@ROWCOUNT AS Geänderte_Zeilen

	RETURN

	END


-- Es soll nur der Wert zur Person geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 3

	BEGIN

	UPDATE dbo.Ressourcen

	SET		Pers_ID							= @intPers_ID,
			Res_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
			Res_geändert_durch				= @intBenutzer_ID
			
	WHERE Res_ID = @intRes_ID
	
	SELECT @@ROWCOUNT AS Geänderte_Zeilen

	RETURN

	END


RETURN


GO
