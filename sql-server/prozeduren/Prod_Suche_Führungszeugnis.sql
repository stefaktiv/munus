USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Suche_Führungszeugnis]

	@intPers_ID					int				= 0,
	@intVER_ID					int				= 0,
	@intPersFZ_ID				int				= 0,
	@intAufrufart				int				= 1


AS  

SET NOCOUNT ON


DECLARE	@strPers_Nachname		nvarchar(100)	= NULL
DECLARE	@strPers_Vorname		nvarchar(100)	= NULL
DECLARE	@strPers_Geburtsdatum	nvarchar(20)	= NULL
DECLARE	@intTreffer				int



-- Fehler abfangen
IF 	@intVER_ID = 0
	RETURN

-- ID der Person holen, wenn nur die Anmelde-ID übergeben wurde
IF	@intPers_ID = 0 AND @intPersFZ_ID > 0
	BEGIN
	SET @intPers_ID = (SELECT Pers_ID FROM PersFZ WHERE PersFZ_ID = @intPersFZ_ID)
	END


-- Jetzt die Personalien der gesuchten Person holen
SELECT	@strPers_Nachname		= Pers_Nachname,
		@strPers_Vorname		= Pers_Vorname,
		@strPers_Geburtsdatum	= CONVERT(NVARCHAR, Pers_Geburtsdatum)
FROM	Personen
WHERE	Pers_ID = @intPers_ID


-- Jetzt mit dem direkten Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZFÜZ_ID)
							FROM		Zentraldateien.dbo.Führungszeugnisse
							WHERE		ZFÜZ_Hash_Person	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum)
									AND	VER_ID <> @intVER_ID
									AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
									AND FÜZ_72a_Abs1_SGB_8 = 0
						)

-- Bei Treffern beenden
IF	@intTreffer > 0
	BEGIN
	
	IF	@intAufrufart = 1
		BEGIN
		SELECT 1 AS Ergebnis
		RETURN
		END

	IF	@intAufrufart = 2
		BEGIN
		SELECT		ZFÜZ_ID, F.VER_ID, VER_Name, Benutzer_ID, FÜZ_ID, Pers_ID, FÜZ_Status, FÜZ_Ausstellungsdatum, 
					FÜZ_eingesehen_am, FÜZ_eingesehen_durch, FÜZ_72a_Abs1_SGB_8, FÜZ_ohne_Einträge, 
					FÜZ_Hinweistext, FÜZ_Anlagedatum, FÜZ_angelegt_durch, FÜZ_Letzte_Änderung, FÜZ_geändert_durch,
					1 AS Trefferart
		FROM		Zentraldateien.dbo.Führungszeugnisse F
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON F.VER_ID = G.VER_ID
		WHERE		ZFÜZ_Hash_Person	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum)
				AND	F.VER_ID <> @intVER_ID
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
				AND FÜZ_72a_Abs1_SGB_8 = 0
		RETURN
		END	
	
	END


-- Jetzt mit dem 1. alternativen Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZFÜZ_ID)
							FROM		Zentraldateien.dbo.Führungszeugnisse
							WHERE		ZFÜZ_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum)
									AND	VER_ID <> @intVER_ID
									AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
									AND FÜZ_72a_Abs1_SGB_8 = 0
						)

-- Bei Treffern beenden
IF	@intTreffer > 0
	BEGIN
	
	IF	@intAufrufart = 1
		BEGIN
		SELECT 2 AS Ergebnis
		RETURN
		END
	
	IF	@intAufrufart = 2
		BEGIN
		SELECT		ZFÜZ_ID, F.VER_ID, VER_Name, Benutzer_ID, FÜZ_ID, Pers_ID, FÜZ_Status, FÜZ_Ausstellungsdatum, 
					FÜZ_eingesehen_am, FÜZ_eingesehen_durch, FÜZ_72a_Abs1_SGB_8, FÜZ_ohne_Einträge, 
					FÜZ_Hinweistext, FÜZ_Anlagedatum, FÜZ_angelegt_durch, FÜZ_Letzte_Änderung, FÜZ_geändert_durch,
					2 AS Trefferart
		FROM		Zentraldateien.dbo.Führungszeugnisse F
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON F.VER_ID = G.VER_ID
		WHERE		ZFÜZ_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum)
				AND	F.VER_ID <> @intVER_ID
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
				AND FÜZ_72a_Abs1_SGB_8 = 0
		RETURN
		END	

	END



-- Jetzt mit dem 2. alternativen Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZFÜZ_ID)
							FROM		Zentraldateien.dbo.Führungszeugnisse
							WHERE		ZFÜZ_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname)
									AND	VER_ID <> @intVER_ID
									AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
									AND FÜZ_72a_Abs1_SGB_8 = 0
						)

-- Bei Treffern beenden
IF	@intTreffer > 0
	BEGIN

	IF	@intAufrufart = 1
		BEGIN
		SELECT 3 AS Ergebnis
		RETURN
		END


	IF	@intAufrufart = 2
		BEGIN
		SELECT		ZFÜZ_ID, F.VER_ID, VER_Name, Benutzer_ID, FÜZ_ID, Pers_ID, FÜZ_Status, FÜZ_Ausstellungsdatum, 
					FÜZ_eingesehen_am, FÜZ_eingesehen_durch, FÜZ_72a_Abs1_SGB_8, FÜZ_ohne_Einträge, 
					FÜZ_Hinweistext, FÜZ_Anlagedatum, FÜZ_angelegt_durch, FÜZ_Letzte_Änderung, FÜZ_geändert_durch,
					3 AS Trefferart
		FROM		Zentraldateien.dbo.Führungszeugnisse F
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON F.VER_ID = G.VER_ID
		WHERE		ZFÜZ_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname)
				AND	F.VER_ID <> @intVER_ID
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
				AND FÜZ_72a_Abs1_SGB_8 = 0
		RETURN
		END	

	END




-- Es gab keinen Treffer - Ergebnis zurückgeben
SELECT -1 AS Ergebnis



RETURN


GO
