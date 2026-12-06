USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersPers]    Skriptdatum: 24.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Delete_PersPers]
		@intPersPers_ID			int
AS
/*****************************************************************************
 * Löscht eine Beziehung zwischen zwei Personen mit ihrem Gegenstück.
 * Rückgabe: Anzahl der gelöschten Datensätze und eine Meldung.
 *****************************************************************************/
SET NOCOUNT ON

DECLARE @intPers_ID					int				= NULL
DECLARE @intPers_ID_Bezugsperson	int				= NULL
DECLARE @intAnzahl					int				= 0
DECLARE @strRückmeldung				nvarchar(255)	= N''

-- IDs der betroffenen Personen holen
SELECT	@intPers_ID					= Pers_ID,
		@intPers_ID_Bezugsperson	= Pers_ID_Bezugsperson
FROM	dbo.PersPers
WHERE	PersPers_ID = @intPersPers_ID

IF @intPers_ID IS NULL
	SET @strRückmeldung = N'Die Beziehung ist nicht mehr vorhanden.'

ELSE
	BEGIN
	BEGIN TRY
		BEGIN TRANSACTION

		-- Beide Richtungen löschen
		DELETE
		FROM	dbo.PersPers
		WHERE	(Pers_ID = @intPers_ID AND Pers_ID_Bezugsperson = @intPers_ID_Bezugsperson)
			OR	(Pers_ID = @intPers_ID_Bezugsperson AND Pers_ID_Bezugsperson = @intPers_ID)

		SET @intAnzahl = @@ROWCOUNT

		COMMIT TRANSACTION
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
		SET @intAnzahl = 0
		SET @strRückmeldung = LEFT(N'Fehler beim Löschen der Beziehung: ' + ERROR_MESSAGE(), 255)
	END CATCH
	END


SELECT @intAnzahl AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung

RETURN
GO
