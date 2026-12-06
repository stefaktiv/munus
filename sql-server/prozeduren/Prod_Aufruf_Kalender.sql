USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Kalender]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Kalender] 
           
@intKal_ID		int
		

AS  

-- Datum und Uhrzeit werden als datetime geliefert: date und time(7) kommen über ODBC
-- sonst als Text in Access an (z. B. "2026-12-03" oder "14:30:00.0000000") und lassen
-- sich dort nicht formatieren. Die Uhrzeit wird auf Minuten gekürzt (Datumsteil 01.01.1900).
-- Kal_Serie_Herkunft_ID/_Datum: Einzeltermin, der aus einer Serie herausgelöst wurde.

SELECT	Kal.Kal_ID, Kal_UID, Kal_Titel, Kal_Typ, K45.Kat_Klartext AS Kal_Typ_Klartext, Kal_Ort,
		CAST(Kal_Beginn_Datum AS datetime) AS Kal_Beginn_Datum, 
		CAST(CAST(Kal_Beginn_Zeit AS time(0)) AS datetime) AS Kal_Beginn_Zeit, 
		CAST(Kal_Ende_Datum AS datetime) AS Kal_Ende_Datum, 
		CAST(CAST(Kal_Ende_Zeit AS time(0)) AS datetime) AS Kal_Ende_Zeit, 
		Kal_Ganzer_Tag, Kal_unscharf, Kal_Serie, Kal_Serienmuster, Kal_Serienmuster_Anzahl, Kal_Serienmuster_Tage, Kal_Seriendauer_Anzahl, 
		CAST(Kal_Serienende_Datum AS datetime) AS Kal_Serienende_Datum, 
		Kal_Serie_Tag, Kal_Serie_Monat, Kal_Serie_Instanz, K46.Kat_Klartext AS Kal_Serienmuster_Klartext,
		dbo.Kalender_Serie_Text(Kal.Kal_ID) AS Kal_Serie_Text,
		A.Kal_ID AS Kal_Serie_Herkunft_ID, CAST(A.KalAus_Datum AS datetime) AS Kal_Serie_Herkunft_Datum,
		Kal_Beschreibung, Kal_aktuell, Kal_Anlagedatum, Kal_angelegt_durch, Kal_Letzte_Änderung, Kal_geändert_durch, 
		dbo.Benutzer_Name(Kal_angelegt_durch) AS Kal_angelegt_durch_Klartext,
		dbo.Benutzer_Name(Kal_geändert_durch) AS Kal_geändert_durch_Klartext
			   
FROM	dbo.Kalender Kal

		LEFT OUTER JOIN
		dbo.Katalogwerte K45	ON	K45.Kat_Schlüssel = 45
								AND	K45.Kat_Wert = Kal.Kal_Typ

		LEFT OUTER JOIN
		dbo.Katalogwerte K46	ON	K46.Kat_Schlüssel = 46
								AND	K46.Kat_Wert = Kal.Kal_Serienmuster

		LEFT OUTER JOIN
		dbo.KalAusnahme A		ON	A.KalAus_Ersatz_Kal_ID = Kal.Kal_ID
		   
WHERE	Kal.Kal_ID = @intKal_ID



RETURN



GO
