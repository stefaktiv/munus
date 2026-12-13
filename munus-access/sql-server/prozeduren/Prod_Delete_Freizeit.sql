USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Freizeit]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Delete_Freizeit] 
           
		@intFZ_ID			int,
		@bRückgabeID		bit			= 0
		

AS

DECLARE @intGelöschteZeilen	int
DECLARE @strRückmeldung		varchar(250)


SET @strRückmeldung = ''


SET NOCOUNT ON


-- Erst einmal die Buchhaltungsdaten umschreiben
UPDATE	Buchungen
SET		FZ_ID = NULL
WHERE	FZ_ID = @intFZ_ID


-- Alle Gruppenanmeldungen, Workshops und Raumangaben löschen
DELETE	FROM PersFZRes 
		WHERE PersFZRes_ID IN (	SELECT	PersFZRes_ID
								FROM	PersFZRes	PFR
										INNER JOIN
										PersFZ		PF	ON PF.PersFZ_ID = PFR.PersFZ_ID
								WHERE	PF.FZ_ID = @intFZ_ID)

-- Dann alle Logfiles zu Anmeldungen löschen
DELETE	FROM LogPersFZ 
		WHERE LogPersFZ_ID IN (	SELECT	LogPersFZ_ID
								FROM	LogPersFZ	LPF
										INNER JOIN
										PersFZ		PF	ON PF.PersFZ_ID = LPF.PersFZ_ID
								WHERE	PF.FZ_ID = @intFZ_ID)

-- Dann alle Anmeldungen selbst löschen
DELETE	FROM PersFZ WHERE FZ_ID = @intFZ_ID

-- Dann alle Workshops, Gruppen und Raumangaben der Freizeit löschen
DELETE	FROM Ressourcen WHERE FZ_ID = @intFZ_ID

-- Zuletzt noch die Freizeit selbst löschen
DELETE	FROM Freizeiten WHERE FZ_ID=@intFZ_ID

SET @intGelöschteZeilen = @@ROWCOUNT


-- Ergebnis zurückgeben
IF	@bRückgabeID = 1
	BEGIN
	IF	@strRückmeldung <> ''
		BEGIN
		SELECT @intGelöschteZeilen AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung
		END
		ELSE
		BEGIN
		SELECT @intGelöschteZeilen AS Gelöschte_Zeilen
		END
	RETURN
	END

	ELSE

	BEGIN
	RETURN @intGelöschteZeilen
	END



RETURN









GO
