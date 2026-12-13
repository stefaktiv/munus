USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_JUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_JUR]


    @intJUR_ID			int				= NULL,
    @strJUR_Art			nvarchar(50)	= NULL,
    @strJUR_Ort			nvarchar(100)	= NULL,
    @strJUR_Bezirk		nvarchar(50)	= NULL,
    @strJUR_Homepage	nvarchar(255)	= NULL,
    @strJUR_Zusatz		nvarchar(500)	= NULL,
    @bJUR_aktuell		bit				= NULL,
    @intBenutzer_ID	int	= NULL,
	@intAufrufart		int				= 1



AS  


IF  @intJUR_ID = 0
    RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE	dbo.Jugendringe

	SET		JUR_Art					= COALESCE(@strJUR_Art, JUR_Art), 
			JUR_Ort					= COALESCE(@strJUR_Ort, JUR_Ort), 
			JUR_Bezirk				= COALESCE(@strJUR_Bezirk, JUR_Bezirk), 
			JUR_Homepage			= COALESCE(@strJUR_Homepage, JUR_Homepage), 
			JUR_Zusatz				= COALESCE(@strJUR_Zusatz, JUR_Zusatz), 
			JUR_aktuell				= COALESCE(@bJUR_aktuell, JUR_aktuell), 
			JUR_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			JUR_geändert_durch		= @intBenutzer_ID 

	WHERE	JUR_ID= @intJUR_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE	dbo.Jugendringe

	SET		JUR_Art					= @strJUR_Art,
			JUR_Ort					= @strJUR_Ort,
			JUR_Bezirk				= @strJUR_Bezirk,
			JUR_Homepage			= @strJUR_Homepage,
			JUR_Zusatz				= @strJUR_Zusatz,
			JUR_aktuell				= @bJUR_aktuell,
			JUR_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			JUR_geändert_durch		= @intBenutzer_ID 

	WHERE	JUR_ID= @intJUR_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	END




GO
