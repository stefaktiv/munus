USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungsschlagwort]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_Buchungsschlagwort] 
           
		@strBUS_Titel				nvarchar(250)		= NULL,
		@strBUS_Beschreibung		nvarchar(255)		= NULL,
		@bBUS_inaktuell				bit					= 0,
		@intBenutzer_ID			int		= NULL
		

AS



SET NOCOUNT ON


DECLARE @intBUS_ID int


-- Erst einmal das Buchungsschlagwort anlegen
INSERT INTO Buchungsschlagworte
					
			(	BUS_Titel,
				BUS_Beschreibung,
				BUS_inaktuell,
				BUS_Anlagedatum,
				BUS_angelegt_durch,
				BUS_Letzte_Änderung,
				BUS_geändert_durch)
     
	 	 VALUES

			(	@strBUS_Titel,
				@strBUS_Beschreibung,
				@bBUS_inaktuell,
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID, 
				CONVERT(DATE, GETDATE()), 
				@intBenutzer_ID)
				
				
				

-- Jetzt die ID holen
SET @intBUS_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intBUS_ID AS BUS_ID



RETURN @intBUS_ID







GO
