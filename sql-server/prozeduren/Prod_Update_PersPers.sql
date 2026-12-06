USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersPers]    Skriptdatum: 24.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersPers]
		@intPersPers_ID				int				= 0,
		@intPers_ID					int				= NULL,		-- wird nicht ausgewertet: die Personen eines Paars sind nicht änderbar
		@intPers_ID_Bezugsperson	int				= NULL,		-- wird nicht ausgewertet
		@intPersPers_Beziehung		int				= NULL,
		@strPersPers_Hinweistext	nvarchar(255)	= NULL,
		@bPersPers_inaktuell		bit				= NULL,
		@dPersPers_inaktuell_seit	date			= NULL,
		@intBenutzer_ID				int				= NULL,
		@intAufrufart				int				= 1
AS
/*****************************************************************************
 * Ändert eine Beziehung zwischen zwei Personen; beide Datensätze des Paars
 * werden immer gemeinsam geändert (Gegenstück mit gedrehter Beziehung).
 * Aufrufart 1: nur übergebene Werte (NULL = unverändert), z. B. Umschalten
 *              aktiv/inaktiv aus der Liste
 * Aufrufart 2: vollständige Übernahme aus dem Formular; ein leerer
 *              Hinweistext löscht den Hinweistext
 * "inaktuell seit" wird nur bei inaktiven Beziehungen gesetzt (ohne Angabe:
 * bisheriges Datum bzw. heute).
 * Rückgabe: Anzahl der geänderten Datensätze (2) und eine Meldung.
 *****************************************************************************/
SET NOCOUNT ON

DECLARE @intPers				int				= NULL
DECLARE @intBezugsperson		int				= NULL
DECLARE @intBeziehung			int				= NULL
DECLARE @strHinweistext			nvarchar(255)	= NULL
DECLARE @bInaktuell				bit				= NULL
DECLARE @dInaktuell_seit		datetime		= NULL
DECLARE @intAnzahl				int				= 0
DECLARE @strRückmeldung			nvarchar(255)	= N''
DECLARE @dJetzt					datetime2(7)	= SYSDATETIME()

-- Neue Werte aus dem angegebenen Datensatz und den Parametern bestimmen
SELECT	@intPers			= Pers_ID,
		@intBezugsperson	= Pers_ID_Bezugsperson,
		@intBeziehung		= COALESCE(@intPersPers_Beziehung, PersPers_Beziehung),
		@strHinweistext		= CASE	WHEN @intAufrufart = 2 THEN NULLIF(LTRIM(RTRIM(@strPersPers_Hinweistext)), N'')
									ELSE COALESCE(NULLIF(LTRIM(RTRIM(@strPersPers_Hinweistext)), N''), PersPers_Hinweistext) END,
		@bInaktuell			= COALESCE(@bPersPers_inaktuell, PersPers_inaktuell),
		@dInaktuell_seit	= PersPers_inaktuell_seit
FROM	dbo.PersPers
WHERE	PersPers_ID = @intPersPers_ID

SET @dInaktuell_seit = CASE WHEN @bInaktuell = 1 THEN COALESCE(@dPersPers_inaktuell_seit, @dInaktuell_seit, CONVERT(date, GETDATE())) ELSE NULL END


IF @intPers IS NULL
	SET @strRückmeldung = N'Die Beziehung ist nicht mehr vorhanden.'

ELSE IF		@intPersPers_Beziehung IS NOT NULL
		AND	(		dbo.Beziehung_gedreht(@intPersPers_Beziehung) IS NULL
				OR	NOT EXISTS (SELECT 1 FROM dbo.Katalogwerte WHERE Kat_Schlüssel = 41 AND Kat_Wert = @intPersPers_Beziehung)
			)
	SET @strRückmeldung = N'Die Beziehung wurde nicht geändert: Bitte eine Beziehung auswählen.'

ELSE
	BEGIN
	BEGIN TRY
		BEGIN TRANSACTION

		UPDATE	dbo.PersPers
		SET		PersPers_Beziehung			= CASE	WHEN PersPers_ID = @intPersPers_ID THEN @intBeziehung
													ELSE dbo.Beziehung_gedreht(@intBeziehung) END,
				PersPers_Hinweistext		= @strHinweistext,
				PersPers_inaktuell			= @bInaktuell,
				PersPers_inaktuell_seit		= @dInaktuell_seit,
				PersPers_Letzte_Änderung	= CONVERT(date, GETDATE()),
				PersPers_geändert_durch		= COALESCE(@intBenutzer_ID, PersPers_geändert_durch),
				PersPers_TS					= @dJetzt
		WHERE	(Pers_ID = @intPers AND Pers_ID_Bezugsperson = @intBezugsperson)
			OR	(Pers_ID = @intBezugsperson AND Pers_ID_Bezugsperson = @intPers)

		SET @intAnzahl = @@ROWCOUNT

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
		SET @intAnzahl = 0
		SET @strRückmeldung = LEFT(N'Fehler beim Ändern der Beziehung: ' + ERROR_MESSAGE(), 255)
	END CATCH
	END


-- Anzahl der geänderten Zeilen ausgeben
SELECT @intAnzahl AS Trefferzahl, @strRückmeldung AS Rückmeldung

RETURN
GO
