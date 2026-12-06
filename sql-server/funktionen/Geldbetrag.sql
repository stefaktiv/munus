USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Geldbetrag]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE function [dbo].[Geldbetrag] (@Geldbetrag float)

RETURNS nvarchar(30)

AS

BEGIN
    
DECLARE @monZahl as money
DECLARE @txtZahl as nvarchar(255)
 
IF NOT(@Geldbetrag BETWEEN -922337203685477.5808 AND 922337203685477.5807) RETURN ''

SET @monZahl = CONVERT(MONEY, @Geldbetrag)
SET @txtZahl = CONVERT(VARCHAR, @monZahl,1)

SET @txtZahl  = replace(@txtZahl, ',', 'x')
SET @txtZahl  = replace(@txtZahl, '.', ',')
SET @txtZahl  = replace(@txtZahl, 'x', '.')


-- Bereinigung, falls es sich um einen geraden Geldbetrag handelt
IF	(SELECT RIGHT(@txtZahl, 3)) = ',00'
	BEGIN
	SET @txtZahl = (SELECT LEFT(@txtZahl, LEN(@txtZahl) - 3))
	END



RETURN @txtZahl  

END


GO
