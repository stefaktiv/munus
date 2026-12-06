USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Abrechnung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Abrechnung]

	@intAbr_ID					int				= 0,
	@intVER_ID					int				= NULL,
	@intRe_ID					int				= NULL,
	@intAuf_ID					int				= NULL,
	@dAbr_Datum					datetime		= NULL,
	@strAbr_Uhrzeit_von			nvarchar(16)	= NULL,
	@strAbr_Uhrzeit_bis			nvarchar(16)	= NULL,
	@intAbr_Anzahl_Stunden		int				= NULL,
	@intAbr_Anzahl_Minuten		int				= NULL,
	@intAbr_Stundensatz			money			= NULL,
	@bAbr_Ehrenamtspauschale	bit				= NULL,
	@bAbr_Übungsleiterpauschale	bit				= NULL,
	@bAbr_Kostenvoranschlag		bit				= NULL,
	@strAbr_Zusatztext			nvarchar(255)	= NULL,
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1


AS

SET NOCOUNT ON


DECLARE	@strBenutzername		nvarchar(100)	= NULL

IF 	@intAbr_ID = 0
	RETURN

-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@strBenutzername	=	Benutzer_Vorname + ' ' + Benutzer_Nachname
	FROM	dbo.Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE [Zentraldateien].[dbo].[Abrechnungen]

	SET	VER_ID						= COALESCE(@intVER_ID, VER_ID), 
		Re_ID						= COALESCE(@intRe_ID, Re_ID), 
		Auf_ID						= COALESCE(@intAuf_ID, Auf_ID), 
		Abr_Datum					= COALESCE(@dAbr_Datum, Abr_Datum), 
		Abr_Uhrzeit_von				= COALESCE(@strAbr_Uhrzeit_von, Abr_Uhrzeit_von), 
		Abr_Uhrzeit_bis				= COALESCE(@strAbr_Uhrzeit_bis, Abr_Uhrzeit_bis), 
		Abr_Anzahl_Stunden			= COALESCE(@intAbr_Anzahl_Stunden, Abr_Anzahl_Stunden), 
		Abr_Anzahl_Minuten			= COALESCE(@intAbr_Anzahl_Minuten, Abr_Anzahl_Minuten), 
		Abr_Stundensatz				= COALESCE(@intAbr_Stundensatz, Abr_Stundensatz), 
		Abr_Ehrenamtspauschale		= COALESCE(@bAbr_Ehrenamtspauschale, Abr_Ehrenamtspauschale), 
		Abr_Übungsleiterpauschale	= COALESCE(@bAbr_Übungsleiterpauschale, Abr_Übungsleiterpauschale), 
		Abr_Kostenvoranschlag		= COALESCE(@bAbr_Kostenvoranschlag, Abr_Kostenvoranschlag), 
		Abr_Zusatztext				= COALESCE(@strAbr_Zusatztext, Abr_Zusatztext), 
		Abr_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Abr_geändert_durch			= @strBenutzername 
		
	WHERE Abr_ID= @intAbr_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE [Zentraldateien].[dbo].[Abrechnungen]

	SET	VER_ID						= @intVER_ID,  
		Re_ID						= @intRe_ID,  
		Auf_ID						= @intAuf_ID,  
		Abr_Datum					= @dAbr_Datum,  
		Abr_Uhrzeit_von				= @strAbr_Uhrzeit_von,  
		Abr_Uhrzeit_bis				= @strAbr_Uhrzeit_bis,  
		Abr_Anzahl_Stunden			= @intAbr_Anzahl_Stunden,  
		Abr_Anzahl_Minuten			= @intAbr_Anzahl_Minuten,  
		Abr_Stundensatz				= @intAbr_Stundensatz,  
		Abr_Ehrenamtspauschale		= @bAbr_Ehrenamtspauschale,  
		Abr_Übungsleiterpauschale	= @bAbr_Übungsleiterpauschale,  
		Abr_Kostenvoranschlag		= @bAbr_Kostenvoranschlag,  
		Abr_Zusatztext				= @strAbr_Zusatztext,  
		Abr_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Abr_geändert_durch			= @strBenutzername 
		
	WHERE Abr_ID= @intAbr_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




RETURN
GO
