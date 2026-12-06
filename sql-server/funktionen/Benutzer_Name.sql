USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Benutzer_Name]    Skriptdatum: 29.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Benutzer_Name] (@intBenutzer_ID int)

RETURNS NVARCHAR(101)

AS

BEGIN

-- Liefert "Vorname Nachname" zu einer Benutzer-ID.
-- Die Spalten *_angelegt_durch, *_geändert_durch und die Benutzerspalten der Logtabellen
-- speichern seit dem 29.11.2026 die Benutzer-ID; für Anzeige und Berichte wird der Name
-- hier gebildet. Unbekannte oder fehlende IDs ergeben NULL.
RETURN (	SELECT	LTRIM(RTRIM(ISNULL(Benutzer_Vorname, '') + ' ' + ISNULL(Benutzer_Nachname, '')))
			FROM	dbo.Benutzer
			WHERE	Benutzer_ID = @intBenutzer_ID	)

END
GO
