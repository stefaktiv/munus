USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Text_zu_Binär]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Text_zu_Binär] (@strEingabetext NVARCHAR(MAX))

RETURNS NVARCHAR(MAX)

AS

BEGIN


DECLARE @strTemp					NVARCHAR(255) = ''
DECLARE @strAusgabe					NVARCHAR(MAX) = ''
DECLARE @intAktuelles_Zeichen		INT = 0
DECLARE @intFehlende_Nullen			INT = 0


WHILE	@intAktuelles_Zeichen < LEN(@strEingabetext)
		BEGIN
		
		--Zeiger um ein Zeichen hochsetzen
		SELECT @intAktuelles_Zeichen = @intAktuelles_Zeichen + 1

		--Aktuelles Zeichen in binär umwandeln
		SELECT @strTemp = ''
		SELECT @strTemp = dbo.Dezimal_zu_Binär(ASCII(SUBSTRING(@strEingabetext, @intAktuelles_Zeichen, 1)))

		--Für jedes Zeichen muss das Ergebnis auf 8 Stellen mit Nullen aufgefüllt werden
		SET @intFehlende_Nullen = 0
		SET @intFehlende_Nullen = 8 - LEN(@strTemp)
		SELECT @strAusgabe = @strAusgabe + REPLICATE('0', @intFehlende_Nullen) + @strTemp

		END


RETURN @strAusgabe

END
GO
