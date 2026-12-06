USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[SHA512]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[SHA512] (@strEingabestring VARCHAR(MAX), @strSalt VARCHAR(MAX), @intDurchläufe INT) RETURNS VARCHAR(MAX) WITH SCHEMABINDING

AS

BEGIN

DECLARE @strRückgabewert VARCHAR(MAX)
DECLARE @strTemp VARCHAR(MAX)
DECLARE @intZähler INT = 0



IF	LEN(ISNULL(@strEingabestring,'')) = 0
	RETURN NULL


-- Zuerst den Eingabewert und ggf. noch den SALT-Wert übernehmen
IF	@strSalt IS NOT NULL AND @strSalt <> ''
	BEGIN
	SET @strTemp = @strEingabestring + @strSalt
	END
	ELSE
	BEGIN
	SET @strTemp = @strEingabestring
	END


-- Jetzt die Durchläufe zur Verschlüsselung starten
WHILE	@intZähler < @intDurchläufe
		BEGIN

		SELECT @strRückgabewert = LOWER(CONVERT(VARCHAR(max), HASHBYTES ('SHA2_512', @strTemp) ,2))

		IF	@strSalt IS NOT NULL AND @strSalt <> ''
			BEGIN
			SET @strTemp = @strRückgabewert + @strSalt
			END
			ELSE
			BEGIN
			SET @strTemp = @strRückgabewert
			END

		SET @intZähler = @intZähler + 1
		END



RETURN @strRückgabewert

END




GO
