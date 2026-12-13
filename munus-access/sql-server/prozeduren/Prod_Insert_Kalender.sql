USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Kalender]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Kalender] 
           


		@strKal_UID						nvarchar(800)		= NULL,
		@strKal_Titel					nvarchar(100)		= NULL,
		@dKal_Beginn_Datum				date				= NULL,
		@dKal_Beginn_Zeit				time(7)				= NULL,
		@dKal_Ende_Datum				date				= NULL,
		@dKal_Ende_Zeit					time(7)				= NULL,
		@bKal_Ganzer_Tag				bit					= 0,
		@bKal_Serie						bit					= 0,
		@intKal_Serienmuster			int					= NULL,
		@intKal_Serienmuster_Anzahl		int					= NULL,
		@intKal_Serienmuster_Tage		int					= NULL,
		@intKal_Seriendauer_Anzahl		int					= NULL,
		@intKal_Serienende_Datum		date				= NULL,
		@strKal_Beschreibung			nvarchar(MAX)		= NULL,
		@bKal_aktuell					bit					= 1,
		@intBenutzer_ID					int					= NULL,
		@bRückgabeID					bit					= 1,
		@intKal_Typ						int					= NULL,
		@bKal_unscharf					bit					= 0,
		@strKal_Ort						nvarchar(255)		= NULL,
		@intKal_Serie_Tag				int					= NULL,
		@intKal_Serie_Monat				int					= NULL,
		@intKal_Serie_Instanz			int					= NULL
		

AS  

-- Kal_UID: Kennung aus Outlook (GlobalAppointmentID) bzw. aus dem Import, sonst leer.
-- Typ, Merker "unscharf", Ort und die Angaben zur Serie (Tag, Monat, Instanz) stehen am Ende
-- der Parameterliste, damit ältere Aufrufe nach Position gültig bleiben.
-- Serien: siehe dbo.Kalender_Serienmuster_Termine; bei einer Anzahl von Terminen wird das
-- Serienende berechnet (Prod_Update_Kalender_Serienende).




SET NOCOUNT ON

DECLARE	@intKal_ID						int



INSERT INTO Kalender (	Kal_UID,
						Kal_Titel,
						Kal_Typ,
						Kal_Ort,
						Kal_Beginn_Datum,
						Kal_Beginn_Zeit,
						Kal_Ende_Datum,
						Kal_Ende_Zeit,
						Kal_Ganzer_Tag,
						Kal_unscharf,
						Kal_Serie,
						Kal_Serienmuster,
						Kal_Serienmuster_Anzahl,
						Kal_Serienmuster_Tage,
						Kal_Seriendauer_Anzahl,
						Kal_Serienende_Datum,
						Kal_Serie_Tag,
						Kal_Serie_Monat,
						Kal_Serie_Instanz,
						Kal_Beschreibung,
						Kal_aktuell,
						Kal_Anlagedatum,
						Kal_angelegt_durch,
						Kal_Letzte_Änderung,
						Kal_geändert_durch
					)


VALUES				(	ISNULL(@strKal_UID, ''), 
						@strKal_Titel, 
						@intKal_Typ,
						@strKal_Ort,
						@dKal_Beginn_Datum, 
						@dKal_Beginn_Zeit,
						@dKal_Ende_Datum,
						@dKal_Ende_Zeit,
						ISNULL(@bKal_Ganzer_Tag, 0),
						ISNULL(@bKal_unscharf, 0),
						ISNULL(@bKal_Serie, 0),
						@intKal_Serienmuster,
						@intKal_Serienmuster_Anzahl,
						@intKal_Serienmuster_Tage,
						@intKal_Seriendauer_Anzahl,
						@intKal_Serienende_Datum,
						@intKal_Serie_Tag,
						@intKal_Serie_Monat,
						@intKal_Serie_Instanz,
						@strKal_Beschreibung,
						ISNULL(@bKal_aktuell, 1),
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID
					)



SET @intKal_ID = SCOPE_IDENTITY()

EXEC dbo.Prod_Update_Kalender_Serienende @intKal_ID



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intKal_ID
	END

	ELSE

	BEGIN
	SELECT @intKal_ID AS Kal_ID
	END



RETURN @intKal_ID




GO
