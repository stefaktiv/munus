USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_VER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Aufrufart 1: nur übergebene Werte ändern (NULL = unverändert)
-- Aufrufart 2: alle Werte übernehmen, wie sie im Verband Menü stehen (VER_Zusatz nur, wenn übergeben)
CREATE PROCEDURE [dbo].[Prod_Update_VER]

    @intVER_ID					int				= 0,
    @strVER_Name				nvarchar(50)	= NULL,
    @strVER_Kürzel				nvarchar(5)		= NULL,
    @strVER_Homepage			nvarchar(100)	= NULL,
    @strVER_Zusatz				nvarchar(255)	= NULL,
    @intVER_Art					int				= NULL,
    @bVER_Zentralaustausch		bit				= NULL,
    @intBenutzer_ID			int	= NULL,
    @intAufrufart				int				= 1

AS

SET NOCOUNT ON

IF  @intVER_ID = 0
    RETURN


IF	@intAufrufart = 1

	UPDATE	Verbände
	SET		VER_Name				= COALESCE(@strVER_Name, VER_Name), 
			VER_Kürzel				= COALESCE(@strVER_Kürzel, VER_Kürzel), 
			VER_Homepage			= COALESCE(@strVER_Homepage, VER_Homepage), 
			VER_Zusatz				= COALESCE(@strVER_Zusatz, VER_Zusatz), 
			VER_Art					= COALESCE(@intVER_Art, VER_Art), 
			VER_Zentralaustausch	= COALESCE(@bVER_Zentralaustausch, VER_Zentralaustausch), 
			VER_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			VER_geändert_durch		= @intBenutzer_ID 
	WHERE	VER_ID = @intVER_ID

	ELSE

	UPDATE	Verbände
	SET		VER_Name				= @strVER_Name, 
			VER_Kürzel				= @strVER_Kürzel, 
			VER_Homepage			= @strVER_Homepage, 
			VER_Zusatz				= COALESCE(@strVER_Zusatz, VER_Zusatz), 
			VER_Art					= @intVER_Art, 
			VER_Zentralaustausch	= ISNULL(@bVER_Zentralaustausch, 1), 
			VER_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			VER_geändert_durch		= @intBenutzer_ID 
	WHERE	VER_ID = @intVER_ID


SELECT @@ROWCOUNT AS Treffer


RETURN

GO
