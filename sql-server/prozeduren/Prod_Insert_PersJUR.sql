USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_PersJUR] 
           
        @intPers_ID					int					= NULL,
		@intJUR_ID					int					= NULL,
		@bPersJUR_Hauptamtlich		bit					= 0,
		@strPersJUR_Funktion		nvarchar(100)		= NULL,
		@bPersJUR_VER_Vertreter		bit					= -1,
		@bPersJUR_aktuell			bit					= -1,
		@dPersJUR_Vertreter_seit	datetime			= NULL,
		@dPersJUR_Vertreter_bis		datetime			= NULL,
		@strPersJUR_Zusatz			nvarchar(255)		= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 0



AS


SET NOCOUNT ON


DECLARE @intPersJUR_ID	int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF (SELECT	Count(*) 
    FROM	PersJUR
	WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	      AND   (JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)) > 0

	BEGIN
	
	-- Wenn die Verknüpfung aktuell sein soll, dann zwingend auf aktuell schalten
	IF @bPersJUR_aktuell = -1

	   BEGIN

	   UPDATE	PersJUR 
	   SET		@bPersJUR_aktuell = -1, PersJUR_Vertreter_bis = NULL, PersJUR_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
				PersJUR_geändert_durch = @intBenutzer_ID
	   WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	         AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intPersJUR_ID = (	SELECT	PersJUR_ID
							FROM	PersJUR
						    WHERE		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
	                              AND   (JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO PersJUR (	Pers_ID,
							JUR_ID,
							PersJUR_Hauptamtlich,
							PersJUR_Funktion,
							PersJUR_VER_Vertreter,
							PersJUR_aktuell,
							PersJUR_Vertreter_seit,
							PersJUR_Vertreter_bis,
							PersJUR_Zusatz,
							PersJUR_Anlagedatum,
							PersJUR_angelegt_durch,
							PersJUR_Letzte_Änderung,
							PersJUR_geändert_durch)

    VALUES (				@intPers_ID, 
							@intJUR_ID,  
							@bPersJUR_Hauptamtlich,
							@strPersJUR_Funktion,
							@bPersJUR_VER_Vertreter,
							@bPersJUR_aktuell,
							@dPersJUR_Vertreter_seit,
							@dPersJUR_Vertreter_bis,
							@strPersJUR_Zusatz,
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID)


    SET @intPersJUR_ID = SCOPE_IDENTITY()

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPersJUR_ID
	END

	ELSE

	BEGIN
	SELECT @intPersJUR_ID as PersJUR_ID
	END





RETURN





GO
