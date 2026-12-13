USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Auftrag]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Auftrag] 
           
		@intVER_ID						int					= 0,
		@dAuf_Datum						datetime			= NULL,
		@strAuf_Auftraggeber			nvarchar(100)		= NULL,
		@strAuf_Titel					nvarchar(150)		= NULL,
		@strAuf_Beschreibung			nvarchar(MAX)		= NULL,
		@bAuf_erledigt					bit					= 0,
		@intAuf_Forenlink				nvarchar(255)		= NULL,
		@intAuf_Forum_ID				int					= 0,
		@intAuf_Thread_ID				int					= 0,
		@intBenutzer_ID				int		= NULL
		

AS




-- Name des Benutzers für die Zentraldatei (dort weiterhin als Text gespeichert)
DECLARE	@strBenutzername	nvarchar(100)	= dbo.Benutzer_Name(@intBenutzer_ID)
SET NOCOUNT ON


DECLARE @intAuf_ID int


-- Erst einmal die Abrechnung anlegen
INSERT INTO [Zentraldateien].[dbo].[Aufträge]
					
			(	VER_ID,
				Auf_Datum,
				Auf_Auftraggeber,
				Auf_Titel,
				Auf_Beschreibung,
				Auf_erledigt,
				Auf_Forenlink,
				Auf_Forum_ID,
				Auf_Thread_ID,
				Auf_Anlagedatum,
				Auf_angelegt_durch,
				Auf_Letzte_Änderung,
				Auf_geändert_durch)
     
	 	 VALUES

			(	@intVER_ID,
				@dAuf_Datum,
				@strAuf_Auftraggeber,
				@strAuf_Titel,
				@strAuf_Beschreibung,
				@bAuf_erledigt,
				@intAuf_Forenlink,
				@intAuf_Forum_ID,
				@intAuf_Thread_ID,
				CONVERT(DATE, GETDATE()), 
				@strBenutzername, 
				CONVERT(DATE, GETDATE()), 
				@strBenutzername)
				
				
				

-- Jetzt die ID holen
SET @intAuf_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intAuf_ID AS Abr_ID



RETURN @intAuf_ID





GO
