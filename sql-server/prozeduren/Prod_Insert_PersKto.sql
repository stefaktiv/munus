USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersKto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_PersKto] 
           
        @intPers_ID					int					= NULL,
		@intGmd_ID					int					= NULL,
		@intJUR_ID					int					= NULL,
		@intVER_ID					int					= NULL,
		@intOrg_ID					int					= NULL,
		@intFZ_ID					int					= NULL,
		@intDE_ID					int					= NULL,
		@intKto_ID					int					= NULL,
		@strPersKto_Quelle			nvarchar(50)		= NULL,
		@strPersKto_Hinweistext		nvarchar(255)		= NULL,
		@bPersKto_inaktuell			bit					= 0,
		@dPersKto_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang





AS  



DECLARE @intPersKto_ID	int
DECLARE	@intAnzahl		int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben -- 04.03.2018
SET @intAnzahl = (	SELECT	Count(*) 
					FROM	dbo.PersKto
					WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
							AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
							AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
							AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
							AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
							AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
							AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
							AND	(Kto_ID = @intKto_ID OR @intKto_ID IS NULL)
				)



IF	@intAnzahl > 0

	BEGIN
	
	-- Wenn die Kontoverknüpfung aktuell sein soll, dann zwingend auf aktuell schalten -- 04.03.2018
	IF @bPersKto_inaktuell = 0

	   BEGIN

	   UPDATE	dbo.PersKto 
	   SET		PersKto_inaktuell = 0, PersKto_inaktuell_seit = NULL, PersKto_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
				PersKto_geändert_durch = @intBenutzer_ID,
				PersKto_Änderungshinweis = @strÄnderungshinweis
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
				AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
				AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
				AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
				AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
				AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
				AND	(Kto_ID = @intKto_ID OR @intKto_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen -- 04.03.2018
	SET  @intPersKto_ID = (	SELECT	PersKto_ID
							FROM	dbo.PersKto
						    WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	                              AND   (Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
	                              AND   (JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
	                              AND   (VER_ID = @intVER_ID OR @intVER_ID IS NULL)
								  AND   (Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
								  AND   (FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
								  AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)	
	                              AND   (Kto_ID = @intKto_ID OR @intKto_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen -- 04.03.2018
	ELSE

	BEGIN
     
    INSERT INTO dbo.PersKto (	Pers_ID, 
								Gmd_ID, 
								JUR_ID, 
								VER_ID, 
								Org_ID,
								FZ_ID, 
								DE_ID,
								Kto_ID, 
								PersKto_inaktuell, 
								PersKto_inaktuell_seit,
								PersKto_Hinweistext, 
								PersKto_Anlagedatum, 
								PersKto_angelegt_durch, 
		    					PersKto_Letzte_Änderung, 
								PersKto_geändert_durch, PersKto_Änderungshinweis)

    VALUES (					@intPers_ID, 
								@intGmd_ID, 
								@intJUR_ID, 
								@intVER_ID, 
								@intOrg_ID, 
								@intFZ_ID, 
								@intDE_ID,
								@intKto_ID, 
								@bPersKto_inaktuell, 
								@dPersKto_inaktuell_seit,  
								@strPersKto_Hinweistext, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, @strÄnderungshinweis)


    SET @intPersKto_ID = SCOPE_IDENTITY()

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersKto_ID
	END

	ELSE

	BEGIN
	SELECT @intPersKto_ID as PersKto_ID
	END





RETURN


GO
