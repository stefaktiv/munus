USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Kopie_Katalogwerte_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Kopie_Katalogwerte_Zentral]

	@intKat_ID_Quelle			int				= NULL,
	@strBenutzername			nvarchar(100)	= NULL

-- Kopiert einen Katalogwert aus der Vorlage-Datenbank (Mandanten.Mand_Vorlage = 1)
-- in die Katalogwerte der Zentraldatei und gibt die neue Kat_ID zurück.

AS

SET NOCOUNT ON


DECLARE		@intKat_ID_Ziel			int
DECLARE		@intKat_Schlüssel		int
DECLARE		@intKat_Wert			int
DECLARE		@strKat_Kürzel			nvarchar(20)
DECLARE		@strKat_Klartext		nvarchar(255)
DECLARE		@strKat_Beschreibung	nvarchar(MAX)
DECLARE		@bKat_nicht_löschbar	bit
DECLARE		@strVorlage				sysname
DECLARE		@SQL					nvarchar(MAX)


SELECT	TOP 1 @strVorlage = Mand_Datenbank
FROM	[dbo].[Mandanten]
WHERE	Mand_Vorlage = 1 AND Mand_aktiv = 1
ORDER BY Mand_ID

IF @strVorlage IS NULL
	BEGIN
	RAISERROR(N'In der Tabelle Mandanten ist keine Vorlage-Datenbank (Mand_Vorlage = 1) eingetragen.', 16, 1)
	RETURN
	END


SET @SQL = N'SELECT @Schlüssel = Kat_Schlüssel, @Wert = Kat_Wert, @Kürzel = Kat_Kürzel, @Klartext = Kat_Klartext, ' +
		   N'@Beschreibung = Kat_Beschreibung, @nicht_löschbar = Kat_nicht_löschbar ' +
		   N'FROM ' + QUOTENAME(@strVorlage) + N'.dbo.Katalogwerte WHERE Kat_ID = @ID'
EXEC sp_executesql @SQL,
		N'@ID int, @Schlüssel int OUTPUT, @Wert int OUTPUT, @Kürzel nvarchar(20) OUTPUT, @Klartext nvarchar(255) OUTPUT, @Beschreibung nvarchar(MAX) OUTPUT, @nicht_löschbar bit OUTPUT',
		@ID = @intKat_ID_Quelle, @Schlüssel = @intKat_Schlüssel OUTPUT, @Wert = @intKat_Wert OUTPUT, @Kürzel = @strKat_Kürzel OUTPUT,
		@Klartext = @strKat_Klartext OUTPUT, @Beschreibung = @strKat_Beschreibung OUTPUT, @nicht_löschbar = @bKat_nicht_löschbar OUTPUT


INSERT INTO		[Zentraldateien].[dbo].[Katalogwerte]	
				
				(	Kat_Schlüssel, 
					Kat_Wert, 
					Kat_Kürzel, 
					Kat_Klartext, 
					Kat_Beschreibung, 
					Kat_nicht_löschbar, 
					Kat_Anlagedatum, 
					Kat_angelegt_durch, 
					Kat_Letzte_Änderung, 
					Kat_geändert_durch
				) 

VALUES			(	@intKat_Schlüssel, 
					@intKat_Wert, 
					@strKat_Kürzel, 
					@strKat_Klartext, 
					@strKat_Beschreibung, 
					ISNULL(@bKat_nicht_löschbar, 0), 
					CONVERT(DATE, GETDATE()), 
					@strBenutzername, 
					CONVERT(DATE, GETDATE()), 
					@strBenutzername
				)



SET @intKat_ID_Ziel = SCOPE_IDENTITY()

SELECT @intKat_ID_Ziel AS KAT_ID



RETURN


GO
