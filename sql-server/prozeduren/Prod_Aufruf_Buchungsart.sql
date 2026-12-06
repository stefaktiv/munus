USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungsart]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungsart]
           
@intID					int,
@intAufrufart			int		=	1,
@intAusgabe				int		=	NULL,
@intEinnahme			int		=	NULL,
@intBU_ID				int		=	NULL,
@intBU_Betrag			money	=	NULL
		


AS  





DECLARE @bStorniert		bit
DECLARE	@bMitarbeiter	bit
DECLARE @intBUA_ID		int
DECLARE	@intUms_ID		int		= 0



-- Es sollen die Buchungsarten für Freizeitanmeldungen aufgerufen werden
IF	@intAufrufart = 1
	BEGIN


	--Zuerst allgemeine Variablen für die Zusammenstellung herausfinden
	SET @bStorniert =	(	SELECT	PersFZ_Stornierung
							FROM	dbo.PersFZ
							WHERE	PersFZ_ID = @intID)

	SET @bMitarbeiter =	(	SELECT	(CASE WHEN PersFZ_Status_Person >= 300 THEN 1 ELSE 0 END) AS Mitarbeiter
							FROM	dbo.PersFZ
							WHERE	PersFZ_ID = @intID)

	IF	@intBU_ID > 0
		BEGIN
		SELECT	@intUms_ID		=	Ums_ID,
				@intBU_Betrag	=	COALESCE(@intBU_Betrag, BU_Betrag)
		FROM	dbo.Buchungen
		WHERE	BU_ID = @intBU_ID
		END

	

	-- Falls nocht kein Wert vorhanden ist, soll die passende Buchungsart gefunden werden
	IF	@intBU_Betrag = 0 OR @intBU_Betrag IS NULL
		BEGIN
			
			-- Reguläre Mitarbeiteranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 55, 111, 155)
				RETURN
				END
			
			-- Reguläre Mitarbeiteranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 111)
				RETURN
				END

			-- Stornierte Mitarbeiteranmeldung
			IF	@bMitarbeiter = 1	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (13, 113)
				RETURN
				END
			
			-- Reguläre Teilnehmeranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 52, 111, 151, 152)
				RETURN
				END


			-- Reguläre Teilnehmeranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 111)
				RETURN
				END

			-- Stornierte Teilnehmeranmeldung
			IF	@bMitarbeiter = 0	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 0 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 13, 53, 113)
				RETURN
				END

		END



	-- Für einen positiven Wert soll die passende Buchungsart gefunden werden
	IF	@intBU_Betrag > 0
		BEGIN
			
			-- Reguläre Mitarbeiteranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 55)
				RETURN
				END
			
			-- Reguläre Mitarbeiteranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 11
				RETURN
				END

			-- Stornierte Mitarbeiteranmeldung
			IF	@bMitarbeiter = 1	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 13
				RETURN
				END
			
			-- Reguläre Teilnehmeranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 52)
				RETURN
				END


			-- Reguläre Teilnehmeranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 11
				RETURN
				END

			-- Stornierte Teilnehmeranmeldung
			IF	@bMitarbeiter = 0	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, 1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (11, 13, 53)
				RETURN
				END

		END


	-- Für einen negativen Wert soll die passende Buchungsart gefunden werden
	IF	@intBU_Betrag < 0
		BEGIN

			-- Reguläre Mitarbeiteranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (111, 155)
				RETURN
				END

			-- Reguläre Mitarbeiteranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 1	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 111
				RETURN
				END

			-- Stornierte Mitarbeiteranmeldung
			IF	@bMitarbeiter = 1	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 113
				RETURN
				END

			-- Reguläre Teilnehmeranmeldung ohne Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID IS NULL
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID IN (111, 151, 152)
				RETURN
				END

			-- Reguläre Teilnehmeranmeldung mit Umsatzdaten
			IF	@bMitarbeiter = 0	AND		@bStorniert = 0		AND		@intUms_ID > 0
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 111
				RETURN
				END

			-- Stornierte Teilnehmeranmeldung
			IF	@bMitarbeiter = 0	AND		@bStorniert = 1
				BEGIN
				SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme, BUA_EÜR, -1 AS BUA_BU_Betrag
				FROM		dbo.Buchungsart
				WHERE		BUA_ID = 113
				RETURN
				END

		END

	END


-- Es sollen andere Buchungsarten aufgerufen werden
IF	@intAufrufart = 2
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_ID IN (1, 21, 22, 34, 101, 134, 135)
			AND (BUA_ID > @intAusgabe OR @intAusgabe IS NULL)
			AND (BUA_ID < @intEinnahme OR @intEinnahme IS NULL)
	RETURN
	END


-- Es sollen andere Buchungsarten aufgerufen werden
IF	@intAufrufart = 3
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_PersFZ = 0
			AND	BUA_FZ = 0
	RETURN
	END


-- Es sollen  Buchungsarten für eine Einzelperson, Gemeinde oder Organisation aufgerufen werden
IF	@intAufrufart = 4
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_Pers = 1
			AND BUA_PersFZ = 0
			AND (BUA_ID > @intAusgabe OR @intAusgabe IS NULL)
			AND (BUA_ID < @intEinnahme OR @intEinnahme IS NULL)
	RETURN
	END


-- Es sollen  Buchungsarten für eine Freizeit aufgerufen werden
IF	@intAufrufart = 5
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_FZ = 1
			AND (BUA_ID > @intAusgabe OR @intAusgabe IS NULL)
			AND (BUA_ID < @intEinnahme OR @intEinnahme IS NULL)
	RETURN
	END


-- Es sollen  Buchungsarten für eine Freizeit aufgerufen werden - ohne Kostenvoranschläge (Verarbeitung eines Betrags aus der Umsatzliste)
IF	@intAufrufart = 6
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_Kostenvoranschlag = 0
			AND	BUA_PersFZ = 0
			AND (BUA_ID > @intAusgabe OR @intAusgabe IS NULL)
			AND (BUA_ID < @intEinnahme OR @intEinnahme IS NULL)
	RETURN
	END


-- Es sollen alle Buchungsarten aufgerufen werden
IF	@intAufrufart = 7
	BEGIN
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		(BUA_ID > @intAusgabe OR @intAusgabe IS NULL)
			AND (BUA_ID < @intEinnahme OR @intEinnahme IS NULL)
	RETURN
	END


-- Es soll genau die passende Buchungsart herausgesucht werden
IF	@intAufrufart = 8
	BEGIN
	SET @intBUA_ID = (SELECT BUA_ID FROM dbo.Buchungen WHERE BU_ID=@intBU_ID)
	
	SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
	FROM		dbo.Buchungsart
	WHERE		BUA_ID = @intBUA_ID
	RETURN
	END

	
-- Es sollen die Buchungsarten für Freizeitanmeldungen mit den TN-Gebühren herausgesucht werden
IF	@intAufrufart = 9
	BEGIN

	SET @bStorniert =	(	SELECT	PersFZ_Stornierung
							FROM	dbo.PersFZ
							WHERE	PersFZ_ID = @intID)


	IF	@bStorniert = 0
		BEGIN
		SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
		FROM		dbo.Buchungsart
		WHERE		BUA_PersFZ = 1
				AND	BUA_ID NOT IN (13, 53)
		RETURN
		END

	IF	@bStorniert = 1
		BEGIN
		SELECT		BUA_ID, BUA_Titel, BUA_Wert, BUA_Titelübernahme
		FROM		dbo.Buchungsart
		WHERE		BUA_ID IN (13, 53, 111, 113)
		RETURN
		END
	
	END




RETURN







GO
