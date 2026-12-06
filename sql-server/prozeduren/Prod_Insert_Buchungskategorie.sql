USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungskategorie]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Buchungskategorie] 
           
		@intBUK_Nummer				int					= 0,
		@strBUK_Titel				nvarchar(150)		= NULL,
		@strBUK_Zusatztext			nvarchar(255)		= NULL,
		@bBUK_inaktuell				bit					= 0,
		@intBenutzer_ID			int		= NULL
		

AS



SET NOCOUNT ON


DECLARE @intBUK_ID int


-- Erst einmal die Buchungsunterkategorie anlegen
INSERT INTO Buchungskategorien
					
			(	BUK_Nummer,
				BUK_Titel,
				BUK_Zusatztext,
				BUK_inaktuell,
				BUK_Anlagedatum,
				BUK_angelegt_durch,
				BUK_Letzte_Änderung,
				BUK_geändert_durch)
     
	 	 VALUES

			(	@intBUK_Nummer,
				@strBUK_Titel,
				@strBUK_Zusatztext,
				@bBUK_inaktuell,
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID, 
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID)
				
				
				

-- Jetzt die ID holen
SET @intBUK_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intBUK_ID AS BUK_ID



RETURN @intBUK_ID





GO
