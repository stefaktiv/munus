USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Kalender]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Kalender]

		@intKal_ID						int					= 0,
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
		@intAufrufart					int					= 1,
		@intKal_Typ						int					= NULL,
		@bKal_unscharf					bit					= NULL,
		@strKal_Ort						nvarchar(255)		= NULL,
		@intKal_Serie_Tag				int					= NULL,
		@intKal_Serie_Monat				int					= NULL,
		@intKal_Serie_Instanz			int					= NULL




AS  

-- Typ, Merker "unscharf", Ort und die Angaben zur Serie (Tag, Monat, Instanz) stehen am Ende
-- der Parameterliste, damit ältere Aufrufe nach Position gültig bleiben.
-- Bei einer Anzahl von Terminen wird das Serienende neu berechnet.

SET NOCOUNT ON

DECLARE	@intTreffer	int


-- Fehler abfangen, falls keine ID übergeben wurde
IF  @intKal_ID = 0
    RETURN


-- Wenn der Kalendereintrag inaktuell ist, dann alle Verknüpfungen auch auf inaktuell schalten
IF	@bKal_aktuell = 0
	BEGIN
	UPDATE	dbo.KalVerknüpfung
	SET		KalVer_inaktuell		= 1,
			KalVer_inaktuell_seit	= ISNULL(KalVer_inaktuell_seit, GETDATE()),
			KalVer_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			KalVer_geändert_durch	= @intBenutzer_ID
	WHERE	Kal_ID = @intKal_ID
		AND	KalVer_inaktuell = 0
	END




-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Kalender

	SET	Kal_UID						= COALESCE(@strKal_UID, Kal_UID),
		Kal_Titel					= COALESCE(@strKal_Titel, Kal_Titel),
		Kal_Typ						= COALESCE(@intKal_Typ, Kal_Typ),
		Kal_Ort						= COALESCE(@strKal_Ort, Kal_Ort),
		Kal_Beginn_Datum			= COALESCE(@dKal_Beginn_Datum, Kal_Beginn_Datum),
		Kal_Beginn_Zeit				= COALESCE(@dKal_Beginn_Zeit, Kal_Beginn_Zeit),
		Kal_Ende_Datum				= COALESCE(@dKal_Ende_Datum, Kal_Ende_Datum),
		Kal_Ende_Zeit				= COALESCE(@dKal_Ende_Zeit, Kal_Ende_Zeit),
		Kal_Ganzer_Tag				= COALESCE(@bKal_Ganzer_Tag, Kal_Ganzer_Tag),
		Kal_unscharf				= COALESCE(@bKal_unscharf, Kal_unscharf),
		Kal_Serie					= COALESCE(@bKal_Serie, Kal_Serie),
		Kal_Serienmuster			= COALESCE(@intKal_Serienmuster, Kal_Serienmuster),
		Kal_Serienmuster_Anzahl		= COALESCE(@intKal_Serienmuster_Anzahl, Kal_Serienmuster_Anzahl),
		Kal_Serienmuster_Tage		= COALESCE(@intKal_Serienmuster_Tage, Kal_Serienmuster_Tage),
		Kal_Seriendauer_Anzahl		= COALESCE(@intKal_Seriendauer_Anzahl, Kal_Seriendauer_Anzahl),
		Kal_Serienende_Datum		= COALESCE(@intKal_Serienende_Datum, Kal_Serienende_Datum),
		Kal_Serie_Tag				= COALESCE(@intKal_Serie_Tag, Kal_Serie_Tag),
		Kal_Serie_Monat				= COALESCE(@intKal_Serie_Monat, Kal_Serie_Monat),
		Kal_Serie_Instanz			= COALESCE(@intKal_Serie_Instanz, Kal_Serie_Instanz),
		Kal_Beschreibung			= COALESCE(@strKal_Beschreibung, Kal_Beschreibung),
		Kal_aktuell					= COALESCE(@bKal_aktuell, Kal_aktuell),
		Kal_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Kal_geändert_durch			= @intBenutzer_ID 
		
	WHERE Kal_ID= @intKal_ID

	SET @intTreffer = @@ROWCOUNT
	EXEC dbo.Prod_Update_Kalender_Serienende @intKal_ID
	SELECT @intTreffer AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Kalender

	SET	Kal_UID						=	ISNULL(@strKal_UID, ''), 
		Kal_Titel					=	@strKal_Titel, 
		Kal_Typ						=	@intKal_Typ,
		Kal_Ort						=	@strKal_Ort,
		Kal_Beginn_Datum			=	@dKal_Beginn_Datum, 
		Kal_Beginn_Zeit				=	@dKal_Beginn_Zeit,
		Kal_Ende_Datum				=	@dKal_Ende_Datum,
		Kal_Ende_Zeit				=	@dKal_Ende_Zeit,
		Kal_Ganzer_Tag				=	ISNULL(@bKal_Ganzer_Tag, 0),
		Kal_unscharf				=	ISNULL(@bKal_unscharf, 0),
		Kal_Serie					=	ISNULL(@bKal_Serie, 0),
		Kal_Serienmuster			=	@intKal_Serienmuster,
		Kal_Serienmuster_Anzahl		=	@intKal_Serienmuster_Anzahl,
		Kal_Serienmuster_Tage		=	@intKal_Serienmuster_Tage,
		Kal_Seriendauer_Anzahl		=	@intKal_Seriendauer_Anzahl,
		Kal_Serienende_Datum		=	@intKal_Serienende_Datum,
		Kal_Serie_Tag				=	@intKal_Serie_Tag,
		Kal_Serie_Monat				=	@intKal_Serie_Monat,
		Kal_Serie_Instanz			=	@intKal_Serie_Instanz,
		Kal_Beschreibung			=	@strKal_Beschreibung,
		Kal_aktuell					=	ISNULL(@bKal_aktuell, 1),
 		Kal_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Kal_geändert_durch			= @intBenutzer_ID 
		
	WHERE Kal_ID= @intKal_ID

	SET @intTreffer = @@ROWCOUNT
	EXEC dbo.Prod_Update_Kalender_Serienende @intKal_ID
	SELECT @intTreffer AS Treffer

	RETURN

	END





RETURN




GO
