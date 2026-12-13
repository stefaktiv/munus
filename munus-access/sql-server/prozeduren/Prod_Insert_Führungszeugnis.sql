USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Führungszeugnis] 
           
		@intZFÜZ_ID						int					= 0,
		@intPers_ID						int					= 0,
		@intVER_ID						int					= 0,
		@intFÜZ_Status					int					= 0,
		@datFÜZ_Ausstellungsdatum		date				= NULL,
		@datFÜZ_eingesehen_am			date				= NULL,
		@strFÜZ_eingesehen_durch		nvarchar(250)		= NULL,
		@bFÜZ_72a_Abs1_SGB_8			bit					= 0,
		@bFÜZ_ohne_Einträge				bit					= 1,
		@strFÜZ_Hinweistext				nvarchar(255)		= NULL,
		@intBenutzer_ID					int					= 0,
		@bRückgabeID					bit					= 1	
		

AS


SET NOCOUNT ON


DECLARE @intFÜZ_ID						int	
DECLARE	@strBenutzername				nvarchar(100)	= NULL
DECLARE	@strPers_Nachname				nvarchar(100)	= NULL
DECLARE	@strPers_Vorname				nvarchar(100)	= NULL
DECLARE	@strPers_Geburtsdatum			nvarchar(20)





-- Fehler abfangen
IF	@intPers_ID = 0
	RETURN
IF	@intFÜZ_Status = 0
	RETURN


-- Die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@strBenutzername	=	Benutzer_Vorname + ' ' + Benutzer_Nachname
	FROM	dbo.Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END


-- Das Führungszeugnis anlegen
INSERT INTO Führungszeugnisse (	ZFÜZ_ID,
								Pers_ID, 
								VER_ID,
								FÜZ_Status,
								FÜZ_Ausstellungsdatum, 
								FÜZ_eingesehen_am, 
								FÜZ_eingesehen_durch,
								FÜZ_72a_Abs1_SGB_8, 
								FÜZ_ohne_Einträge, 
								FÜZ_Hinweistext, 
								FÜZ_Anlagedatum, 
								FÜZ_angelegt_durch, 
								FÜZ_Letzte_Änderung, 
								FÜZ_geändert_durch)
						                          
VALUES (						@intZFÜZ_ID,
								@intPers_ID, 
								@intVER_ID,
								@intFÜZ_Status,
								CONVERT(DATE, @datFÜZ_Ausstellungsdatum), 
								CONVERT(DATE, @datFÜZ_eingesehen_am), 
								@strFÜZ_eingesehen_durch, 
								@bFÜZ_72a_Abs1_SGB_8, 
								@bFÜZ_ohne_Einträge, 
								@strFÜZ_Hinweistext, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID)


-- Die ID des erstellten Führungszeugnisses übernehmen
SET  @intFÜZ_ID = SCOPE_IDENTITY();        


-- Falls es sich um einen Originaleintrag eines Führungszeugnisses handelt und der Verband Mitarbeiterdaten
-- zentral austauscht, dann in zentraler Datenbank einen Spiegeleintrag erzeugen
IF	@intFÜZ_Status = 1	AND	ISNULL((SELECT VER_Zentralaustausch FROM dbo.Verbände WHERE VER_ID = @intVER_ID), 0) = 1

	BEGIN

	-- Personalien der betroffenen Person holen
	SELECT	@strPers_Nachname		= Pers_Nachname,
			@strPers_Vorname		= Pers_Vorname,
			@strPers_Geburtsdatum	= CONVERT(NVARCHAR, Pers_Geburtsdatum)
	FROM	Personen
	WHERE	Pers_ID = @intPers_ID

	
	-- Jetzt den Eintrag in der zentralen Datenbank machen
	INSERT INTO	Zentraldateien.dbo.Führungszeugnisse	(	ZFÜZ_Hash_Person,
															ZFÜZ_Hash_Person_ohne_Vorname,
															ZFÜZ_Hash_Person_nur_Namen,
															VER_ID,
															Benutzer_ID,
															FÜZ_ID,
															Pers_ID, 
															FÜZ_Status,
															FÜZ_Ausstellungsdatum, 
															FÜZ_eingesehen_am, 
															FÜZ_eingesehen_durch,
															FÜZ_72a_Abs1_SGB_8, 
															FÜZ_ohne_Einträge, 
															FÜZ_Hinweistext, 
															FÜZ_Anlagedatum, 
															FÜZ_angelegt_durch, 
															FÜZ_Letzte_Änderung, 
															FÜZ_geändert_durch
														)
						                          
												VALUES (	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
															HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum),
															HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname),
															@intVER_ID,
															@intBenutzer_ID,
															@intFÜZ_ID,
															@intPers_ID, 
															@intFÜZ_Status,
															CONVERT(DATE, @datFÜZ_Ausstellungsdatum), 
															CONVERT(DATE, @datFÜZ_eingesehen_am), 
															@strFÜZ_eingesehen_durch, 
															@bFÜZ_72a_Abs1_SGB_8, 
															@bFÜZ_ohne_Einträge, 
															@strFÜZ_Hinweistext, 
															CONVERT(DATE, GETDATE()), 
															@strBenutzername, 
															CONVERT(DATE, GETDATE()), 
															@strBenutzername
														)

	-- Die ID des Spiegeleintrags beim Original vermerken (sonst kann Prod_Delete_Führungszeugnis
	-- den Spiegeleintrag nicht löschen)
	UPDATE	dbo.Führungszeugnisse
	SET		ZFÜZ_ID = SCOPE_IDENTITY()
	WHERE	FÜZ_ID = @intFÜZ_ID

	END


-- Abschließend noch die ID zurückgeben
IF	@bRückgabeID = 1
	BEGIN
	SELECT @intFÜZ_ID AS FÜZ_ID
	RETURN
	END
	
	ELSE	
	
	BEGIN
	RETURN @intFÜZ_ID
	END



RETURN @intFÜZ_ID







GO
