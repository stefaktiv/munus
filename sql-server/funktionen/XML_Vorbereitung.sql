USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[XML_Vorbereitung]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[XML_Vorbereitung] (@strXML XML)

RETURNS XML


AS

BEGIN


DECLARE @strText AS NVARCHAR(MAX)


/* Zuerst einmal Tabulatoren und überflüssige Leerzeichen entfernen */
SET @strText = CAST(@strXML AS NVARCHAR(MAX))

SET @strText = REPLACE(
                       REPLACE(
                               REPLACE(
                                       REPLACE(@strText,'  ',' '+ CHAR(7))
                                       , CHAR(7) + ' ','')
                               , CHAR(7) ,'')
                       , CHAR(9) ,'    ')


/* Ungültige Datumsformate entfernen */
SET @strText = REPLACE(@strText,'0000-00-00','')


/* Ungültige Bit-Formate entfernen */
SET @strText = REPLACE(@strText,'>-1<','>1<')


        
SET @strXML = CONVERT(XML, @strText)


RETURN @strXML

END

GO
