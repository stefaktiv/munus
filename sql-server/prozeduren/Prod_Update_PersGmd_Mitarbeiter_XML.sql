USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersGmd_Mitarbeiter_XML]    Skriptdatum: 28.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersGmd_Mitarbeiter_XML]
		@intPGMX_ID				int,
		@intAktion				int,				-- 1 = übernehmen, 2 = verwerfen
		@intBenutzer_ID			int
AS
/*****************************************************************************
 * Eine gemeldete Aufgabenänderung übernehmen oder verwerfen.
 *   neue Aufgabe:     wird als Funktion zur Gemeindemitarbeit angelegt (Beginn = Datum der Rückmeldung)
 *   beendete Aufgabe: Funktion wird inaktuell, Ende = gemeldetes Ende
 * Rückgabe: 1 bei Erfolg, sonst 0; dazu eine Meldung.
 *****************************************************************************/
SET NOCOUNT ON

DECLARE @intErgebnis		int				= 0
DECLARE @strRückmeldung		nvarchar(255)	= N''
DECLARE @intÄnderung		int
DECLARE @intStatus			int
DECLARE @intPersGmd_ID		int
DECLARE @intPGMA_ID			int
DECLARE @intArt				int
DECLARE @intFunktion		int
DECLARE @strFreitext		nvarchar(100)
DECLARE @dBeginn			date
DECLARE @dEnde				date

SELECT	@intÄnderung = PGMX_Änderung, @intStatus = PGMX_Status, @intPersGmd_ID = PersGmd_ID, @intPGMA_ID = PGMA_ID,
		@intArt = PGMA_Art, @intFunktion = PGMA_Funktion, @strFreitext = PGMA_Funktion_Freitext,
		@dBeginn = PGMA_Beginn, @dEnde = PGMA_Ende
FROM	dbo.PersGmd_Mitarbeiter_XML
WHERE	PGMX_ID = @intPGMX_ID

IF @intÄnderung IS NULL
	SET @strRückmeldung = N'Die Aufgabenänderung ist nicht mehr vorhanden.'
ELSE IF @intStatus <> 0
	SET @strRückmeldung = N'Die Aufgabenänderung wurde bereits bearbeitet.'
ELSE IF @intAktion NOT IN (1, 2)
	SET @strRückmeldung = N'Unbekannte Aktion.'
ELSE
	BEGIN
	BEGIN TRY
		BEGIN TRANSACTION

		IF @intAktion = 1 AND @intÄnderung = 1
			INSERT INTO dbo.PersGmd_Mitarbeiter (	PersGmd_ID, PGMA_Art, PGMA_Funktion, PGMA_Funktion_Freitext, PGMA_Beginn, PGMA_Ende,
													PGMA_inaktuell, PGMA_Anlagedatum, PGMA_angelegt_durch, PGMA_Letzte_Änderung,
													PGMA_geändert_durch, PGMA_TS)
			VALUES	(	@intPersGmd_ID, CASE WHEN ISNULL(@intArt, 0) = 0 THEN 10 ELSE @intArt END, ISNULL(@intFunktion, 0),
						LEFT(@strFreitext, 50), COALESCE(@dBeginn, CONVERT(date, GETDATE())), NULL,
						0, CONVERT(date, GETDATE()), @intBenutzer_ID, CONVERT(date, GETDATE()), @intBenutzer_ID, SYSDATETIME())

		IF @intAktion = 1 AND @intÄnderung = 2
			BEGIN
			UPDATE	dbo.PersGmd_Mitarbeiter
			SET		PGMA_inaktuell			= 1,
					PGMA_Ende				= COALESCE(@dEnde, CONVERT(date, GETDATE())),
					PGMA_Letzte_Änderung	= CONVERT(date, GETDATE()),
					PGMA_geändert_durch		= @intBenutzer_ID,
					PGMA_TS					= SYSDATETIME()
			WHERE	PGMA_ID = @intPGMA_ID
				AND	PersGmd_ID = @intPersGmd_ID
			IF @@ROWCOUNT = 0
				RAISERROR (N'Die Funktion zur Gemeindemitarbeit ist in der Datenbank nicht mehr vorhanden.', 16, 1)
			END

		UPDATE	dbo.PersGmd_Mitarbeiter_XML
		SET		PGMX_Status				= @intAktion,
				PGMX_bearbeitet_am		= GETDATE(),
				PGMX_bearbeitet_durch	= @intBenutzer_ID
		WHERE	PGMX_ID = @intPGMX_ID

		COMMIT TRANSACTION
		SET @intErgebnis = 1
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
		SET @intErgebnis = 0
		SET @strRückmeldung = LEFT(ERROR_MESSAGE(), 255)
	END CATCH
	END

SELECT @intErgebnis AS Ergebnis, @strRückmeldung AS Rückmeldung

RETURN
GO
