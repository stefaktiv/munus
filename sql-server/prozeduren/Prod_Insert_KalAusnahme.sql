USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_KalAusnahme]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_KalAusnahme] 

@intKal_ID			int,
@dKalAus_Datum		date,
@intBenutzer_ID		int		= NULL,
@intErsatz_Kal_ID	int		= NULL,
@bEinzeltermin		bit		= 1

AS

-- Löst einen Termin aus einer Serie heraus: Er wird als Einzeltermin angelegt (gleiche Daten,
-- Personen werden mit übernommen) und in der Serie als Ausnahme vermerkt. Der Einzeltermin
-- lässt sich danach ändern oder löschen, ohne die Serie zu berühren.
-- Rückgabe: Kal_ID des Einzeltermins (0, falls die Serie an diesem Tag keinen Termin hat).
-- @bEinzeltermin = 0 (Outlookimport): nur die Ausnahme vermerken, ohne Einzeltermin
-- (@intErsatz_Kal_ID NULL: Termin fällt aus) oder mit einem schon angelegten Einzeltermin
-- (@intErsatz_Kal_ID); Rückgabe dann die KalAus_ID.

SET NOCOUNT ON

DECLARE	@intNeu		int

-- Hat die Serie an diesem Tag einen Termin (und ist er noch nicht herausgelöst)?
IF	NOT EXISTS (SELECT 1 FROM dbo.Kalender_Serientermine(@dKalAus_Datum, @dKalAus_Datum)
				WHERE Kal_ID = @intKal_ID AND Termin_Beginn = @dKalAus_Datum)
	BEGIN
	SELECT 0 AS Kal_ID
	RETURN
	END

IF	ISNULL(@bEinzeltermin, 1) = 0
	BEGIN
	INSERT INTO dbo.KalAusnahme (Kal_ID, KalAus_Datum, KalAus_Ersatz_Kal_ID, KalAus_Anlagedatum, KalAus_angelegt_durch)
	VALUES	(@intKal_ID, @dKalAus_Datum, @intErsatz_Kal_ID, GETDATE(), @intBenutzer_ID)
	SELECT CAST(SCOPE_IDENTITY() AS int) AS KalAus_ID
	RETURN
	END

BEGIN TRANSACTION

INSERT INTO dbo.Kalender (Kal_UID, Kal_Titel, Kal_Typ, Kal_Ort, Kal_Beginn_Datum, Kal_Beginn_Zeit, Kal_Ende_Datum,
						Kal_Ende_Zeit, Kal_Ganzer_Tag, Kal_unscharf, Kal_Serie, Kal_Beschreibung, Kal_aktuell,
						Kal_Anlagedatum, Kal_angelegt_durch, Kal_Letzte_Änderung, Kal_geändert_durch)
SELECT	N'', Kal_Titel, Kal_Typ, Kal_Ort, @dKalAus_Datum, Kal_Beginn_Zeit,
		DATEADD(day, CASE WHEN Kal_Ende_Datum > Kal_Beginn_Datum THEN DATEDIFF(day, Kal_Beginn_Datum, Kal_Ende_Datum) ELSE 0 END, @dKalAus_Datum),
		Kal_Ende_Zeit, Kal_Ganzer_Tag, Kal_unscharf, 0, Kal_Beschreibung, 1,
		CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID
FROM	dbo.Kalender
WHERE	Kal_ID = @intKal_ID

SET	@intNeu = SCOPE_IDENTITY()

INSERT INTO dbo.KalAusnahme (Kal_ID, KalAus_Datum, KalAus_Ersatz_Kal_ID, KalAus_Anlagedatum, KalAus_angelegt_durch)
VALUES	(@intKal_ID, @dKalAus_Datum, @intNeu, GETDATE(), @intBenutzer_ID)

INSERT INTO dbo.KalVerknüpfung (Pers_ID, Kal_ID, KalVer_inaktuell, KalVer_Anlagedatum, KalVer_angelegt_durch,
								KalVer_Letzte_Änderung, KalVer_geändert_durch)
SELECT	Pers_ID, @intNeu, 0, CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID
FROM	dbo.KalVerknüpfung
WHERE	Kal_ID = @intKal_ID
	AND	KalVer_inaktuell = 0
	AND	Pers_ID IS NOT NULL

COMMIT TRANSACTION

SELECT @intNeu AS Kal_ID

RETURN
GO
