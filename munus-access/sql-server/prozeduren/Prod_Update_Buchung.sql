USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Buchung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_Buchung]

	@intBU_ID				int				= 0,
	@intBK_ID				int				= NULL,
	@intFZ_ID				int				= NULL,
	@intPersFZ_ID			int				= NULL,
	@intPers_ID				int				= NULL,
	@intGmd_ID				int				= NULL,
	@intJUR_ID				int				= NULL,
	@intVER_ID				int				= NULL,
	@intOrg_ID				int				= NULL,
	@intRes_ID				int				= NULL,
	@intBUA_ID				int				= NULL,
	@intUms_ID				int				= NULL,
	@intBUS_ID				int				= NULL,
	@dBU_Datum				datetime		= NULL,
	@intBU_Betrag			money			= NULL,
	@strBU_Text				nvarchar(250)	= NULL,
	@strBU_Belegnummer		nvarchar(50)	= NULL,
	@bBU_Beleg_fehlt		bit				= NULL,
	@strBU_Zusatztext		nvarchar(255)	= NULL,
	@bBU_gesperrt			bit				= NULL,
	@intBenutzer_ID		int	= NULL,
	@intAufrufart			int				= 1



AS  



IF  @intBU_ID = 0
    RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Buchungen

	SET	BK_ID				= COALESCE(@intBK_ID, BK_ID), 
		FZ_ID				= COALESCE(@intFZ_ID, FZ_ID), 
		PersFZ_ID			= COALESCE(@intPersFZ_ID, PersFZ_ID), 
		Pers_ID				= COALESCE(@intPers_ID, Pers_ID), 
		Gmd_ID				= COALESCE(@intGmd_ID, Gmd_ID), 
		JUR_ID				= COALESCE(@intJUR_ID, JUR_ID), 
		VER_ID				= COALESCE(@intVER_ID, VER_ID), 
		Org_ID				= COALESCE(@intOrg_ID, Org_ID), 
		Res_ID				= COALESCE(@intRes_ID, Res_ID), 
		BUA_ID				= COALESCE(@intBUA_ID, BUA_ID), 
		Ums_ID				= COALESCE(@intUms_ID, Ums_ID), 
		BUS_ID				= COALESCE(@intBUS_ID, BUS_ID), 
		BU_Datum			= COALESCE(@dBU_Datum, BU_Datum), 
		BU_Betrag			= COALESCE(@intBU_Betrag, BU_Betrag), 
		BU_Text				= COALESCE(@strBU_Text, BU_Text), 
		BU_Belegnummer		= COALESCE(@strBU_Belegnummer, BU_Belegnummer), 
		BU_Beleg_fehlt		= COALESCE(@bBU_Beleg_fehlt, BU_Beleg_fehlt), 
		BU_Zusatztext		= COALESCE(@strBU_Zusatztext, BU_Zusatztext), 
		BU_gesperrt			= COALESCE(@bBU_gesperrt, BU_gesperrt), 
		BU_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BU_geändert_durch	= @intBenutzer_ID 
			
	WHERE BU_ID= @intBU_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Buchungen

	SET	BK_ID				= @intBK_ID,  
		FZ_ID				= @intFZ_ID,  
		PersFZ_ID			= @intPersFZ_ID,  
		Pers_ID				= @intPers_ID,  
		Gmd_ID				= @intGmd_ID, 
		JUR_ID				= @intJUR_ID,  
		VER_ID				= @intVER_ID, 
		Org_ID				= @intOrg_ID, 
		Res_ID				= @intRes_ID,
		BUA_ID				= @intBUA_ID,  
		Ums_ID				= @intUms_ID,
		BUS_ID				= @intBUS_ID,
		BU_Datum			= @dBU_Datum,  
		BU_Betrag			= @intBU_Betrag,  
		BU_Text				= @strBU_Text,  
		BU_Belegnummer		= @strBU_Belegnummer,  
		BU_Beleg_fehlt		= COALESCE(@bBU_Beleg_fehlt, BU_Beleg_fehlt), 
		BU_Zusatztext		= @strBU_Zusatztext,  
		BU_gesperrt			= COALESCE(@bBU_gesperrt, BU_gesperrt), 
		BU_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		BU_geändert_durch	= @intBenutzer_ID 
			
	WHERE BU_ID= @intBU_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




GO
