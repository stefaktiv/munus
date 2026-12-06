USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_GmdJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_GmdJUR]

	@intGmdJUR_ID							int				= 0,
	@intJUR_ID								int				= NULL,
	@intGmd_ID								int				= NULL,
	@bGmdJUR_ist_Mitglied					bit				= NULL,
	@dGmdJUR_ist_Mitglied_seit				datetime		= NULL,
	@bGmdJUR_Mitgliedschaft_beantragt		bit				= NULL,
	@bGmdJUR_Mitgliedschaft_beendet			bit				= NULL,
	@dGmdJUR_Mitgliedschaft_beendet_seit	datetime		= NULL,
	@bGmdJUR_alleiniger_Vertreter			bit				= NULL,
	@strGmdJUR_weiterere_Vertreter			nvarchar(255)	= NULL,
	@strGmdJUR_Hinweistext					nvarchar(255)	= NULL,
	@intBenutzer_ID							int				= 0,
	@intAufrufart							int				= 1



AS  






--Fehler abfangen
IF 	@intGmdJUR_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.GmdJUR

	SET		JUR_ID								= COALESCE(@intJUR_ID, JUR_ID), 
			Gmd_ID								= COALESCE(@intGmd_ID, Gmd_ID), 
			GmdJUR_ist_Mitglied					= COALESCE(@bGmdJUR_ist_Mitglied, GmdJUR_ist_Mitglied), 
			GmdJUR_ist_Mitglied_seit            = COALESCE(@dGmdJUR_ist_Mitglied_seit, GmdJUR_ist_Mitglied_seit), 
			GmdJUR_Mitgliedschaft_beantragt		= COALESCE(@bGmdJUR_Mitgliedschaft_beantragt, GmdJUR_Mitgliedschaft_beantragt), 
			GmdJUR_Mitgliedschaft_beendet		= COALESCE(@bGmdJUR_Mitgliedschaft_beendet, GmdJUR_Mitgliedschaft_beendet), 
			GmdJUR_Mitgliedschaft_beendet_seit	= COALESCE(@dGmdJUR_Mitgliedschaft_beendet_seit, GmdJUR_Mitgliedschaft_beendet_seit), 
			GmdJUR_alleiniger_Vertreter			= COALESCE(@bGmdJUR_alleiniger_Vertreter, GmdJUR_alleiniger_Vertreter), 
			GmdJUR_weiterere_Vertreter			= COALESCE(@strGmdJUR_weiterere_Vertreter, GmdJUR_weiterere_Vertreter), 
			GmdJUR_Hinweistext					= COALESCE(@strGmdJUR_Hinweistext, GmdJUR_Hinweistext), 
			GmdJUR_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			GmdJUR_geändert_durch				= @intBenutzer_ID 

	WHERE	GmdJUR_ID= @intGmdJUR_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.GmdJUR

	SET		JUR_ID								= @intJUR_ID,  
			Gmd_ID								= @intGmd_ID,  
			GmdJUR_ist_Mitglied					= @bGmdJUR_ist_Mitglied,  
			GmdJUR_ist_Mitglied_seit            = @dGmdJUR_ist_Mitglied_seit,  
			GmdJUR_Mitgliedschaft_beantragt		= @bGmdJUR_Mitgliedschaft_beantragt,  
			GmdJUR_Mitgliedschaft_beendet		= @bGmdJUR_Mitgliedschaft_beendet,  
			GmdJUR_Mitgliedschaft_beendet_seit	= @dGmdJUR_Mitgliedschaft_beendet_seit,  
			GmdJUR_alleiniger_Vertreter			= @bGmdJUR_alleiniger_Vertreter,  
			GmdJUR_weiterere_Vertreter			= @strGmdJUR_weiterere_Vertreter,  
			GmdJUR_Hinweistext					= @strGmdJUR_Hinweistext,  
			GmdJUR_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			GmdJUR_geändert_durch				= @intBenutzer_ID 

	WHERE	GmdJUR_ID= @intGmdJUR_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




GO
