USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Personen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Personen]

	@intAufrufart				int				= 0,
	@intBenutzer_ID				int				= 0,
	@intVER_ID					int				= 0
	


AS  

SET NOCOUNT ON

DECLARE	@strBenutzername				nvarchar(100)	= NULL


-- Abbruch, falls keine Werte übergeben wurden
IF  @intAufrufart = 0
    RETURN

IF  @intBenutzer_ID = 0
    RETURN

IF  @intVER_ID = 0
    RETURN



-- Die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@strBenutzername	=	Benutzer_Vorname + ' ' + Benutzer_Nachname
	FROM	dbo.Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END




-- Es sollen alle Angaben zur Religion gelöscht werden
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Personen

	SET		Pers_Religion	= NULL

	WHERE	Pers_Religion IS NOT NULL

	EXEC Prod_Insert_LogSys 9, 'Systemrelevante Datenlöschung', @intVER_ID, @intBenutzer_ID, @strBenutzername, 'Löschung aller Daten zur Religion von Personen', 0	

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END


-- Es sollen alle Angaben zu Krankheiten gelöscht werden
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Personen

	SET		Pers_Krankheiten	= NULL

	WHERE	Pers_Krankheiten IS NOT NULL

	
	EXEC Prod_Insert_LogSys 8, 'Systemrelevante Datenlöschung', @intVER_ID, @intBenutzer_ID, @strBenutzername, 'Löschung aller Daten zu chronischen Krankheiten von Personen', 0	

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END






RETURN


GO
