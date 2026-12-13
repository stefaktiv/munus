USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Bibeltext]    Skriptdatum: 22.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Bibeltext] 
	@dDatum					date	= NULL,
	@intAufrufart			int		= 1
AS  
-- Ruft den Bibeltext für ein Datum auf (ohne Datum: heute).
-- Gibt es für das Datum keinen eigenen Bibeltext, wird derselbe Tag im Bezugsjahr 2000
-- verwendet (Standardtexte, 2000 ist ein Schaltjahr). Fehlt auch dieser, gibt es kein
-- Ergebnis bzw. einen leeren Text, aber nie einen Fehler.
SET NOCOUNT ON

DECLARE @dTag date = ISNULL(@dDatum, CAST(GETDATE() AS date))

IF NOT EXISTS (SELECT 1 FROM [Zentraldateien].dbo.Bibeltexte WHERE Bib_Datum = @dTag)
	SET @dTag = DATEFROMPARTS(2000, MONTH(@dTag), DAY(@dTag))

-- Alle Angaben zum Bibeltext (ggf. leere Ergebnismenge)
IF	@intAufrufart = 1
	BEGIN
	SELECT	Bib_ID, Bib_Datum, Bib_Wochentag, Bib_Sonntag, Bib_Vers, Bib_Text, Bib_Vers2, Bib_Text2
	FROM	[Zentraldateien].dbo.Bibeltexte
	WHERE	Bib_Datum = @dTag
	RETURN
	END

-- Text mit Stellenangabe in einer Zeile, immer genau ein Ergebnis (ggf. leer)
IF	@intAufrufart = 2
	BEGIN
	SELECT	ISNULL((	SELECT	TOP 1 Bib_Text + ISNULL(' (' + Bib_Vers + ')', '')
						FROM	[Zentraldateien].dbo.Bibeltexte
						WHERE	Bib_Datum = @dTag AND Bib_Text IS NOT NULL), '') AS Bibeltext
	RETURN
	END

RETURN
GO
