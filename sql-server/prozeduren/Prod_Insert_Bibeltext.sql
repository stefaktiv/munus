USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Bibeltext]    Skriptdatum: 22.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Bibeltext]
    @strBib_Datum				nvarchar(10)        = NULL,		-- JJJJMMTT
    @strBib_Wochentag			nvarchar(15)        = NULL,
    @strBib_Sonntag				nvarchar(100)       = NULL,
    @strBib_Vers				nvarchar(30)        = NULL,
    @strBib_Text				nvarchar(500)       = NULL,
    @strBib_Vers2				nvarchar(30)        = NULL,
    @strBib_Text2				nvarchar(500)       = NULL,
    @intBenutzer_ID			int		= NULL
AS
-- Trägt einen Bibeltext ein. Ein vorhandener Eintrag für dasselbe Datum wird ersetzt.
-- Rückgabe: Bib_ID (0, wenn das Datum ungültig ist)
SET NOCOUNT ON

DECLARE @dDatum date = TRY_CONVERT(date, @strBib_Datum, 112)

IF @dDatum IS NULL
	BEGIN
	SELECT 0 AS Bib_ID
	RETURN
	END

DELETE FROM [Zentraldateien].dbo.Bibeltexte WHERE Bib_Datum = @dDatum

INSERT INTO [Zentraldateien].dbo.Bibeltexte	(	Bib_Datum, Bib_Wochentag, Bib_Sonntag, Bib_Vers, Bib_Text, Bib_Vers2, Bib_Text2 )
VALUES										(	@dDatum,
												NULLIF(@strBib_Wochentag, ''),
												NULLIF(@strBib_Sonntag, ''),
												NULLIF(@strBib_Vers, ''),
												NULLIF(@strBib_Text, ''),
												NULLIF(@strBib_Vers2, ''),
												NULLIF(@strBib_Text2, '') )

SELECT CAST(SCOPE_IDENTITY() AS int) AS Bib_ID
RETURN
GO
