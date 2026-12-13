USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Ressource]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Ressource] 
           
		@intFZO_ID							int				= NULL,
		@intFZ_ID							int				= NULL, 
		@intPers_ID							int				= NULL, 
		@intGmd_ID							int				= NULL, 
		@intXML_ID							int				= NULL, 
		@intRes_Sortierung					int				= 0,
		@intRes_Zielgruppe					int				= 0, 
		@strRes_Zugangscode					nvarchar(50)	= NULL, 
        @intRes_max_gesamt					int				= NULL, 
		@intRes_max_männlich				int				= NULL, 
		@intRes_max_weiblich				int				= NULL, 
		@bRes_Geschlecht_egal				bit				= 0, 
		@bRes_nur_männlich					bit				= 0,
        @bRes_nur_weiblich					bit				= 0,
		@intRes_Kategorie					int				= NULL,
		@strRes_Titel						nvarchar(250)	= NULL,
		@strRes_Beschreibung				nvarchar(255)	= NULL,
		@bRes_Buchung						bit				= 0,
		@intRes_Buchung_Betrag				int				= NULL, 
		@bRes_Onlinekomponente_sperren		bit				= 0,
        @bRes_aktuell						bit				= -1,
		@intBenutzer_ID					int	= NULL,
		@bRückgabeID						bit				= 0



AS


SET NOCOUNT ON


DECLARE @intRes_ID	int

-- Fehlerhafte Werte bereinigen
IF	@intFZ_ID = 0
	SET @intFZ_ID = NULL

IF	@intPers_ID = 0
	SET @intPers_ID = NULL

IF	@intGmd_ID = 0
	SET @intGmd_ID = NULL



INSERT INTO Ressourcen	(	FZO_ID, 
							FZ_ID, 
							Pers_ID, 
							Gmd_ID, 
							XML_ID, 
							Res_Sortierung,
							Res_Zielgruppe, 
							Res_Zugangscode,  
							Res_max_gesamt, 
							Res_max_männlich, 
							Res_max_weiblich, 
							Res_Geschlecht_egal, 
							Res_nur_männlich,
							Res_nur_weiblich, 
							Res_Kategorie, 
							Res_Titel, 
							Res_Beschreibung, 
							Res_Buchung, 
							Res_Buchung_Betrag, 
							Res_Onlinekomponente_sperren,
							Res_aktuell, 
							Res_Anlagedatum, 
							Res_angelegt_durch, 
							Res_Letzte_Änderung, 
							Res_geändert_durch
						)

VALUES					(	@intFZO_ID, 
							@intFZ_ID, 
							@intPers_ID, 
							@intGmd_ID, 
							@intXML_ID, 
							@intRes_Sortierung,
							@intRes_Zielgruppe, 
							@strRes_Zugangscode, 
							@intRes_max_gesamt, 
							@intRes_max_männlich, 
							@intRes_max_weiblich, 
							@bRes_Geschlecht_egal, 
							@bRes_nur_männlich,
							@bRes_nur_weiblich, 
							@intRes_Kategorie, 
							@strRes_Titel, 
							@strRes_Beschreibung, 
							@bRes_Buchung, 
							@intRes_Buchung_Betrag, 
							@bRes_Onlinekomponente_sperren, 
							@bRes_aktuell, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID
						)


SET  @intRes_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intRes_ID
	END

	ELSE

	BEGIN
	SELECT @intRes_ID as Res_ID
	END



RETURN @intRes_ID





GO
