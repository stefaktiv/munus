USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Auftrag]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Auftrag]

	@intAuf_ID					int				= 0,
	@intVER_ID					int				= NULL,
	@intVersion_Nr				int				= 0,
	@dAuf_Datum					datetime		= NULL,
	@strAuf_Auftraggeber		nvarchar(100)	= NULL,
	@strAuf_Titel				nvarchar(150)	= NULL,
	@strAuf_Beschreibung		nvarchar(MAX)	= NULL,
	@bAuf_erledigt				bit				= NULL,
	@strAuf_Forenlink			nvarchar(255)	= NULL,
	@intAuf_Forum_ID			int				= 0,
	@intAuf_Thread_ID			int				= 0,
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1




AS

SET NOCOUNT ON


DECLARE	@strBenutzername		nvarchar(100)	= NULL



IF 	@intAuf_ID = 0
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

	UPDATE [Zentraldateien].[dbo].[Aufträge]

	SET	VER_ID						= COALESCE(@intVER_ID, VER_ID), 
		Version_Nr					= COALESCE(@intVersion_Nr, Version_Nr), 
		Auf_Datum					= COALESCE(@dAuf_Datum, Auf_Datum), 
		Auf_Auftraggeber			= COALESCE(@strAuf_Auftraggeber, Auf_Auftraggeber), 
		Auf_Titel					= COALESCE(@strAuf_Titel, Auf_Titel), 
		Auf_Beschreibung			= COALESCE(@strAuf_Beschreibung, Auf_Beschreibung), 
		Auf_erledigt				= COALESCE(@bAuf_erledigt, Auf_erledigt), 
		Auf_Forenlink				= COALESCE(@strAuf_Forenlink, Auf_Forenlink), 
		Auf_Forum_ID				= COALESCE(@intAuf_Forum_ID, Auf_Forum_ID), 
		Auf_Thread_ID				= COALESCE(@intAuf_Thread_ID, Auf_Thread_ID), 
		Auf_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Auf_geändert_durch			= @strBenutzername 

	WHERE Auf_ID= @intAuf_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE [Zentraldateien].[dbo].[Aufträge]

	SET	VER_ID						= @intVER_ID,  
		Version_Nr					= @intVersion_Nr,  
		Auf_Datum					= @dAuf_Datum,  
		Auf_Auftraggeber			= @strAuf_Auftraggeber,  
		Auf_Titel					= @strAuf_Titel,  
		Auf_Beschreibung			= @strAuf_Beschreibung,  
		Auf_erledigt				= @bAuf_erledigt,  
		Auf_Forenlink				= @strAuf_Forenlink,  
		Auf_Forum_ID				= @intAuf_Forum_ID,  
		Auf_Thread_ID				= @intAuf_Thread_ID,  
		Auf_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Auf_geändert_durch			= @strBenutzername 

	WHERE Auf_ID= @intAuf_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END





RETURN
GO
