USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_PersAdr] 
           
        @intPers_ID					int					= NULL,
		@intGmd_ID					int					= NULL,
		@intJUR_ID					int					= NULL,
		@intVER_ID					int					= NULL,
		@intOrg_ID					int					= NULL,
		@intFZ_ID					int					= NULL,
		@intDE_ID					int					= NULL,
		@intAdr_ID					int					= NULL,
		@strPersAdr_Quelle			nvarchar(50)		= NULL,
		@strPersAdr_Hinweistext		nvarchar(50)		= NULL,
		@bPersAdr_inaktuell			bit					= 0,
		@dPersAdr_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1




AS  


DECLARE	@intPersAdr_ID	int
DECLARE	@intAnzahl		int




-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben -- 01.03.2018
SET @intAnzahl = (	SELECT	Count(*) 
					FROM	dbo.PersAdr
					WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
							AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
							AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
							AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
							AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
							AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
							AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
							AND	(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
				)




-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF	@intAnzahl > 0

	BEGIN
	
	-- Wenn die Adressverknüpfung sein soll, dann zwingend auf aktuell schalten
	IF @bPersAdr_inaktuell = 0

	   BEGIN

	   UPDATE	dbo.PersAdr 
	   SET		PersAdr_inaktuell = 0, PersAdr_inaktuell_seit = NULL, PersAdr_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
				PersAdr_geändert_durch = @intBenutzer_ID,
				PersAdr_Änderungshinweis = NULL
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
				AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
				AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
				AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
				AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
				AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
				AND	(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intPersAdr_ID =	(	SELECT		PersAdr_ID
								FROM		dbo.PersAdr
								WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
										AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
										AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
										AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
										AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
										AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
										AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
										AND	(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
							)

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO dbo.PersAdr (	Pers_ID, 
								Gmd_ID, 
								JUR_ID, 
								VER_ID, 
								Org_ID, 
								FZ_ID, 
								DE_ID,
								Adr_ID, 
								PersAdr_Quelle, 
								PersAdr_Hinweistext,
								PersAdr_inaktuell, 
								PersAdr_inaktuell_seit, 
								PersAdr_Anlagedatum, 
								PersAdr_angelegt_durch, 
		    					PersAdr_Letzte_Änderung, 
								PersAdr_geändert_durch, PersAdr_Änderungshinweis
							)

    VALUES					(	@intPers_ID, 
								@intGmd_ID, 
								@intJUR_ID, 
								@intVER_ID,
								@intOrg_ID, 
								@intFZ_ID,  
								@intDE_ID,
								@intAdr_ID, 
								@strPersAdr_Quelle, 
								@strPersAdr_Hinweistext,
								@bPersAdr_inaktuell, 
								@dPersAdr_inaktuell_seit,  
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, NULL
							)


    SET  @intPersAdr_ID = SCOPE_IDENTITY();

	END



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersAdr_ID
	END

	ELSE

	BEGIN
	SELECT @intPersAdr_ID AS PersAdr_ID
	END




RETURN



GO
