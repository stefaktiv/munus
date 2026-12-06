USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Qualifikation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Suche_Qualifikation]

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
DECLARE @Kat_QF_Art				dbo.Type_Katalogwerte
DECLARE	@Kat_QF_Stufe			dbo.Type_Katalogwerte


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


-- Die Katalogwerte für 
INSERT @Kat_QF_Art		SELECT	Kat_ID, Kat_Schlüssel, Kat_Wert, Kat_Kürzel, Kat_Klartext, Kat_Beschreibung, 
								Kat_nicht_löschbar, Kat_inaktuell, Kat_Anlagedatum, Kat_angelegt_durch, 
								Kat_Letzte_Änderung, Kat_geändert_durch 
						FROM	dbo.Katalogwerte WHERE Kat_Schlüssel = 18

INSERT @Kat_QF_Stufe	SELECT	Kat_ID, Kat_Schlüssel, Kat_Wert, Kat_Kürzel, Kat_Klartext, Kat_Beschreibung, 
								Kat_nicht_löschbar, Kat_inaktuell, Kat_Anlagedatum, Kat_angelegt_durch, 
								Kat_Letzte_Änderung, Kat_geändert_durch 
						FROM	dbo.Katalogwerte WHERE Kat_Schlüssel = 19


-- Jetzt mit dem direkten Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZQF_ID)
							FROM		Zentraldateien.dbo.Qualifikationen
							WHERE		ZQF_Hash_Person	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum)
									AND	VER_ID <> @intVER_ID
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
		SELECT		ZQF_ID, Q.VER_ID, VER_Name, Benutzer_ID, QF_ID, Pers_ID, PersFZ_ID, QF_Status, 
					QF_Art, K1.Kat_Klartext AS QF_Art_Klartext, QF_beschränkte_Gültigkeit, QF_gültig_von, QF_gültig_bis, QF_Stufe, 
					K2.Kat_Klartext AS QF_Stufe_Klartext, QF_Anlagedatum, QF_angelegt_durch, QF_Letzte_Änderung, QF_geändert_durch,
					1 AS Trefferart
		FROM		Zentraldateien.dbo.Qualifikationen Q
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON Q.VER_ID = G.VER_ID
					LEFT OUTER JOIN
					@Kat_QF_Art K1		ON K1.Kat_Wert = Q.QF_Art
					LEFT OUTER JOIN
					@Kat_QF_Stufe K2	ON K2.Kat_Wert = Q.QF_Stufe
		WHERE		ZQF_Hash_Person	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum)
				AND	Q.VER_ID <> @intVER_ID
		RETURN
		END	
	
	END


-- Jetzt mit dem 1. alternativen Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZQF_ID)
							FROM		Zentraldateien.dbo.Qualifikationen
							WHERE		ZQF_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum)
									AND	VER_ID <> @intVER_ID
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
		SELECT		ZQF_ID, Q.VER_ID, VER_Name, Benutzer_ID, QF_ID, Pers_ID, PersFZ_ID, QF_Status, 
					QF_Art, K1.Kat_Klartext AS QF_Art_Klartext, QF_beschränkte_Gültigkeit, QF_gültig_von, QF_gültig_bis, QF_Stufe, 
					K2.Kat_Klartext AS QF_Stufe_Klartext, QF_Anlagedatum, QF_angelegt_durch, QF_Letzte_Änderung, QF_geändert_durch,
					2 AS Trefferart
		FROM		Zentraldateien.dbo.Qualifikationen Q
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON Q.VER_ID = G.VER_ID
					LEFT OUTER JOIN
					@Kat_QF_Art K1		ON K1.Kat_Wert = Q.QF_Art
					LEFT OUTER JOIN
					@Kat_QF_Stufe K2	ON K2.Kat_Wert = Q.QF_Stufe
		WHERE		ZQF_Hash_Person_ohne_Vorname	=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Geburtsdatum)
				AND	Q.VER_ID <> @intVER_ID
		RETURN
		END	

	END



-- Jetzt mit dem 2. alternativen Hashwert suchen
SELECT	@intTreffer	=	(	SELECT		COUNT(ZQF_ID)
							FROM		Zentraldateien.dbo.Qualifikationen
							WHERE		ZQF_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname)
									AND	VER_ID <> @intVER_ID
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
		SELECT		ZQF_ID, Q.VER_ID, VER_Name, Benutzer_ID, QF_ID, Pers_ID, PersFZ_ID, QF_Status, 
					QF_Art, K1.Kat_Klartext AS QF_Art_Klartext, QF_beschränkte_Gültigkeit, QF_gültig_von, QF_gültig_bis, QF_Stufe, 
					K2.Kat_Klartext AS QF_Stufe_Klartext, QF_Anlagedatum, QF_angelegt_durch, QF_Letzte_Änderung, QF_geändert_durch,
					3 AS Trefferart
		FROM		Zentraldateien.dbo.Qualifikationen Q
					INNER JOIN
					Zentraldateien.dbo.Verbände	G	ON Q.VER_ID = G.VER_ID
					LEFT OUTER JOIN
					@Kat_QF_Art K1	ON K1.Kat_Wert = Q.QF_Art
					LEFT OUTER JOIN
					@Kat_QF_Stufe K2	ON K2.Kat_Wert = Q.QF_Stufe
		WHERE		ZQF_Hash_Person_nur_Namen		=	HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname)
				AND	Q.VER_ID <> @intVER_ID
		RETURN
		END	

	END




-- Es gab keinen Treffer - Ergebnis zurückgeben
SELECT -1 AS Ergebnis



RETURN


GO
