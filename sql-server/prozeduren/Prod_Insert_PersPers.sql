USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersPers]    Skriptdatum: 24.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_PersPers]
		@intPers_ID					int				= NULL,
		@intPers_ID_Bezugsperson	int				= NULL,
		@intPersPers_Beziehung		int				= NULL,
		@strPersPers_Hinweistext	nvarchar(255)	= NULL,
		@bPersPers_inaktuell		bit				= 0,
		@dPersPers_inaktuell_seit	date			= NULL,
		@intBenutzer_ID				int				= NULL,
		@bRückgabeID				bit				= 1
AS
/*****************************************************************************
 * Legt eine Beziehung zwischen zwei Personen an, immer als Paar:
 *   Datensatz 1: Person -> Bezugsperson, Wert = Beziehung
 *                ("die Bezugsperson ist <Beziehung> von der Person")
 *   Datensatz 2: Bezugsperson -> Person, Wert = dbo.Beziehung_gedreht(Beziehung)
 * Je Personenpaar gibt es nur eine Beziehung. Hinweistext und Status gelten
 * für beide Datensätze.
 * Rückgabe: PersPers_ID des ersten Datensatzes und eine Meldung;
 *           0, wenn nichts angelegt wurde.
 *****************************************************************************/
SET NOCOUNT ON

DECLARE @intPersPers_ID			int				= 0
DECLARE @strRückmeldung			nvarchar(255)	= N''
DECLARE @intBeziehung_gedreht	int				= dbo.Beziehung_gedreht(@intPersPers_Beziehung)
DECLARE @strHinweistext			nvarchar(255)	= NULLIF(LTRIM(RTRIM(@strPersPers_Hinweistext)), N'')
DECLARE @bInaktuell				bit				= COALESCE(@bPersPers_inaktuell, 0)
DECLARE @dInaktuell_seit		datetime		= NULL
DECLARE @dJetzt					datetime2(7)	= SYSDATETIME()

IF @bInaktuell = 1
	SET @dInaktuell_seit = COALESCE(@dPersPers_inaktuell_seit, CONVERT(date, GETDATE()))

-- Prüfungen
IF		@intPers_ID IS NULL OR @intPers_ID_Bezugsperson IS NULL
	OR	NOT EXISTS (SELECT 1 FROM dbo.Personen WHERE Pers_ID = @intPers_ID)
	OR	NOT EXISTS (SELECT 1 FROM dbo.Personen WHERE Pers_ID = @intPers_ID_Bezugsperson)
	SET @strRückmeldung = N'Die Beziehung wurde nicht angelegt: Eine der beiden Personen ist nicht vorhanden.'

ELSE IF @intPers_ID = @intPers_ID_Bezugsperson
	SET @strRückmeldung = N'Die Beziehung wurde nicht angelegt: Eine Person kann keine Beziehung zu sich selbst haben.'

ELSE IF		@intBeziehung_gedreht IS NULL
		OR	NOT EXISTS (SELECT 1 FROM dbo.Katalogwerte WHERE Kat_Schlüssel = 41 AND Kat_Wert = @intPersPers_Beziehung)
		OR	NOT EXISTS (SELECT 1 FROM dbo.Katalogwerte WHERE Kat_Schlüssel = 41 AND Kat_Wert = @intBeziehung_gedreht)
	SET @strRückmeldung = N'Die Beziehung wurde nicht angelegt: Bitte eine Beziehung auswählen.'

ELSE IF EXISTS (	SELECT	1
					FROM	dbo.PersPers
					WHERE	(Pers_ID = @intPers_ID AND Pers_ID_Bezugsperson = @intPers_ID_Bezugsperson)
						OR	(Pers_ID = @intPers_ID_Bezugsperson AND Pers_ID_Bezugsperson = @intPers_ID)
				)
	SET @strRückmeldung = N'Die Beziehung wurde nicht angelegt: Zwischen diesen beiden Personen besteht bereits eine Beziehung.'

ELSE
	BEGIN
	BEGIN TRY
		BEGIN TRANSACTION

		INSERT INTO dbo.PersPers (	Pers_ID, Pers_ID_Bezugsperson, PersPers_Beziehung, PersPers_Hinweistext,
									PersPers_inaktuell, PersPers_inaktuell_seit, PersPers_Anlagedatum, PersPers_angelegt_durch,
									PersPers_Letzte_Änderung, PersPers_geändert_durch, PersPers_TS)
		VALUES	(	@intPers_ID, @intPers_ID_Bezugsperson, @intPersPers_Beziehung, @strHinweistext,
					@bInaktuell, @dInaktuell_seit, CONVERT(date, GETDATE()), @intBenutzer_ID,
					CONVERT(date, GETDATE()), @intBenutzer_ID, @dJetzt)

		SET @intPersPers_ID = SCOPE_IDENTITY()

		-- Gegenstück: Bezugsperson -> Person mit der gedrehten Beziehung
		INSERT INTO dbo.PersPers (	Pers_ID, Pers_ID_Bezugsperson, PersPers_Beziehung, PersPers_Hinweistext,
									PersPers_inaktuell, PersPers_inaktuell_seit, PersPers_Anlagedatum, PersPers_angelegt_durch,
									PersPers_Letzte_Änderung, PersPers_geändert_durch, PersPers_TS)
		VALUES	(	@intPers_ID_Bezugsperson, @intPers_ID, @intBeziehung_gedreht, @strHinweistext,
					@bInaktuell, @dInaktuell_seit, CONVERT(date, GETDATE()), @intBenutzer_ID,
					CONVERT(date, GETDATE()), @intBenutzer_ID, @dJetzt)

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
		SET @intPersPers_ID = 0
		SET @strRückmeldung = LEFT(N'Fehler beim Anlegen der Beziehung: ' + ERROR_MESSAGE(), 255)
	END CATCH
	END


IF @bRückgabeID = 0
	RETURN @intPersPers_ID

SELECT @intPersPers_ID AS PersPers_ID, @strRückmeldung AS Rückmeldung

RETURN
GO
