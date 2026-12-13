USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Freizeitoption_aus_Vorlage]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Freizeitoption_aus_Vorlage]


	@intFZO_ID						int				= NULL,
	@intFZ_ID						int				= NULL,
	@intBenutzer_ID					int				= 0,
	@bRückgabeID					bit				= 1	




AS

SET NOCOUNT ON


DECLARE	@intFZO_ID_neu			int				= 0





-- Zuerst einmal die Freizeitoption kopieren
INSERT INTO Freizeitoptionen	 ( 		FZ_ID, 
										FZO_Titel, 
										FZO_Beschreibung, 
										FZO_Anzahl_pro_Person,
										FZO_Online, 
										FZO_Anzahl_Felder_online, 
										FZO_aktuell, 
										FZO_Anlagedatum, 
										FZO_angelegt_durch, 
										FZO_Letzte_Änderung, 
										FZO_geändert_durch) 

 SELECT									@intFZ_ID,
										FZO_Titel, 
										FZO_Beschreibung, 
										FZO_Anzahl_pro_Person, 
										FZO_Online, 
										FZO_Anzahl_Felder_online, 
										FZO_aktuell, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID

FROM	Freizeitoptionen

WHERE	FZO_ID = @intFZO_ID

SET @intFZO_ID_neu = SCOPE_IDENTITY()



-- Dann noch die Auswahlmöglichkeiten kopieren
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

SELECT						@intFZO_ID_neu, 
							@intFZ_ID, 
							NULL, 
							NULL, 
							NULL, 
							Res_Sortierung,
							Res_Zielgruppe, 
							NULL, 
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
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID

FROM	Ressourcen R

WHERE	FZO_ID = @intFZO_ID






-- Jetzt noch die FZO-ID zurückgeben
SELECT @intFZO_ID_neu AS FZO_ID


RETURN
GO
