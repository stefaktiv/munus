USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Konto] 
           
		@strKto_Inhaber			nvarchar(100)		= NULL,
		@strKto_Nr				nvarchar(50)		= NULL,
		@strKto_IBAN			nvarchar(50)		= NULL,
		@strKto_BIC				nvarchar(20)		= NULL,
		@strKto_Bank			nvarchar(100)		= NULL,
		@strKto_Bank_Ort		nvarchar(100)		= NULL,
		@strKto_Bank_Region		nvarchar(50)		= NULL,
		@strKto_BLZ				nvarchar(10)		= NULL,
		@bKto_Barkonto			bit					= 0,
		@bKto_Onlinebanking		bit					= 0,
		@bKto_aktuell			bit					= -1,
		@strKto_Zusatz			nvarchar(255)		= NULL,
		@intBenutzer_ID		int		= NULL,
		@bRückgabeID			bit					= 0,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang

		

AS

SET NOCOUNT ON

DECLARE @intKto_ID	int
DECLARE	@intAnzahl		int



-- Vor dem Einfügen noch die IBAN berechnen, falls nicht übergeben
IF	(LEN(@strKto_IBAN) <> 22 OR @strKto_IBAN IS NULL) AND LEN(@strKto_Nr) > 3 AND LEN(@strKto_BLZ) = 8
	BEGIN
	SELECT @strKto_IBAN = (SELECT [dbo].[IBAN] (@strKto_Nr, @strKto_BLZ) AS IBAN)
	END

-- Vor dem Einfügen noch die BLZ und Kontonummer berechnen, falls nicht übergeben
IF	LEN(@strKto_IBAN) = 22 AND (LEN(@strKto_Nr) < 3 OR @strKto_Nr IS NULL OR LEN(@strKto_BLZ) < 8 OR @strKto_BLZ IS NULL)
	BEGIN
	SELECT	@strKto_BLZ = RIGHT((LEFT(@strKto_IBAN, 12)), 8)
	SELECT	@strKto_Nr	= RIGHT(@strKto_IBAN, 10)
	END

IF	@strKto_BIC IS NULL AND LEN(@strKto_BLZ) = 8
	BEGIN
	SELECT @strKto_BIC = (SELECT Max(Bank_BIC) FROM [Zentraldateien].[dbo].Banken WHERE Bank_BLZ = @strKto_BLZ)
	END


-- Prüfen, ob die BLZ übergeben wurde - falls ja, ggf. Ort und Name der Bank ergänzen
IF	@strKto_BLZ IS NOT NULL AND (@strKto_Bank IS NULL OR @strKto_Bank_Ort IS NULL)
   
	BEGIN

	SET @intAnzahl =	(	SELECT	COUNT(*)
							FROM	[Zentraldateien].[dbo].[Banken]
							WHERE	Bank_BLZ = @strKto_BLZ
						)


	IF @intAnzahl > 0
		
		BEGIN

		SELECT TOP(1)	@strKto_Bank			=	B.Bank_Name,
						@strKto_Bank_Ort		=	B.Bank_Ort,
						@strKto_Bank_Region		=	B.Bank_Ort_Zusatz,
						@strKto_BIC				=	B.Bank_BIC

		FROM			[Zentraldateien].[dbo].[Banken] as B
	
		WHERE			Bank_BLZ = @strKto_BLZ

		END

	END





INSERT INTO Konten (	Kto_Inhaber,
						Kto_Nr, 
						Kto_IBAN, 
						Kto_BIC, 
						Kto_Bank, 
						Kto_Bank_Ort, 
						Kto_Bank_Region, 
						Kto_BLZ, 
						Kto_Barkonto,
						Kto_Onlinebanking,
						Kto_aktuell,
						Kto_Zusatz, 
						Kto_Anlagedatum, 
						Kto_angelegt_durch, 
						Kto_Letzte_Änderung, 
						Kto_geändert_durch, Kto_Änderungshinweis)

VALUES				(	[dbo].[ohne_Sternchen](@strKto_Inhaber), 
						[dbo].[ohne_Sternchen](@strKto_Nr), 
						[dbo].[ohne_Sternchen](@strKto_IBAN), 
						[dbo].[ohne_Sternchen](@strKto_BIC), 
						[dbo].[ohne_Sternchen](@strKto_Bank), 
						[dbo].[ohne_Sternchen](@strKto_Bank_Ort),
						[dbo].[ohne_Sternchen](@strKto_Bank_Region), 
						[dbo].[ohne_Sternchen](@strKto_BLZ), 
						@bKto_Barkonto,
						@bKto_Onlinebanking,
						@bKto_aktuell, 
						@strKto_Zusatz,
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, @strÄnderungshinweis
					)


SET @intKto_ID = SCOPE_IDENTITY();


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intKto_ID
	END

	ELSE

	BEGIN
	SELECT @intKto_ID as Kto_ID
	END


RETURN @intKto_ID






GO
