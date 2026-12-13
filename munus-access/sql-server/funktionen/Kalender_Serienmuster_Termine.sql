USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Kalender_Serienmuster_Termine]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Kalender_Serienmuster_Termine] (@intKal_ID int, @dVon date, @dBis date)

RETURNS TABLE

AS

-- Rechnet das Muster von Serien in einzelne Termine aus: alle Termine, die zwischen @dVon und
-- @dBis beginnen oder in diesen Zeitraum hineinreichen. @intKal_ID = NULL: alle Serien.
-- Serienende, Ausnahmen und "aktuell" berücksichtigt erst dbo.Kalender_Serientermine; diese
-- Funktion braucht auch die Berechnung des Serienendes aus einer Anzahl von Terminen.
--
-- Serienmuster (Katalog 46), angelehnt an Outlook (RecurrencePattern):
--   10 täglich                 alle <Intervall> Tage
--   20 wöchentlich             alle <Intervall> Wochen an den Wochentagen <Tage>
--   30 monatlich               alle <Intervall> Monate am <Tag>. (zu groß: letzter Tag des Monats)
--   31 monatlich (Wochentag)   alle <Intervall> Monate am <Instanz>. <Wochentag> (5 = letzter)
--   40 jährlich                alle <Intervall> Jahre am <Tag>.<Monat>.
--   41 jährlich (Wochentag)    alle <Intervall> Jahre am <Instanz>. <Wochentag> im <Monat>
-- Wochentage wie in Outlook als Summe: So 1, Mo 2, Di 4, Mi 8, Do 16, Fr 32, Sa 64.
-- Spalten: Kal_Serienmuster (Muster), Kal_Serienmuster_Anzahl (Intervall), Kal_Serienmuster_Tage
-- (Wochentage), Kal_Serie_Tag, Kal_Serie_Monat, Kal_Serie_Instanz. Die Serie beginnt mit
-- Kal_Beginn_Datum; jeder Termin dauert so viele Tage wie der erste (Kal_Ende_Datum).
-- Wochen beginnen am Montag. Der Wochentag wird unabhängig von SET DATEFIRST berechnet
-- (der 07.01.1900 war ein Sonntag).

RETURN

