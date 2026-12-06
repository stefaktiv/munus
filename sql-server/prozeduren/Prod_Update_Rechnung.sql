USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Rechnung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Rechnung]

	@intRe_ID					int				= 0,
	@intVER_ID					int				= NULL,
	@dRe_Datum					datetime		= NULL,
	@intRe_Nummer				nvarchar(10)	= NULL,
	@bRe_abgeschickt			bit				= NULL,
	@bRe_bezahlt				bit				= NULL,
	@strRe_Zusatztext			nvarchar(MAX)	= NULL,
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1


AS

SET NOCOUNT ON


DECLARE	@strBenutzername		nvarchar(100)	= NULL

IF 	@intRe_ID = 0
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

	UPDATE [Zentraldateien].[dbo].[Rechnungen]

	SET	VER_ID					= COALESCE(@intVER_ID, VER_ID), 
		Re_Datum				= COALESCE(@dRe_Datum, Re_Datum), 
		Re_Nummer				= COALESCE(@intRe_Nummer, Re_Nummer), 
		Re_abgeschickt			= COALESCE(@bRe_abgeschickt, Re_abgeschickt), 
		Re_bezahlt				= COALESCE(@bRe_bezahlt, Re_bezahlt), 
		Re_Zusatztext			= COALESCE(@strRe_Zusatztext, Re_Zusatztext), 
		Re_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		Re_geändert_durch		= @strBenutzername 
		
	WHERE Re_ID= @intRe_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE [Zentraldateien].[dbo].[Rechnungen]

	SET	VER_ID					= @intVER_ID, 
		Re_Datum				= @dRe_Datum, 
		Re_Nummer				= @intRe_Nummer, 
		Re_abgeschickt			= @bRe_abgeschickt, 
		Re_bezahlt				= @bRe_bezahlt, 
		Re_Zusatztext			= @strRe_Zusatztext, 
		Re_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		Re_geändert_durch		= @strBenutzername 
		
	WHERE Re_ID= @intRe_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




RETURN
GO
