USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Datenschutzanfrage]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Datenschutzanfrage] 
           
	@intAufrufart			int			= 0,
	@intBenutzer_ID			int			= 0,
	@intPers_ID				int			= 0

AS


DECLARE	@intBenutzer_Datenschutz	int


-- Zuerst prüfen, ob der Benutzer über ausreichend Rechte verfügt
SET	@intBenutzer_Datenschutz	=	(	SELECT	Benutzer_Datenschutz
										FROM	Benutzer
										WHERE	Benutzer_ID = @intBenutzer_ID
									)


IF	@intBenutzer_Datenschutz	=	0
	BEGIN
	SELECT	'Fehler - der Benutzer verfügt nicht über ausreichend Rechte für diese Aktion' AS Fehlermeldung
	RETURN
	END



-- Die Personentabelle aufrufen
IF	@intAufrufart = 1
	BEGIN
	SELECT	*
	FROM	dbo.Personen
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END


-- Direkt verknüpfte Tabellen aufrufen
IF	@intAufrufart = 2
	BEGIN
	SELECT	*
	FROM	dbo.PersAdr
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 3
	BEGIN
	SELECT	*
	FROM	dbo.PersJUR
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 4
	BEGIN
	SELECT	*
	FROM	dbo.PersEmail
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 5
	BEGIN
	SELECT	*
	FROM	dbo.PersFZ
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 6
	BEGIN
	SELECT	*
	FROM	dbo.PersVER
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END



IF	@intAufrufart = 8
	BEGIN
	SELECT	*
	FROM	dbo.PersGmd
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 9
	BEGIN
	SELECT	*
	FROM	dbo.PersKto
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 10
	BEGIN
	SELECT	*
	FROM	dbo.PersTel
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 11
	BEGIN
	SELECT	*
	FROM	dbo.Qualifikationen
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 12
	BEGIN
	SELECT	*
	FROM	dbo.Buchungen
	WHERE	Pers_ID = @intPers_ID
	UNION
	SELECT	*
	FROM	dbo.Buchungen
	WHERE	PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 13
	BEGIN
	SELECT	*
	FROM	dbo.Führungszeugnisse
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 14
	BEGIN
	SELECT	*
	FROM	dbo.Logfile
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 15
	BEGIN
	SELECT	*
	FROM	dbo.LogFüz
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 16
	BEGIN
	SELECT	*
	FROM	dbo.OrgVerknüpfung
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 17
	BEGIN
	SELECT	*
	FROM	dbo.Ressourcen
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END




-- Indirekt verknüpfte Tabellen aufrufen
IF	@intAufrufart = 19
	BEGIN
	SELECT	*
	FROM	dbo.Adressen
	WHERE	ADR_ID IN	(SELECT Adr_ID FROM PersAdr WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 20
	BEGIN
	SELECT	*
	FROM	dbo.Jugendringe
	WHERE	JUR_ID IN	(SELECT JUR_ID FROM PersJUR WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 21
	BEGIN
	SELECT	*
	FROM	dbo.Emailadressen
	WHERE	Email_ID IN	(SELECT Email_ID FROM PersEmail WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 22
	BEGIN
	SELECT	*
	FROM	dbo.EmailNL
	WHERE	Email_ID IN	(SELECT Email_ID FROM PersEmail WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 23
	BEGIN
	SELECT	*
	FROM	dbo.Emailversand
	WHERE	Email_ID IN	(SELECT Email_ID FROM PersEmail WHERE Pers_ID = @intPers_ID)
	RETURN
	END

-- Aktualisiert am 07.10.2019
IF	@intAufrufart = 24
	BEGIN
	SELECT	FZ_ID, Kat2.Kat_Klartext AS FZ_Art, FZ_Titel, FZ_Beginn, FZ_Ende, FZ_Ort
	FROM	dbo.Freizeiten F
			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
	WHERE	FZ_ID IN	(SELECT FZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 25
	BEGIN
	SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Homepage, Gmd_Konfession
	FROM	dbo.Gemeinden
	WHERE	Gmd_ID IN	(SELECT Gmd_ID FROM PersGmd WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 26
	BEGIN
	SELECT	VER_ID, VER_Name, VER_Kürzel, VER_Homepage
	FROM	dbo.Verbände
	WHERE	VER_ID IN	(SELECT VER_ID FROM PersVER WHERE Pers_ID = @intPers_ID)
	RETURN
	END


IF	@intAufrufart = 27
	BEGIN
	SELECT	*
	FROM	dbo.Konten
	WHERE	Kto_ID IN	(SELECT Kto_ID FROM PersKto WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 28
	BEGIN
	SELECT	*
	FROM	dbo.LogPersFZ
	WHERE	PersFZ_ID IN	(SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 29
	BEGIN
	SELECT	Org_ID, Org_Name, Org_Art, Org_Rechtsform
	FROM	dbo.Organisationen
	WHERE	Org_ID IN	(SELECT Org_ID FROM OrgVerknüpfung WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 30
	BEGIN
	SELECT	*
	FROM	dbo.Rufnummern
	WHERE	Tel_ID IN	(SELECT Tel_ID FROM PersTel WHERE Pers_ID = @intPers_ID)
	RETURN
	END

IF	@intAufrufart = 31
	BEGIN
	SELECT	*
	FROM	dbo.KalVerknüpfung
	WHERE	Pers_ID = @intPers_ID
	RETURN
	END

IF	@intAufrufart = 32
	BEGIN
	SELECT	Kal_ID, Kal_Titel, Kal_Typ, Kal_Ort, Kal_Beginn_Datum, Kal_Beginn_Zeit, Kal_Ende_Datum, Kal_Ende_Zeit,
			Kal_Ganzer_Tag, Kal_unscharf, Kal_Beschreibung
	FROM	dbo.Kalender
	WHERE	Kal_ID IN	(SELECT Kal_ID FROM KalVerknüpfung WHERE Pers_ID = @intPers_ID)
	RETURN
	END


	

RETURN





GO
