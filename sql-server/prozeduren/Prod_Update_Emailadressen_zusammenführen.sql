USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Emailadressen_zusammenführen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_Emailadressen_zusammenführen]

    @intEmail_ID_bleibt				int				= NULL,
	@intEmail_ID_löschen			int				= NULL,
    @intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON


DECLARE @bEmail_Newslettersperre						bit
DECLARE	@bEmail_Sperre_Mitarbeiteraktualisierung		bit
DECLARE	@bEmail_Sperre_Geburtstagsmails					bit
DECLARE	@strRückmeldung									nvarchar(250)
DECLARE @intTreffer										int



-- Zuerst einmal die Newslettersperren übernehmen
SELECT	@bEmail_Newslettersperre					=	Email_Newslettersperre,
		@bEmail_Sperre_Mitarbeiteraktualisierung	=	Email_Sperre_Mitarbeiteraktualisierung,
		@bEmail_Sperre_Geburtstagsmails				=	Email_Sperre_Geburtstagsmails
FROM	Emailadressen
WHERE	Email_ID = @intEmail_ID_löschen


-- Nur die aktiven Newslettersperren bleiben bestehen
IF	@bEmail_Newslettersperre <> 0 OR @bEmail_Sperre_Mitarbeiteraktualisierung <> 0 OR @bEmail_Sperre_Geburtstagsmails <> 0
	SET @strRückmeldung = 'Eine Newslettersperre der alten E-Mailadresse wurde auf die Neue übertragen'

IF	@bEmail_Newslettersperre = 0
	SET @bEmail_Newslettersperre = NULL

IF	@bEmail_Sperre_Mitarbeiteraktualisierung = 0
	SET @bEmail_Sperre_Mitarbeiteraktualisierung = NULL

IF	@bEmail_Sperre_Geburtstagsmails = 0
	SET @bEmail_Sperre_Geburtstagsmails = NULL




-- Dann alle Verknüpfungen der zu löschenden ID anpassen
UPDATE	PersEmail

SET		Email_ID = @intEmail_ID_bleibt,
		PersEmail_Hinweistext			= PersEmail_Hinweistext + CHAR(13) + CHAR(10) + 'E-Mailadressen zusammengeführt - alte Email_ID: ' + CONVERT(nvarchar, Email_ID) + ')',
		PersEmail_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		PersEmail_geändert_durch		= @intBenutzer_ID,
		PersEmail_Änderungshinweis = NULL

WHERE	Email_ID = @intEmail_ID_löschen



-- Jetzt alle Newsletterabos umtragen
UPDATE	EmailNL
SET		Email_ID				=	@intEmail_ID_bleibt,
		EmailNL_Hinweistext		=	EmailNL_Hinweistext + CHAR(13) + CHAR(10) + 'E-Mailadressen zusammengeführt - alte Email_ID: ' + CONVERT(nvarchar, Email_ID) + ')',
		EmailNL_Letzte_Änderung	=	CONVERT(DATE, GETDATE()), 
		EmailNL_geändert_durch	=	@intBenutzer_ID
WHERE	Email_ID = @intEmail_ID_löschen



-- Jetzt die ungültig gewordene E-Mailadresse löschen
DELETE FROM Emailadressen
WHERE Email_ID = @intEmail_ID_löschen



-- Jetzt die gültige E-Mailadresse updaten, dabei Newslettersperren der vorherigen E-Mailadresse berücksichtigen
UPDATE	Emailadressen
SET		Email_Newslettersperre					=	COALESCE(@bEmail_Newslettersperre, Email_Newslettersperre),
		Email_Sperre_Mitarbeiteraktualisierung	=	COALESCE(@bEmail_Sperre_Mitarbeiteraktualisierung, Email_Sperre_Mitarbeiteraktualisierung),
		Email_Sperre_Geburtstagsmails			=	COALESCE(@bEmail_Sperre_Geburtstagsmails, Email_Sperre_Geburtstagsmails),
		Email_Hinweistext						=	Email_Hinweistext + CHAR(13) + CHAR(10) + 'E-Mailadressen zusammengeführt - alte Email_ID: ' + CONVERT(nvarchar, Email_ID) + ')',
		Email_Letzte_Änderung					=	CONVERT(DATE, GETDATE()), 
		Email_geändert_durch					=	@intBenutzer_ID,
		Email_Änderungshinweis = NULL
WHERE	Email_ID = @intEmail_ID_bleibt


SET @intTreffer = @@ROWCOUNT


-- Rückgabe mit oder ohne Hinweis
IF	@strRückmeldung IS NULL
	BEGIN
	SELECT @intTreffer AS Treffer
	END
	ELSE
	BEGIN
	SELECT @intTreffer AS Treffer, @strRückmeldung AS Rückmeldung
	END



RETURN



GO
