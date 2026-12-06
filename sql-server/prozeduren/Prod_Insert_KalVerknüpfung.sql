USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_KalVerknüpfung]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_KalVerknüpfung] 

		@intKal_ID					int				= NULL,
		@intPers_ID					int				= NULL,
		@intBenutzer_ID				int				= 0,
		@bRückgabeID				bit				= 1

AS  

-- Verknüpft eine Person mit einem Kalendereintrag. Besteht die Verknüpfung schon,
-- wird sie wieder aktuell geschaltet und ihre ID zurückgegeben (keine Doppelten).

SET NOCOUNT ON

DECLARE	@intKalPers_ID			int


IF 	@intBenutzer_ID = 0 OR @intKal_ID IS NULL OR @intPers_ID IS NULL
	RETURN


SELECT	@intKalPers_ID = MIN(KalPers_ID)
FROM	dbo.KalVerknüpfung
WHERE	Kal_ID = @intKal_ID
	AND	Pers_ID = @intPers_ID


IF	@intKalPers_ID IS NOT NULL
	BEGIN
	UPDATE	dbo.KalVerknüpfung
	SET		KalVer_inaktuell		= 0,
			KalVer_inaktuell_seit	= NULL,
			KalVer_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
			KalVer_geändert_durch	= @intBenutzer_ID
	WHERE	KalPers_ID = @intKalPers_ID
		AND	KalVer_inaktuell = 1
	END

ELSE

	BEGIN
	INSERT INTO dbo.KalVerknüpfung (	Kal_ID, 
										Pers_ID, 
										KalVer_inaktuell, 
										KalVer_Anlagedatum, 
										KalVer_angelegt_durch,
										KalVer_Letzte_Änderung, 
										KalVer_geändert_durch
									)

	VALUES							(	@intKal_ID,
										@intPers_ID, 
										0, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID, 
										CONVERT(DATE, GETDATE()), 
										@intBenutzer_ID
									)

	SET  @intKalPers_ID = SCOPE_IDENTITY()
	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intKalPers_ID
	END

	ELSE

	BEGIN
	SELECT @intKalPers_ID AS KalPers_ID
	RETURN
	END

GO
