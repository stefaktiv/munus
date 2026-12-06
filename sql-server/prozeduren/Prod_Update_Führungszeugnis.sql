USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Führungszeugnis]

	@intFÜZ_ID					int				= 0,
	@intPers_ID					int				= NULL,
	@dFÜZ_Ausstellungsdatum		datetime		= NULL,
	@dFÜZ_eingesehen_am			datetime		= NULL,
	@strFÜZ_eingesehen_durch	nvarchar(250)	= NULL,
	@bFÜZ_72a_Abs1_SGB_8		bit				= NULL,
	@bFÜZ_ohne_Einträge			bit				= NULL,
	@strFÜZ_Hinweistext			nvarchar(255)	= NULL,
	@intVER_ID					int				= 0,
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1


AS  

SET NOCOUNT ON

DECLARE	@intFÜZ_Status			int
DECLARE	@strBenutzername		nvarchar(100)	= NULL
DECLARE	@intTreffer				int
DECLARE	@strPers_Nachname		nvarchar(100)	= NULL
DECLARE	@strPers_Vorname		nvarchar(100)	= NULL
DECLARE	@strPers_Geburtsdatum	nvarchar(20)



IF 	@intFÜZ_ID = 0
	RETURN



-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@strBenutzername	=	Benutzer_Vorname + ' ' + Benutzer_Nachname
	FROM	dbo.Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END


-- Den Status des Eintrags feststellen
SELECT	@intFÜZ_Status = (SELECT FÜZ_Status FROM Führungszeugnisse WHERE FÜZ_ID = @intFÜZ_ID)


-- Personalien der betroffenen Person holen, wenn es sich um einen Originaleintrag handelt
IF	@intFÜZ_Status = 1
	BEGIN
	SELECT	@strPers_Nachname		= Pers_Nachname,
			@strPers_Vorname		= Pers_Vorname,
			@strPers_Geburtsdatum	= CONVERT(NVARCHAR, Pers_Geburtsdatum)
	FROM	Personen
	WHERE	Pers_ID = @intPers_ID
	END


-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Führungszeugnisse

	SET	Pers_ID					= COALESCE(@intPers_ID, Pers_ID), 
		FÜZ_Ausstellungsdatum	= COALESCE(@dFÜZ_Ausstellungsdatum, FÜZ_Ausstellungsdatum), 
		FÜZ_eingesehen_am		= COALESCE(@dFÜZ_eingesehen_am, FÜZ_eingesehen_am), 
		FÜZ_eingesehen_durch	= COALESCE(@strFÜZ_eingesehen_durch, FÜZ_eingesehen_durch), 
		FÜZ_72a_Abs1_SGB_8		= COALESCE(@bFÜZ_72a_Abs1_SGB_8, FÜZ_72a_Abs1_SGB_8), 
		FÜZ_ohne_Einträge		= COALESCE(@bFÜZ_ohne_Einträge, FÜZ_ohne_Einträge), 
		FÜZ_Hinweistext			= COALESCE(@strFÜZ_Hinweistext, FÜZ_Hinweistext), 
		FÜZ_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		FÜZ_geändert_durch		= @intBenutzer_ID 

	WHERE FÜZ_ID= @intFÜZ_ID

	SET @intTreffer = @@ROWCOUNT


	-- Wenn es sich um einen Originaleintrag handelt, dann zentrale Datenbank updaten
	IF	@intFÜZ_Status = 1	AND	ISNULL((SELECT V.VER_Zentralaustausch FROM dbo.Führungszeugnisse F INNER JOIN dbo.Verbände V ON V.VER_ID = F.VER_ID WHERE F.FÜZ_ID = @intFÜZ_ID), 0) = 1
		BEGIN

		UPDATE Zentraldateien.dbo.Führungszeugnisse

		SET		ZFÜZ_Hash_Person				=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
				ZFÜZ_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum),
				ZFÜZ_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname),
				Benutzer_ID						=	@intBenutzer_ID,
				FÜZ_Ausstellungsdatum			=	COALESCE(@dFÜZ_Ausstellungsdatum, FÜZ_Ausstellungsdatum), 
				FÜZ_eingesehen_am				=	COALESCE(@dFÜZ_eingesehen_am, FÜZ_eingesehen_am), 
				FÜZ_eingesehen_durch			=	COALESCE(@strFÜZ_eingesehen_durch, FÜZ_eingesehen_durch), 
				FÜZ_72a_Abs1_SGB_8				=	COALESCE(@bFÜZ_72a_Abs1_SGB_8, FÜZ_72a_Abs1_SGB_8), 
				FÜZ_ohne_Einträge				=	COALESCE(@bFÜZ_ohne_Einträge, FÜZ_ohne_Einträge), 
				FÜZ_Hinweistext					=	COALESCE(@strFÜZ_Hinweistext, FÜZ_Hinweistext), 
				FÜZ_Letzte_Änderung				=	CONVERT(DATE, GETDATE()), 
				FÜZ_geändert_durch				=	@strBenutzername 

		WHERE		VER_ID = @intVER_ID
				AND	FÜZ_ID= @intFÜZ_ID
				AND	Pers_ID	= @intPers_ID

		END


	SELECT @intTreffer	AS Treffer

	RETURN
	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Führungszeugnisse

	SET	Pers_ID					= @intPers_ID,  
		FÜZ_Ausstellungsdatum	= @dFÜZ_Ausstellungsdatum,  
		FÜZ_eingesehen_am		= @dFÜZ_eingesehen_am,  
		FÜZ_eingesehen_durch	= @strFÜZ_eingesehen_durch,  
		FÜZ_72a_Abs1_SGB_8		= @bFÜZ_72a_Abs1_SGB_8,  
		FÜZ_ohne_Einträge		= @bFÜZ_ohne_Einträge,  
		FÜZ_Hinweistext			= @strFÜZ_Hinweistext,  
		FÜZ_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		FÜZ_geändert_durch		= @intBenutzer_ID 

	WHERE FÜZ_ID= @intFÜZ_ID

	SET @intTreffer = @@ROWCOUNT


		-- Wenn es sich um einen Originaleintrag handelt, dann zentrale Datenbank updaten
	IF	@intFÜZ_Status = 1	AND	ISNULL((SELECT V.VER_Zentralaustausch FROM dbo.Führungszeugnisse F INNER JOIN dbo.Verbände V ON V.VER_ID = F.VER_ID WHERE F.FÜZ_ID = @intFÜZ_ID), 0) = 1
		BEGIN

		UPDATE Zentraldateien.dbo.Führungszeugnisse

		SET		ZFÜZ_Hash_Person				=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
				ZFÜZ_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum),
				ZFÜZ_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname),
				Benutzer_ID						=	@intBenutzer_ID,
				FÜZ_Ausstellungsdatum	= @dFÜZ_Ausstellungsdatum,  
				FÜZ_eingesehen_am		= @dFÜZ_eingesehen_am,  
				FÜZ_eingesehen_durch	= @strFÜZ_eingesehen_durch,  
				FÜZ_72a_Abs1_SGB_8		= @bFÜZ_72a_Abs1_SGB_8,  
				FÜZ_ohne_Einträge		= @bFÜZ_ohne_Einträge,  
				FÜZ_Hinweistext			= @strFÜZ_Hinweistext,  
				FÜZ_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
				FÜZ_geändert_durch		= @strBenutzername 

		WHERE		VER_ID	= @intVER_ID
				AND	FÜZ_ID	= @intFÜZ_ID
				AND	Pers_ID	= @intPers_ID
		END

	
	SELECT @intTreffer	AS Treffer

	RETURN
	END




RETURN


GO
