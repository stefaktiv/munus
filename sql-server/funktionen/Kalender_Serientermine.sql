USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Kalender_Serientermine]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Kalender_Serientermine] (@dVon date, @dBis date)

RETURNS TABLE

AS

-- Termine aller aktuellen Serien zwischen @dVon und @dBis (siehe dbo.Kalender_Serienmuster_Termine),
-- ohne Termine nach dem Serienende und ohne Ausnahmen (ausgefallene oder als Einzeltermin
-- herausgelöste Termine, Tabelle KalAusnahme).

RETURN

SELECT	T.Kal_ID, T.Termin_Beginn, T.Termin_Ende
FROM	dbo.Kalender_Serienmuster_Termine(NULL, @dVon, @dBis) T
		INNER JOIN
		dbo.Kalender K	ON	K.Kal_ID = T.Kal_ID
WHERE	K.Kal_aktuell = 1
	AND	(K.Kal_Serienende_Datum IS NULL OR T.Termin_Beginn <= K.Kal_Serienende_Datum)
	AND	NOT EXISTS (SELECT 1 FROM dbo.KalAusnahme A WHERE A.Kal_ID = T.Kal_ID AND A.KalAus_Datum = T.Termin_Beginn)

GO
