USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersGmd] 


		@intPersGmd_ID									int				= 0,	--  0
		@intPers_ID										int				= NULL, --  1
		@intGmd_ID										int				= NULL, --  2
		@bPersGmd_Mitglied								bit				= NULL,	--  3
		@dPersGmd_Mitglied_seit							datetime		= NULL, --  4
		@bPersGmd_Freundesliste							bit				= NULL, --  5
		@dPersGmd_Freundesliste_seit					datetime		= NULL, --  6
		@bPersGmd_Dauerbesuch							bit				= NULL, --  7
		@strPersGmd_Link_ZC								nvarchar(50)	= NULL, -- 35
		@dPersGmd_Link_letzte_Abfrage					datetime		= NULL, -- 36
		@intPersGmd_Link_letzte_Abfrage_durch			int	= NULL, -- 37
		@dPersGmd_Link_bestätigt_am						datetime		= NULL, -- 38
		@strPersGmd_Link_bestätigt_IP					nvarchar(20)	= NULL, -- 39
		@dPersGmd_Link_inaktuell_am						datetime		= NULL, -- 40
		@strPersGmd_Link_inaktuell_IP					nvarchar(20)	= NULL, -- 41
		@strPersGmd_Quelle  							nvarchar(250)	= NULL, -- 42
		@strPersGmd_Hinweistext							nvarchar(250)	= NULL, -- 43
		@bPersGmd_inaktuell								bit				= NULL, -- 44
		@dPersGmd_inaktuell_seit						datetime		= NULL, -- 45
		@intBenutzer_ID								int	= 0,	-- 46
		@intAufrufart									int				= 1,	-- 47
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang




AS  


--Fehler abfangen
If @intPersGmd_ID = 0
   RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.PersGmd 

	SET	Pers_ID								= COALESCE(@intPers_ID, Pers_ID),
		Gmd_ID								= COALESCE(@intGmd_ID, Gmd_ID),
		PersGmd_Mitglied					= COALESCE(@bPersGmd_Mitglied, PersGmd_Mitglied),
		PersGmd_Mitglied_seit				= COALESCE(@dPersGmd_Mitglied_seit, PersGmd_Mitglied_seit),
		PersGmd_Freundesliste				= COALESCE(@bPersGmd_Freundesliste, PersGmd_Freundesliste),
		PersGmd_Freundesliste_seit			= COALESCE(@dPersGmd_Freundesliste_seit, PersGmd_Freundesliste_seit),
		PersGmd_Dauerbesuch					= COALESCE(@bPersGmd_Dauerbesuch, PersGmd_Dauerbesuch),
		PersGmd_Link_ZC						= COALESCE(@strPersGmd_Link_ZC, PersGmd_Link_ZC),
		PersGmd_Link_letzte_Abfrage			= COALESCE(@dPersGmd_Link_letzte_Abfrage, PersGmd_Link_letzte_Abfrage),
		PersGmd_Link_letzte_Abfrage_durch	= COALESCE(@intPersGmd_Link_letzte_Abfrage_durch, PersGmd_Link_letzte_Abfrage_durch),
		PersGmd_Link_bestätigt_am			= COALESCE(@dPersGmd_Link_bestätigt_am, PersGmd_Link_bestätigt_am),
		PersGmd_Link_bestätigt_IP			= COALESCE(@strPersGmd_Link_bestätigt_IP, PersGmd_Link_bestätigt_IP),
		PersGmd_Link_inaktuell_am			= COALESCE(@dPersGmd_Link_inaktuell_am, PersGmd_Link_inaktuell_am),
		PersGmd_Link_inaktuell_IP			= COALESCE(@strPersGmd_Link_inaktuell_IP, PersGmd_Link_inaktuell_IP),
		PersGmd_Quelle  					= COALESCE(@strPersGmd_Quelle, PersGmd_Quelle),
		PersGmd_Hinweistext					= COALESCE(@strPersGmd_Hinweistext, PersGmd_Hinweistext),
		PersGmd_inaktuell					= COALESCE(@bPersGmd_inaktuell, PersGmd_inaktuell),
		PersGmd_inaktuell_seit				= COALESCE(@dPersGmd_inaktuell_seit, PersGmd_inaktuell_seit),
		PersGmd_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
		PersGmd_geändert_durch				= COALESCE(@intBenutzer_ID, PersGmd_geändert_durch),
		PersGmd_Änderungshinweis			= @strÄnderungshinweis
	
		WHERE PersGmd_ID = @intPersGmd_ID

		SELECT @@ROWCOUNT AS Treffer

		RETURN

		END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.PersGmd 

	SET	Pers_ID								= @intPers_ID, 
		Gmd_ID								= @intGmd_ID, 
		PersGmd_Mitglied					= @bPersGmd_Mitglied, 
		PersGmd_Mitglied_seit				= @dPersGmd_Mitglied_seit, 
		PersGmd_Freundesliste				= @bPersGmd_Freundesliste, 
		PersGmd_Freundesliste_seit			= @dPersGmd_Freundesliste_seit, 
		PersGmd_Dauerbesuch					= @bPersGmd_Dauerbesuch, 
		PersGmd_Link_ZC						= @strPersGmd_Link_ZC, 
		PersGmd_Link_letzte_Abfrage			= @dPersGmd_Link_letzte_Abfrage, 
		PersGmd_Link_letzte_Abfrage_durch	= @intPersGmd_Link_letzte_Abfrage_durch, 
		PersGmd_Link_bestätigt_am			= @dPersGmd_Link_bestätigt_am, 
		PersGmd_Link_bestätigt_IP			= @strPersGmd_Link_bestätigt_IP, 
		PersGmd_Link_inaktuell_am			= @dPersGmd_Link_inaktuell_am, 
		PersGmd_Link_inaktuell_IP			= @strPersGmd_Link_inaktuell_IP, 
		PersGmd_Quelle  					= @strPersGmd_Quelle, 
		PersGmd_Hinweistext					= @strPersGmd_Hinweistext, 
		PersGmd_inaktuell					= @bPersGmd_inaktuell, 
		PersGmd_inaktuell_seit				= @dPersGmd_inaktuell_seit, 
		PersGmd_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
		PersGmd_geändert_durch				= @intBenutzer_ID,
		PersGmd_Änderungshinweis = @strÄnderungshinweis
	
		WHERE PersGmd_ID = @intPersGmd_ID

		SELECT @@ROWCOUNT AS Treffer

		RETURN

		END



RETURN

GO
