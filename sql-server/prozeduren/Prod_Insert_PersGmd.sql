USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_PersGmd] 
           
        @intPers_ID					int					= NULL,
		@intGmd_ID					int					= NULL,
		@bPersGmd_inaktuell			bit					= 0,
		@dPersGmd_inaktuell_seit	datetime			= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 0



AS


SET NOCOUNT ON


DECLARE @intPersGmd_ID	int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF (SELECT	Count(*) 
    FROM	PersGmd
	WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	      AND   (Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)) > 0

	BEGIN
	
	-- Wenn die Verknüpfung aktuell sein soll, dann zwingend auf aktuell schalten
	IF @bPersGmd_inaktuell = 0

	   BEGIN

	   UPDATE	PersGmd 
	   SET		@bPersGmd_inaktuell = 0, PersGmd_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
				PersGmd_geändert_durch = @intBenutzer_ID,
				PersGmd_Änderungshinweis = NULL
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	         AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intPersGmd_ID = (	SELECT	PersGmd_ID
							FROM	PersGmd
						    WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	                              AND   (Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO PersGmd (	Pers_ID,
							Gmd_ID,
							PersGmd_inaktuell,
							PersGmd_inaktuell_seit,
							PersGmd_Anlagedatum,
							PersGmd_angelegt_durch,
							PersGmd_Letzte_Änderung,
							PersGmd_geändert_durch, PersGmd_Änderungshinweis)

    VALUES (				@intPers_ID, 
							@intGmd_ID,  
							@bPersGmd_inaktuell,
							@dPersGmd_inaktuell_seit,
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, NULL)


    SET @intPersGmd_ID = SCOPE_IDENTITY()

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersGmd_ID
	END

	ELSE

	BEGIN
	SELECT @intPersGmd_ID as PersGmd_ID
	END



RETURN





GO
