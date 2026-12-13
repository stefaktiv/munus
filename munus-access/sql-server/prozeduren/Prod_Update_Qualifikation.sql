USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Qualifikation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Qualifikation]

	@intQF_ID						int				= 0,
	@intPers_ID						int				= NULL,
	@intPersFZ_ID					int				= NULL,
	@intVER_ID						int				= NULL,
	@intQF_Art						int				= NULL,
	@bQF_beschränkte_Gültigkeit		bit				= NULL,
	@dQF_gültig_von					date			= NULL,
	@dQF_gültig_bis					date			= NULL,
	@intQF_Stufe					int				= NULL,
	@strQF_Hinweistext				nvarchar(255)	= NULL,
	@intBenutzer_ID					int				= NULL,
	@intAufrufart					int				= 1



AS  

SET NOCOUNT ON

DECLARE	@intZQF_ID				int
DECLARE	@intQF_Status			int
DECLARE	@strBenutzername		nvarchar(100)	= NULL
DECLARE	@intTreffer				int
DECLARE	@strPers_Nachname		nvarchar(100)	= NULL
DECLARE	@strPers_Vorname		nvarchar(100)	= NULL
DECLARE	@strPers_Geburtsdatum	nvarchar(20)


-- Fehler abfangen
IF 	@intQF_ID = 0
	RETURN

IF	@intBenutzer_ID = 0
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

	UPDATE dbo.Qualifikationen

	SET	Pers_ID						= COALESCE(@intPers_ID, Pers_ID), 
		PersFZ_ID					= COALESCE(@intPersFZ_ID, PersFZ_ID), 
		VER_ID						= COALESCE(@intVER_ID, VER_ID),
		QF_Art						= COALESCE(@intQF_Art, QF_Art),
		QF_beschränkte_Gültigkeit	= COALESCE(@bQF_beschränkte_Gültigkeit, QF_beschränkte_Gültigkeit),
		QF_gültig_von				= COALESCE(@dQF_gültig_von, QF_gültig_von),
		QF_gültig_bis				= COALESCE(@dQF_gültig_bis, QF_gültig_bis),
		QF_Stufe					= COALESCE(@intQF_Stufe, QF_Stufe),
		QF_Hinweistext				= COALESCE(@strQF_Hinweistext, QF_Hinweistext), 
		QF_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		QF_geändert_durch			= @intBenutzer_ID 

	WHERE QF_ID= @intQF_ID

	SET @intTreffer = @@ROWCOUNT

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Qualifikationen

	SET	Pers_ID						= @intPers_ID,
		PersFZ_ID					= @intPersFZ_ID, 
		VER_ID						= @intVER_ID, 
		QF_Art						= @intQF_Art, 
		QF_beschränkte_Gültigkeit	= @bQF_beschränkte_Gültigkeit, 
		QF_gültig_von				= @dQF_gültig_von, 
		QF_gültig_bis				= @dQF_gültig_bis, 
		QF_Stufe					= @intQF_Stufe, 
		QF_Hinweistext				= @strQF_Hinweistext, 
		QF_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		QF_geändert_durch			= @intBenutzer_ID 

	WHERE QF_ID= @intQF_ID

	SET @intTreffer = @@ROWCOUNT

	END


-- *** Abarbeitung Zentraldatei ***

-- Den Status des Eintrags feststellen
SELECT	@intQF_Status		= QF_Status,
		@intVER_ID			= VER_ID,
		@intQF_Art			= QF_Art,
		@intPers_ID			= Pers_ID,
		@intZQF_ID			= ZQF_ID
FROM	Qualifikationen 
WHERE	QF_ID = @intQF_ID


-- Prüfen, ob der Eintrag für die Zentraldatei relevant ist - falls nicht, dann aussteigen
-- (nur Verbände mit "Mitarbeiterdaten zentral austauschen")
IF		@intQF_Status	=	2
	OR	ISNULL((SELECT VER_Zentralaustausch FROM dbo.Verbände WHERE VER_ID = @intVER_ID), 0) = 0
	OR	@intQF_Art		>	2999
	BEGIN
	IF	@intAufrufart = 1
		BEGIN
		SELECT @intTreffer AS Treffer
		RETURN
		END
	END


-- Personalien der betroffenen Person holen
SELECT	@strPers_Nachname		= Pers_Nachname,
		@strPers_Vorname		= Pers_Vorname,
		@strPers_Geburtsdatum	= CONVERT(NVARCHAR, Pers_Geburtsdatum)
FROM	Personen
WHERE	Pers_ID = @intPers_ID


-- Zu dem lokalen Eintrag ist noch kein zentraler Eintrag vorhanden - dann neu erstellen
IF	@intZQF_ID = 0
	BEGIN
	INSERT INTO	Zentraldateien.dbo.Qualifikationen		(	ZQF_Hash_Person,
															ZQF_Hash_Person_ohne_Vorname,
															ZQF_Hash_Person_nur_Namen,
															VER_ID,
															Benutzer_ID,
															QF_ID,
															Pers_ID,
															PersFZ_ID,
															QF_Status,
															QF_Art,
															QF_beschränkte_Gültigkeit,
															QF_gültig_von,
															QF_gültig_bis,
															QF_Stufe,
															QF_Hinweistext,
															QF_Anlagedatum,
															QF_angelegt_durch,
															QF_Letzte_Änderung,
															QF_geändert_durch
														)
						                          
												VALUES (	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
															HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum),
															HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname),
															@intVER_ID,
															@intBenutzer_ID,
															@intQF_ID,
															@intPers_ID,
															@intPersFZ_ID,
															@intQF_Status,
															@intQF_Art,
															@bQF_beschränkte_Gültigkeit,
															@dQF_gültig_von,
															@dQF_gültig_bis,
															@intQF_Stufe,
															@strQF_Hinweistext,
															CONVERT(DATE, GETDATE()), 
															@strBenutzername, 
															CONVERT(DATE, GETDATE()), 
															@strBenutzername
														)
	
	SET  @intZQF_ID = SCOPE_IDENTITY();

	-- Die ID des neu erstellten Datensatzes in der Zentraldatei zurück in die lokale Datenbank schreiben
	UPDATE	dbo.Qualifikationen
	SET		ZQF_ID	= @intZQF_ID
	WHERE	QF_ID	= @intQF_ID

	END


-- Zu dem lokalen Eintrag ist bereits ein zentraler Eintrag vorhanden - dann aktualisieren
IF	@intZQF_ID > 0
	BEGIN

	UPDATE Zentraldateien.dbo.Qualifikationen

	SET		ZQF_Hash_Person					=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
			ZQF_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum),
			ZQF_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname),
			VER_ID							=	@intVER_ID, 
			Benutzer_ID						=	@intBenutzer_ID,
			QF_ID							=	@intQF_ID,
			Pers_ID							=	@intPers_ID,
			PersFZ_ID						=	@intPersFZ_ID, 
			QF_Art							=	@intQF_Art, 
			QF_beschränkte_Gültigkeit		=	@bQF_beschränkte_Gültigkeit, 
			QF_gültig_von					=	@dQF_gültig_von, 
			QF_gültig_bis					=	@dQF_gültig_bis, 
			QF_Stufe						=	@intQF_Stufe, 
			QF_Hinweistext					=	@strQF_Hinweistext, 
			QF_Letzte_Änderung				=	CONVERT(DATE, GETDATE()), 
			QF_geändert_durch				=	@strBenutzername 

	WHERE	ZQF_ID = @intZQF_ID

	END



IF	@intAufrufart = 1
	BEGIN
	SELECT @intTreffer AS Treffer
	RETURN
	END




RETURN


GO
