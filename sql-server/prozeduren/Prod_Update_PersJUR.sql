USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersJUR]

	@intPersJUR_ID				int				= 0,
	@intPers_ID					int				= NULL,
	@intJUR_ID					int				= NULL,
	@bPersJUR_Hauptamtlich		bit				= NULL,
	@strPersJUR_Funktion		nvarchar(100)	= NULL,
	@bPersJUR_VER_Vertreter		bit				= NULL,
	@bPersJUR_aktuell			bit				= NULL,
	@dPersJUR_Vertreter_seit	datetime		= NULL,
	@dPersJUR_Vertreter_bis		datetime		= NULL,
	@strPersJUR_Zusatz			nvarchar(500)	= NULL,
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1


AS  






--Fehler abfangen
IF 	@intPersJUR_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.PersJUR

	SET		Pers_ID						= COALESCE(@intPers_ID, Pers_ID), 
			JUR_ID						= COALESCE(@intJUR_ID, JUR_ID), 
			PersJUR_Hauptamtlich		= COALESCE(@bPersJUR_Hauptamtlich, PersJUR_Hauptamtlich), 
			PersJUR_Funktion			= COALESCE(@strPersJUR_Funktion, PersJUR_Funktion), 
			PersJUR_VER_Vertreter		= COALESCE(@bPersJUR_VER_Vertreter, PersJUR_VER_Vertreter), 
			PersJUR_aktuell				= COALESCE(@bPersJUR_aktuell, PersJUR_aktuell), 
			PersJUR_Vertreter_seit		= COALESCE(@dPersJUR_Vertreter_seit, PersJUR_Vertreter_seit), 
			PersJUR_Vertreter_bis		= COALESCE(@dPersJUR_Vertreter_bis, PersJUR_Vertreter_bis), 
			PersJUR_Zusatz				= COALESCE(@strPersJUR_Zusatz, PersJUR_Zusatz), 
			PersJUR_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			PersJUR_geändert_durch		= @intBenutzer_ID 
	
	WHERE	PersJUR_ID= @intPersJUR_ID
	
	SELECT @@ROWCOUNT AS Treffer
	
	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.PersJUR

	SET		Pers_ID						= @intPers_ID, 
			JUR_ID						= @intJUR_ID, 
			PersJUR_Hauptamtlich		= @bPersJUR_Hauptamtlich, 
			PersJUR_Funktion			= @strPersJUR_Funktion, 
			PersJUR_VER_Vertreter		= @bPersJUR_VER_Vertreter, 
			PersJUR_aktuell				= @bPersJUR_aktuell, 
			PersJUR_Vertreter_seit		= @dPersJUR_Vertreter_seit, 
			PersJUR_Vertreter_bis		= @dPersJUR_Vertreter_bis, 
			PersJUR_Zusatz				= @strPersJUR_Zusatz, 
			PersJUR_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			PersJUR_geändert_durch		= @intBenutzer_ID 
	
	WHERE	PersJUR_ID= @intPersJUR_ID
	
	SELECT @@ROWCOUNT AS Treffer
	
	RETURN

	END





GO
