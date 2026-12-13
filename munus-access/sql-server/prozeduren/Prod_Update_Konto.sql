USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Konto]

    @intKto_ID				int				= 0,
	@intFZ_ID				int				= NULL,
    @strKto_Inhaber			nvarchar(100)	= NULL,
	@strKto_Nr				nvarchar(50)	= NULL,
    @strKto_IBAN			nvarchar(50)	= NULL,
    @strKto_BIC				nvarchar(20)	= NULL,
    @strKto_Bank			nvarchar(100)	= NULL,
    @strKto_Bank_Ort		nvarchar(100)	= NULL,
    @strKto_Bank_Region		nvarchar(50)	= NULL,
    @strKto_BLZ				nvarchar(10)	= NULL,
	@bKto_Barkonto			bit				= NULL,
	@bKto_Onlinebanking		bit				= NULL,
	@bKto_aktuell           bit				= NULL,
    @strKto_Zusatz          nvarchar(255)	= NULL,
    @intBenutzer_ID		int	= NULL,
	@intAufrufart			int				= 1


AS  


DECLARE @strPersKto_TS	datetime2(7)
DECLARE	@intAnzahl		int


SET	@strPersKto_TS = sysdatetime()


IF  @intKto_ID = 0
    RETURN


-- Wenn das Konto inaktuell ist, dann alle Verknüpfungen auch auf inaktuell schalten
IF	@bKto_Aktuell = 0
	BEGIN
	UPDATE	dbo.PersKto
	SET		PersKto_inaktuell			= -1,
			PersKto_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			PersKto_geändert_durch	= @intBenutzer_ID,
			PersKto_Änderungshinweis	= 'Datenbanktrigger - Konto inaktuell',
			PersKto_TS				= @strPersKto_TS
	WHERE	Kto_ID = @intKto_ID
	END



-- Prüfen, ob die BLZ geändert wurde - falls ja, ggf. Ort und Name der Bank ergänzen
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



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Konten

	SET	FZ_ID					= COALESCE(@intFZ_ID, FZ_ID), 
		Kto_Inhaber				= COALESCE(@strKto_Inhaber, Kto_Inhaber),
		Kto_Nr					= COALESCE(@strKto_Nr, Kto_Nr), 
		Kto_IBAN				= COALESCE(@strKto_IBAN, Kto_IBAN), 
		Kto_BIC					= COALESCE(@strKto_BIC, Kto_BIC), 
		Kto_Bank				= COALESCE(@strKto_Bank, Kto_Bank), 
		Kto_Bank_Ort			= COALESCE(@strKto_Bank_Ort, Kto_Bank_Ort), 
		Kto_Bank_Region			= COALESCE(@strKto_Bank_Region, Kto_Bank_Region), 
		Kto_BLZ					= COALESCE(@strKto_BLZ, Kto_BLZ), 
		Kto_Barkonto			= COALESCE(@bKto_Barkonto, Kto_Barkonto), 
		Kto_Onlinebanking		= COALESCE(@bKto_Onlinebanking, Kto_Onlinebanking), 
		Kto_aktuell				= COALESCE(@bKto_aktuell, Kto_aktuell), 
		Kto_Zusatz				= COALESCE(@strKto_Zusatz, Kto_Zusatz), 
		Kto_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		Kto_geändert_durch		= @intBenutzer_ID,
		Kto_Änderungshinweis = NULL 
		
	WHERE Kto_ID= @intKto_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Konten

	SET	@intFZ_ID				= @intFZ_ID,
		Kto_Inhaber				= @strKto_Inhaber,
		Kto_Nr					= @strKto_Nr,
		Kto_IBAN				= @strKto_IBAN,
		Kto_BIC					= @strKto_BIC,
		Kto_Bank				= @strKto_Bank,
		Kto_Bank_Ort			= @strKto_Bank_Ort,
		Kto_Bank_Region			= @strKto_Bank_Region,
		Kto_BLZ					= @strKto_BLZ,
		Kto_Onlinebanking		= @bKto_Onlinebanking, 
		Kto_aktuell				= @bKto_aktuell,
		Kto_Zusatz				= @strKto_Zusatz,
		Kto_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		Kto_geändert_durch		= @intBenutzer_ID,
		Kto_Änderungshinweis = NULL 
		
	WHERE Kto_ID= @intKto_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END





RETURN




GO
