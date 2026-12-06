USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Kalender_Serienende]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Kalender_Serienende] 

@intKal_ID		int

AS

-- Endet eine Serie nach einer Anzahl von Terminen (Kal_Seriendauer_Anzahl), wird das Datum
-- des letzten Termins als Kal_Serienende_Datum gespeichert (wie in Outlook). Ausnahmen zählen
-- mit. Aufruf aus Prod_Insert_Kalender und Prod_Update_Kalender; liefert kein Ergebnis.

SET NOCOUNT ON

DECLARE	@intAnzahl		int,
		@intMuster		int,
		@intIntervall	int,
		@dBeginn		date,
		@intMonate		int,
		@dBis			date,
		@dEnde			date

SELECT	@intAnzahl = Kal_Seriendauer_Anzahl,
		@intMuster = Kal_Serienmuster,
		@intIntervall = CASE WHEN ISNULL(Kal_Serienmuster_Anzahl, 0) < 1 THEN 1 ELSE Kal_Serienmuster_Anzahl END,
		@dBeginn = Kal_Beginn_Datum
FROM	dbo.Kalender
WHERE	Kal_ID = @intKal_ID
	AND	Kal_Serie = 1

IF	ISNULL(@intAnzahl, 0) < 1 OR @dBeginn IS NULL
	RETURN

-- Zeitraum, der sicher alle Termine enthält (in Monaten)
SET	@intMonate = CASE	WHEN @intMuster = 10 THEN @intIntervall * @intAnzahl / 28 + 1
						WHEN @intMuster = 20 THEN @intIntervall * @intAnzahl / 4 + 1
						WHEN @intMuster IN (30, 31) THEN @intIntervall * @intAnzahl + 1
						ELSE 12 * @intIntervall * @intAnzahl + 1 END

IF	@intMonate >= DATEDIFF(month, @dBeginn, '99991201')
	SET	@dBis = '99991231'
ELSE
	SET	@dBis = DATEADD(month, @intMonate, @dBeginn)

SET	@dEnde = (	SELECT	Termin_Beginn
				FROM	dbo.Kalender_Serienmuster_Termine(@intKal_ID, @dBeginn, @dBis)
				ORDER BY Termin_Beginn
				OFFSET (@intAnzahl - 1) ROWS FETCH NEXT 1 ROWS ONLY)

UPDATE	dbo.Kalender
SET		Kal_Serienende_Datum = @dEnde
WHERE	Kal_ID = @intKal_ID

RETURN
GO
