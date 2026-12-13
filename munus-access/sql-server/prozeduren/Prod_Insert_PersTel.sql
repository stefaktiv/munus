USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersTel]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_PersTel] 
           
        @intPers_ID					int					= NULL,
		@intGmd_ID					int					= NULL,
		@intJUR_ID					int					= NULL,
		@intVER_ID					int					= NULL,
		@intOrg_ID					int					= NULL,
		@intFZ_ID					int					= NULL,
		@intDE_ID					int					= NULL,
		@intTel_ID					int					= NULL,
		@strPersTel_Quelle			nvarchar(50)		= NULL,
		@strPersTel_Hinweistext		nvarchar(50)		= NULL,
		@bPersTel_inaktuell			bit					= 0,
		@dPersTel_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang





AS  



DECLARE @intPersTel_ID	int
DECLARE	@intAnzahl		int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben -- 01.03.2018
SET @intAnzahl = (	SELECT	Count(*) 
					FROM	dbo.PersTel
					WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
							AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
							AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
							AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
							AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
							AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
							AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
							AND	(Tel_ID = @intTel_ID OR @intTel_ID IS NULL)
				)




-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF	@intAnzahl > 0

	BEGIN
	
	-- Wenn die Rufnummerverknüpfung aktuell sein soll, dann zwingend auf aktuell schalten
	IF @bPersTel_inaktuell = 0

	   BEGIN

	   UPDATE		dbo.PersTel 
	   SET			PersTel_inaktuell = 0, 
					PersTel_inaktuell_seit = NULL, 
					PersTel_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
					PersTel_geändert_durch = @intBenutzer_ID,
					PersTel_Änderungshinweis = @strÄnderungshinweis
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
				AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
				AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
				AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
				AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
				AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
				AND	(Tel_ID = @intTel_ID OR @intTel_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intPersTel_ID = (	SELECT		PersTel_ID
							FROM		dbo.PersTel
						    WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
									AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
									AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
									AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
									AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
									AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
									AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
									AND	(Tel_ID = @intTel_ID OR @intTel_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO dbo.PersTel (	Pers_ID, 
								Gmd_ID, 
								VER_ID, 
								JUR_ID, 
								Org_ID,
								FZ_ID, 
								DE_ID,
								Tel_ID, 
								PersTel_Quelle, 
								PersTel_Hinweistext,
								PersTel_inaktuell, 
								PersTel_inaktuell_seit, 
								PersTel_Anlagedatum, 
								PersTel_angelegt_durch, 
								PersTel_Letzte_Änderung, 
								PersTel_geändert_durch, PersTel_Änderungshinweis
							)

    VALUES					(	@intPers_ID, 
								@intGmd_ID, 
								@intVER_ID,
								@intJUR_ID, 
								@intOrg_ID, 
								@intFZ_ID, 
								@intDE_ID,
								@intTel_ID, 
								@strPersTel_Quelle, 
								@strPersTel_Hinweistext,
								@bPersTel_inaktuell, 
								@dPersTel_inaktuell_seit,  
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, @strÄnderungshinweis
							)


    SET  @intPersTel_ID = SCOPE_IDENTITY();

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersTel_ID
	END

	ELSE

	BEGIN
	SELECT @intPersTel_ID AS PersTel_ID
	END


RETURN @intPersTel_ID



GO
