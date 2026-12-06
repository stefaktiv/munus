USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_KalVerknüpfung]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_KalVerknüpfung] 

		@intKalPers_ID				int				= NULL,
		@bKalVer_inaktuell			bit				= NULL,
		@intBenutzer_ID				int				= 0

AS  

-- Schaltet die Verknüpfung einer Person mit einem Kalendereintrag aktuell bzw. inaktuell

IF 	@intBenutzer_ID = 0
	RETURN


UPDATE	dbo.KalVerknüpfung 

SET		KalVer_inaktuell			= COALESCE(@bKalVer_inaktuell, KalVer_inaktuell),
		KalVer_inaktuell_seit		= CASE	WHEN @bKalVer_inaktuell = 1 THEN ISNULL(KalVer_inaktuell_seit, GETDATE())
											WHEN @bKalVer_inaktuell = 0 THEN NULL
											ELSE KalVer_inaktuell_seit END,
		KalVer_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		KalVer_geändert_durch		= @intBenutzer_ID

WHERE	KalPers_ID = @intKalPers_ID


-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl


RETURN
GO
