USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersVER]

    @intPersVER_ID							int				= 0,
    @intVER_ID								int				= NULL,
    @intPers_ID								int				= NULL,
    @strPersVER_Arbeitsbereich					nvarchar(50)	= NULL,
    @strPersVER_Funktion					nvarchar(50)	= NULL,
    @bPersVER_Vorstand						bit				= NULL,
    @bPersVER_Hauptamtlich					bit				= NULL,
    @intPersVER_Hauptamtlich_Stundenzahl	int				= NULL,
    @bPersVER_aktuell						bit				= NULL,
    @dPersVER_aktuell_seit					datetime		= NULL,
    @bPersVER_inaktuell						bit				= NULL,
    @dPersVER_inaktuell_seit				datetime		= NULL,
    @bPersVER_gewählt						bit				= NULL,
    @dPersVER_letzte_Wahl					datetime		= NULL,
	@intBenutzer_ID							int				= 0,
	@intAufrufart							int				= 1


AS  






--Fehler abfangen
IF 	@intPersVER_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.PersVER

	SET		VER_ID								= COALESCE(@intVER_ID, VER_ID), 
			Pers_ID								= COALESCE(@intPers_ID, Pers_ID), 
			PersVER_Arbeitsbereich					= COALESCE(@strPersVER_Arbeitsbereich, PersVER_Arbeitsbereich), 
			PersVER_Funktion					= COALESCE(@strPersVER_Funktion, PersVER_Funktion), 
			PersVER_Vorstand					= COALESCE(@bPersVER_Vorstand, PersVER_Vorstand), 
			PersVER_Hauptamtlich				= COALESCE(@bPersVER_Hauptamtlich, PersVER_Hauptamtlich), 
			PersVER_Hauptamtlich_Stundenzahl	= COALESCE(@intPersVER_Hauptamtlich_Stundenzahl, PersVER_Hauptamtlich_Stundenzahl), 
			PersVER_aktuell						= COALESCE(@bPersVER_aktuell, PersVER_aktuell), 
			PersVER_aktuell_seit				= COALESCE(@dPersVER_aktuell_seit, PersVER_aktuell_seit), 
			PersVER_inaktuell					= COALESCE(@bPersVER_inaktuell, PersVER_inaktuell), 
			PersVER_inaktuell_seit				= COALESCE(@dPersVER_inaktuell_seit, PersVER_inaktuell_seit), 
			PersVER_gewählt						= COALESCE(@bPersVER_gewählt, PersVER_gewählt), 
			PersVER_letzte_Wahl					= COALESCE(@dPersVER_letzte_Wahl, PersVER_letzte_Wahl), 
			PersVER_letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			PersVER_geändert_durch				= @intBenutzer_ID 

	WHERE	PersVER_ID= @intPersVER_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.PersVER

	SET		VER_ID								= @intVER_ID,  
			Pers_ID								= @intPers_ID,  
			PersVER_Arbeitsbereich					= @strPersVER_Arbeitsbereich,
			PersVER_Funktion					= @strPersVER_Funktion,  
			PersVER_Vorstand					= @bPersVER_Vorstand,  
			PersVER_Hauptamtlich				= @bPersVER_Hauptamtlich,  
			PersVER_Hauptamtlich_Stundenzahl	= @intPersVER_Hauptamtlich_Stundenzahl,  
			PersVER_aktuell						= @bPersVER_aktuell,  
			PersVER_aktuell_seit				= @dPersVER_aktuell_seit,  
			PersVER_inaktuell					= @bPersVER_inaktuell,  
			PersVER_inaktuell_seit				= @dPersVER_inaktuell_seit,  
			PersVER_gewählt						= @bPersVER_gewählt,  
			PersVER_letzte_Wahl					= @dPersVER_letzte_Wahl,  
			PersVER_letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			PersVER_geändert_durch				= @intBenutzer_ID 

	WHERE	PersVER_ID= @intPersVER_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




GO
