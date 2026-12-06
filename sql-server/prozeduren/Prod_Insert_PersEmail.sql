USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_PersEmail] 
           
        @intPers_ID					int					= NULL,
		@intGmd_ID					int					= NULL,
		@intJUR_ID					int					= NULL,
		@intVER_ID					int					= NULL,
		@intOrg_ID					int					= NULL,
		@intFZ_ID					int					= NULL,
		@intDE_ID					int					= NULL,
		@intEmail_ID				int					= NULL,
		@strPersEmail_Quelle		nvarchar(50)		= NULL,
		@strPersEmail_Hinweistext	nvarchar(50)		= NULL,
		@bPersEmail_inaktuell		bit					= 0,
		@dPersEmail_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1	




AS  



DECLARE @intPersEmail_ID	int
DECLARE	@intAnzahl		int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben -- 01.03.2018
SET @intAnzahl = (	SELECT	Count(*) 
					FROM	dbo.PersEmail
					WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
							AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
							AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
							AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
							AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
							AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
							AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
							AND	(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)
				)




-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF	@intAnzahl > 0
	
	BEGIN
	
	-- Wenn die E-Mailverknüpfung aktiv sein soll, dann zwingend auf aktuell schalten
	IF @bPersEmail_inaktuell = 0

	   BEGIN

	   UPDATE		dbo.PersEmail 
	   SET			PersEmail_inaktuell = 0, 
					PersEmail_inaktuell_seit = NULL, 
					PersEmail_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
					PersEmail_geändert_durch = @intBenutzer_ID,
					PersEmail_Änderungshinweis = NULL
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
				AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
				AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
				AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
				AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
				AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
				AND	(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intPersEmail_ID = (	SELECT		PersEmail_ID
								FROM		dbo.PersEmail
								WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
										AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
										AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
										AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)
										AND	(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
										AND	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
										AND	(DE_ID = @intDE_ID OR @intDE_ID IS NULL)
										AND	(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO dbo.PersEmail (	Pers_ID, 
								Gmd_ID, 
								JUR_ID, 
								VER_ID, 
								Org_ID,
								FZ_ID,
								DE_ID,
								Email_ID, 
								PersEmail_Quelle, 
								PersEmail_Hinweistext,
								PersEmail_inaktuell, 
								PersEmail_inaktuell_seit, 
								PersEmail_Anlagedatum, 
								PersEmail_angelegt_durch, 
								PersEmail_Letzte_Änderung, 
								PersEmail_geändert_durch, PersEmail_Änderungshinweis
							)

		VALUES				(	@intPers_ID, 
								@intGmd_ID, 
								@intJUR_ID, 
								@intVER_ID, 
								@intOrg_ID,
								@intFZ_ID,
								@intDE_ID,
								@intEmail_ID, 
								@strPersEmail_Quelle, 
								@strPersEmail_Hinweistext,
								@bPersEmail_inaktuell, 
								@dPersEmail_inaktuell_seit,  
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, NULL
							)


    SET  @intPersEmail_ID = SCOPE_IDENTITY();

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersEmail_ID
	END

	ELSE

	BEGIN
	SELECT @intPersEmail_ID AS PersEmail_ID
	RETURN
	END



RETURN



GO
