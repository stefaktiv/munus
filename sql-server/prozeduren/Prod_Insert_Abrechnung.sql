USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Abrechnung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Abrechnung] 
           
		@intVER_ID						int					= 0,
		@intAuf_ID						int					= 0,
		@dAbr_Datum						datetime			= NULL,
		@dAbr_Uhrzeit_von				time				= NULL,
		@dAbr_Uhrzeit_bis				time				= NULL,
		@intAbr_Anzahl_Stunden			int					= 0,
		@intAbr_Anzahl_Minuten			int					= 0,
		@intAbr_Stundensatz				money				= 15,
		@bAbr_Ehrenamtspauschale		bit					= 0,
		@bAbr_Übungsleiterpauschale		bit					= 0,
		@bAbr_Kostenvoranschlag			bit					= 0,
		@strAbr_Zusatztext				nvarchar(Max)		= NULL,
		@intBenutzer_ID				int		= NULL


AS




-- Name des Benutzers für die Zentraldatei (dort weiterhin als Text gespeichert)
DECLARE	@strBenutzername	nvarchar(100)	= dbo.Benutzer_Name(@intBenutzer_ID)
SET NOCOUNT ON


DECLARE @intAbr_ID int


-- Erst einmal die Abrechnung anlegen
INSERT INTO [Zentraldateien].[dbo].Abrechnungen
					
			(	VER_ID,
				Auf_ID,
				Abr_Datum,
				Abr_Uhrzeit_von,
				Abr_Uhrzeit_bis,
				Abr_Anzahl_Stunden,
				Abr_Anzahl_Minuten,
				Abr_Stundensatz,
				Abr_Ehrenamtspauschale,
				Abr_Übungsleiterpauschale,
				Abr_Kostenvoranschlag,
				Abr_Zusatztext,
				Abr_Anlagedatum,
				Abr_angelegt_durch,
				Abr_Letzte_Änderung,
				Abr_geändert_durch)
     VALUES

			(	@intVER_ID,
				@intAuf_ID,
				@dAbr_Datum,
				@dAbr_Uhrzeit_von,
				@dAbr_Uhrzeit_bis,
				@intAbr_Anzahl_Stunden,
				@intAbr_Anzahl_Minuten,
				@intAbr_Stundensatz,
				@bAbr_Ehrenamtspauschale,
				@bAbr_Übungsleiterpauschale,
				@bAbr_Kostenvoranschlag,
				@strAbr_Zusatztext,
				CONVERT(DATE, GETDATE()), 
				@strBenutzername, 
				CONVERT(DATE, GETDATE()), 
				@strBenutzername)
				
				
				

-- Jetzt die ID holen
SET @intAbr_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intAbr_ID AS Abr_ID



RETURN @intAbr_ID





GO
