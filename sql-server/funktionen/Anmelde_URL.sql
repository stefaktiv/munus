USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Anmelde_URL]    neu für Munus ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Setzt den Link zum Anmeldeformular zusammen (ohne Freizeitnummer):
--   - "OA URL online" (DE_Anmeldung_URL_online) mit http:// oder https:// am Anfang
--     wird als volle Adresse verwendet,
--   - sonst wird die "Standard URL" (DE_Online_URL) davorgesetzt,
--   - fehlt ein "?", wird "?fz=" ergänzt; endet die Adresse auf "?", wird "fz=" ergänzt.
-- Dieselbe Regel steht in Access in Freizeiten_Modul.Freizeit_online_stellen.
CREATE FUNCTION [dbo].[Anmelde_URL]
	(
	@strBasis		nvarchar(150),
	@strFormular	nvarchar(255)
	)

RETURNS nvarchar(450)

AS
BEGIN

DECLARE @strURL nvarchar(450) = ISNULL(@strFormular, N'')

IF @strURL NOT LIKE N'http://%' AND @strURL NOT LIKE N'https://%'
	SET @strURL = ISNULL(@strBasis, N'') + @strURL

IF CHARINDEX(N'?', @strURL) = 0
	SET @strURL = @strURL + N'?fz='
ELSE IF RIGHT(@strURL, 1) = N'?'
	SET @strURL = @strURL + N'fz='

RETURN @strURL

END
GO
