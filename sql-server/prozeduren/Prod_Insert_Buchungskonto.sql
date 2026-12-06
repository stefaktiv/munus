USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungskonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Buchungskonto] 
           
		@intBUK_ID					int					= 0,
		@intBK_Nummer				int					= 0,
		@strBK_Titel				nvarchar(150)		= NULL,
		@strBK_Zusatztext			nvarchar(255)		= NULL,
		@bBK_inaktuell				bit					= 0,
		@intBenutzer_ID			int		= NULL
		

AS



SET NOCOUNT ON


DECLARE @intBK_ID int


-- Erst einmal das Buchungskonto anlegen
INSERT INTO Buchungskonten
					
			(	BUK_ID,
				BK_Nummer,
				BK_Titel,
				BK_Zusatztext,
				BK_inaktuell,
				BK_Anlagedatum,
				BK_angelegt_durch,
				BK_Letzte_Änderung,
				BK_geändert_durch)
     
	 	 VALUES

			(	@intBUK_ID,
				@intBK_Nummer,
				@strBK_Titel,
				@strBK_Zusatztext,
				@bBK_inaktuell,
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID, 
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID)
				
				
				

-- Jetzt die ID holen
SET @intBK_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intBK_ID AS BK_ID



RETURN @intBK_ID





GO