WITH	Z10 AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS Z (n)),

		Serien AS (	SELECT	K.Kal_ID,
							K.Kal_Serienmuster AS Muster,
							K.Kal_Beginn_Datum AS Beginn,
							CASE WHEN ISNULL(K.Kal_Serienmuster_Anzahl, 0) < 1 THEN 1 ELSE K.Kal_Serienmuster_Anzahl END AS Intervall,
							CASE WHEN K.Kal_Ende_Datum > K.Kal_Beginn_Datum
								THEN DATEDIFF(day, K.Kal_Beginn_Datum, K.Kal_Ende_Datum) ELSE 0 END AS Dauer,
							ISNULL(K.Kal_Serienmuster_Tage, 0) AS Wochentage,
							ISNULL(K.Kal_Serie_Tag, DAY(K.Kal_Beginn_Datum)) AS Tag,
							ISNULL(K.Kal_Serie_Monat, MONTH(K.Kal_Beginn_Datum)) AS Monat,
							ISNULL(K.Kal_Serie_Instanz, 1) AS Instanz
					FROM	dbo.Kalender K
					WHERE	K.Kal_Serie = 1
						AND	K.Kal_Beginn_Datum IS NOT NULL
						AND	K.Kal_Serienmuster IN (10, 20, 30, 31, 40, 41)
						AND	(@intKal_ID IS NULL OR K.Kal_ID = @intKal_ID)),

		-- Bezugsdatum und Schrittweite: Tage (10), Wochen ab Montag (20), Monate (30, 31), Jahre (40, 41)
		Basis AS (	SELECT	S.*,
							DATEADD(day, -Dauer, @dVon) AS Fenster_von,
							CASE	WHEN Muster = 10 THEN Beginn
									WHEN Muster = 20 THEN DATEADD(day, -((DATEDIFF(day, '19000107', Beginn) % 7 + 13) % 7), Beginn)
									WHEN Muster IN (30, 31) THEN DATEFROMPARTS(YEAR(Beginn), MONTH(Beginn), 1)
									ELSE DATEFROMPARTS(YEAR(Beginn), CASE WHEN Monat BETWEEN 1 AND 12 THEN Monat ELSE 1 END, 1)
							END AS Bezug,
							CASE	WHEN Muster = 10 THEN Intervall
									WHEN Muster = 20 THEN 7 * Intervall
									WHEN Muster IN (30, 31) THEN Intervall
									ELSE 12 * Intervall
							END AS Schritt
					FROM	Serien S),

		-- Bereich der Perioden, die den Zeitraum berühren können (großzügig, genau gefiltert wird unten)
		Bereich AS (SELECT	B.*,
							CASE WHEN Muster IN (10, 20)
								THEN DATEDIFF(day, Bezug, Fenster_von) / Schritt
								ELSE DATEDIFF(month, Bezug, Fenster_von) / Schritt - 1
							END AS p_von,
							CASE WHEN Muster IN (10, 20)
								THEN DATEDIFF(day, Bezug, @dBis) / Schritt
								ELSE DATEDIFF(month, Bezug, @dBis) / Schritt
							END AS p_bis
					FROM	Basis B),

		-- Perioden p_start ... p_bis; TOP mit ROW_NUMBER erzeugt nur so viele Zahlen wie nötig (höchstens 100000)
		Perioden AS (SELECT	R.*, St.p_start + Z.n AS p
					FROM	Bereich R
							CROSS APPLY (SELECT CASE WHEN R.p_von < 0 THEN 0 ELSE R.p_von END AS p_start) AS St
							CROSS APPLY (SELECT TOP (CASE WHEN R.p_bis < St.p_start THEN 0
														WHEN R.p_bis - St.p_start >= 100000 THEN 100000
														ELSE R.p_bis - St.p_start + 1 END)
												CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS int) AS n
										FROM	Z10 A CROSS JOIN Z10 B CROSS JOIN Z10 C CROSS JOIN Z10 D CROSS JOIN Z10 E) AS Z),

		Kandidaten AS (
					-- täglich
					SELECT	Kal_ID, Beginn, Fenster_von, Dauer, DATEADD(day, p * Schritt, Bezug) AS Termin
					FROM	Perioden WHERE Muster = 10

					UNION ALL

					-- wöchentlich: Wochentage k (0 = Montag ... 6 = Sonntag) mit gesetztem Bit
					SELECT	P.Kal_ID, P.Beginn, P.Fenster_von, P.Dauer, DATEADD(day, P.p * P.Schritt + W.k, P.Bezug)
					FROM	Perioden P
							CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6)) AS W (k)
					WHERE	P.Muster = 20
						AND	(P.Wochentage & POWER(2, (W.k + 1) % 7)) <> 0

					UNION ALL

					-- monatlich und jährlich am Tag
					SELECT	P.Kal_ID, P.Beginn, P.Fenster_von, P.Dauer,
							DATEADD(day, CASE WHEN P.Tag < 1 THEN 0
											WHEN P.Tag > DAY(EOMONTH(M.Monatsanfang)) THEN DAY(EOMONTH(M.Monatsanfang)) - 1
											ELSE P.Tag - 1 END, M.Monatsanfang)
					FROM	Perioden P
							CROSS APPLY (SELECT DATEADD(month, P.p * P.Schritt, P.Bezug) AS Monatsanfang) AS M
					WHERE	P.Muster IN (30, 40)

					UNION ALL

					-- monatlich und jährlich am n-ten bzw. letzten Wochentag
					SELECT	P.Kal_ID, P.Beginn, P.Fenster_von, P.Dauer,
							CASE WHEN P.Instanz BETWEEN 1 AND 4
								THEN DATEADD(day, (T.Ziel - (DATEDIFF(day, '19000107', M.Monatsanfang) % 7 + 7) % 7 + 7) % 7 + 7 * (P.Instanz - 1), M.Monatsanfang)
								ELSE DATEADD(day, -(((DATEDIFF(day, '19000107', EOMONTH(M.Monatsanfang)) % 7 + 7) % 7 - T.Ziel + 7) % 7), EOMONTH(M.Monatsanfang))
							END
					FROM	Perioden P
							CROSS APPLY (SELECT DATEADD(month, P.p * P.Schritt, P.Bezug) AS Monatsanfang) AS M
							CROSS APPLY (SELECT CASE P.Wochentage WHEN 1 THEN 0 WHEN 2 THEN 1 WHEN 4 THEN 2 WHEN 8 THEN 3
														WHEN 16 THEN 4 WHEN 32 THEN 5 WHEN 64 THEN 6 END AS Ziel) AS T
					WHERE	P.Muster IN (31, 41)
						AND	T.Ziel IS NOT NULL
					)

SELECT	Kal_ID, Termin AS Termin_Beginn, DATEADD(day, Dauer, Termin) AS Termin_Ende
FROM	Kandidaten
WHERE	Termin >= Beginn
	AND	Termin >= Fenster_von
	AND	Termin <= @dBis

GO
