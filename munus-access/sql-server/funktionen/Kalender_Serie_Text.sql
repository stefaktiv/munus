USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Kalender_Serie_Text]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[Kalender_Serie_Text] (@intKal_ID int)

RETURNS nvarchar(200)

AS

-- Beschreibt eine Serie in Worten, z. B. "jährlich am 03.12., ab 03.12.1990" oder
-- "alle 2 Wochen am Mo, Do, ab 05.01.2027, 10 Termine". Keine Serie: NULL.
-- Gegenstück in Access: Kalender_Modul.Kalender_Serie_Text

BEGIN

DECLARE	@strText		nvarchar(200),
		@intMuster		int,
		@intIntervall	int,
		@intTage		int,
		@intTag			int,
		@intMonat		int,
		@intInstanz		int,
		@intAnzahl		int,
		@dBeginn		date,
		@dEnde			date,
		@strTage		nvarchar(40),
		@strInstanz		nvarchar(20),
		@strWochentag	nvarchar(20),
		@strMonat		nvarchar(20)

SELECT	@intMuster = Kal_Serienmuster,
		@intIntervall = CASE WHEN ISNULL(Kal_Serienmuster_Anzahl, 0) < 1 THEN 1 ELSE Kal_Serienmuster_Anzahl END,
		@intTage = ISNULL(Kal_Serienmuster_Tage, 0),
		@intTag = ISNULL(Kal_Serie_Tag, DAY(Kal_Beginn_Datum)),
		@intMonat = ISNULL(Kal_Serie_Monat, MONTH(Kal_Beginn_Datum)),
		@intInstanz = ISNULL(Kal_Serie_Instanz, 1),
		@intAnzahl = Kal_Seriendauer_Anzahl,
		@dBeginn = Kal_Beginn_Datum,
		@dEnde = Kal_Serienende_Datum
FROM	dbo.Kalender
WHERE	Kal_ID = @intKal_ID
	AND	Kal_Serie = 1

IF	@intMuster IS NULL
	RETURN NULL


SET	@strTage = STUFF(	CASE WHEN @intTage & 2 <> 0 THEN N', Mo' ELSE N'' END +
						CASE WHEN @intTage & 4 <> 0 THEN N', Di' ELSE N'' END +
						CASE WHEN @intTage & 8 <> 0 THEN N', Mi' ELSE N'' END +
						CASE WHEN @intTage & 16 <> 0 THEN N', Do' ELSE N'' END +
						CASE WHEN @intTage & 32 <> 0 THEN N', Fr' ELSE N'' END +
						CASE WHEN @intTage & 64 <> 0 THEN N', Sa' ELSE N'' END +
						CASE WHEN @intTage & 1 <> 0 THEN N', So' ELSE N'' END, 1, 2, N'')

SET	@strInstanz = CASE @intInstanz WHEN 1 THEN N'1.' WHEN 2 THEN N'2.' WHEN 3 THEN N'3.' WHEN 4 THEN N'4.' ELSE N'letzten' END

SET	@strWochentag = CASE @intTage WHEN 1 THEN N'Sonntag' WHEN 2 THEN N'Montag' WHEN 4 THEN N'Dienstag' WHEN 8 THEN N'Mittwoch'
								WHEN 16 THEN N'Donnerstag' WHEN 32 THEN N'Freitag' WHEN 64 THEN N'Samstag' ELSE N'?' END

SET	@strMonat = CASE @intMonat WHEN 1 THEN N'Januar' WHEN 2 THEN N'Februar' WHEN 3 THEN N'März' WHEN 4 THEN N'April'
								WHEN 5 THEN N'Mai' WHEN 6 THEN N'Juni' WHEN 7 THEN N'Juli' WHEN 8 THEN N'August'
								WHEN 9 THEN N'September' WHEN 10 THEN N'Oktober' WHEN 11 THEN N'November' ELSE N'Dezember' END

SET	@strText = CASE @intMuster
		WHEN 10 THEN CASE WHEN @intIntervall = 1 THEN N'täglich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Tage' END
		WHEN 20 THEN CASE WHEN @intIntervall = 1 THEN N'wöchentlich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Wochen' END
					+ N' am ' + ISNULL(@strTage, N'?')
		WHEN 30 THEN CASE WHEN @intIntervall = 1 THEN N'monatlich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Monate' END
					+ N' am ' + CAST(@intTag AS nvarchar(5)) + N'.'
		WHEN 31 THEN CASE WHEN @intIntervall = 1 THEN N'monatlich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Monate' END
					+ N' am ' + @strInstanz + N' ' + @strWochentag
		WHEN 40 THEN CASE WHEN @intIntervall = 1 THEN N'jährlich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Jahre' END
					+ N' am ' + RIGHT(N'0' + CAST(@intTag AS nvarchar(2)), 2) + N'.' + RIGHT(N'0' + CAST(@intMonat AS nvarchar(2)), 2) + N'.'
		WHEN 41 THEN CASE WHEN @intIntervall = 1 THEN N'jährlich' ELSE N'alle ' + CAST(@intIntervall AS nvarchar(5)) + N' Jahre' END
					+ N' am ' + @strInstanz + N' ' + @strWochentag + N' im ' + @strMonat
		ELSE N'Serie'
		END

SET	@strText = @strText + N', ab ' + CONVERT(nvarchar(10), @dBeginn, 104)

IF	@intAnzahl > 0
	SET	@strText = @strText + N', ' + CAST(@intAnzahl AS nvarchar(5)) + N' Termine'
ELSE IF	@dEnde IS NOT NULL
	SET	@strText = @strText + N', bis ' + CONVERT(nvarchar(10), @dEnde, 104)

RETURN @strText

END
GO
