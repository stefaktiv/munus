USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Freizeitoption]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Freizeitoption]


	@intFZ_ID						int				= NULL,
	@strFZO_Titel					nvarchar(255)	= NULL,
	@strFZO_Beschreibung			nvarchar(255)	= NULL,
	@intFZO_Anzahl_pro_Person		int				= NULL,
	@bFZO_Online					bit				= NULL,
	@intFZO_Anzahl_Felder_online	int				= NULL,
	@bFZO_aktuell					bit				= NULL,
	@intBenutzer_ID					int				= 0,
	@bRückgabeID					bit				= 1	




AS

SET NOCOUNT ON

DECLARE @intFZO_ID				int






-- Jetzt die Freizeitoption erstellen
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

 VALUES							(		@intFZ_ID, 
										@strFZO_Titel, 
										@strFZO_Beschreibung, 
										@intFZO_Anzahl_pro_Person, 
										@bFZO_Online, 
										@intFZO_Anzahl_Felder_online, 
										@bFZO_aktuell, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID)


SET @intFZO_ID = SCOPE_IDENTITY()


SELECT @intFZO_ID AS FZO_ID


RETURN
GO
