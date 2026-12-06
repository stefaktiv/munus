USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[IBAN]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[IBAN] (@strKontonummer nvarchar(8), @strBLZ nvarchar(10))

RETURNS varchar(22)


AS


BEGIN


DECLARE	@strLändercode nvarchar(2) = 'DE'
DECLARE	@strBLZ_neu nvarchar(30)
DECLARE	@strKontonummer_neu nvarchar(30)
DECLARE	@strIBAN nvarchar(22)
DECLARE	@intTemp numeric(35,0)
DECLARE	@intPrüfziffer numeric(2,0)
DECLARE	@strTemp nvarchar(50)


SET	@strIBAN = NULL

    -- Teile zusammenbauen, ggfs. Leerzeichen entfernen
SET @strBLZ_neu=right('00000000'+replace(@strBLZ,' ',''),8); -- 8-Stellige BLZ
SET @strKontonummer_neu=right('0000000000'+replace(@strKontonummer,' ',''),10); --10-Stellige Kontonummer


-- Berechnung nur durchführen, wenn Kontonummer und BLZ vorhanden und nicht NULL
IF	(isnumeric(@strBLZ_neu)=1) and (isnumeric(@strKontonummer_neu)=1) 
    
	BEGIN

	-- Nummer für Prüfsummenbrechneng erstellen
	-- Ländercode DE + 00 rechts. DE in Zahl umwandeln, 13=D, 14=E 
	SET @strTemp = @strBLZ_neu + @strKontonummer_neu + '131400'
        
	-- Prüfziffer
	SET @intTemp = @strTemp
	SET @intPrüfziffer = 98 - (@intTemp % 97)
        
	-- IBAN zusammensetzen
	SET @strIBAN = @strLändercode + right('0' + cast(@intPrüfziffer as nvarchar),2) + @strBLZ_neu + @strKontonummer_neu

	END



RETURN @strIBAN;


END

GO
