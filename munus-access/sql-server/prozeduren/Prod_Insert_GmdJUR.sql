USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_GmdJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_GmdJUR] 
           
        @intGmd_ID								int					= NULL,
		@intJUR_ID								int					= NULL,
		@bGmdJUR_ist_Mitglied					bit					= -1, 
		@dGmdJUR_ist_Mitglied_seit				datetime			= NULL, 
		@bGmdJUR_Mitgliedschaft_beantragt		bit					= 0, 
		@bGmdJUR_Mitgliedschaft_beendet			bit					= 0, 
		@dGmdJUR_Mitgliedschaft_beendet_seit	datetime			= NULL, 
		@bGmdJUR_alleiniger_Vertreter			bit					= 0, 
		@strGmdJUR_weiterere_Vertreter			nvarchar(255)		= NULL, 
		@strGmdJUR_Hinweistext					nvarchar(255)		= NULL,
		@intBenutzer_ID						int		= NULL,
		@bRückgabeID							bit					= 0


AS


SET NOCOUNT ON


DECLARE @intGmdJUR_ID	int



-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF (SELECT	Count(*) 
    FROM	GmdJUR
	WHERE		(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
	      AND   (JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)) > 0

	BEGIN
	
	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intGmdJUR_ID = (	SELECT	GmdJUR_ID
							FROM	GmdJUR
						    WHERE		(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
	                              AND   (JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL))

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO GmdJUR (	Gmd_ID, 
							JUR_ID,
							GmdJUR_ist_Mitglied, 
							GmdJUR_ist_Mitglied_seit, 
							GmdJUR_Mitgliedschaft_beantragt, 
							GmdJUR_Mitgliedschaft_beendet, 
							GmdJUR_Mitgliedschaft_beendet_seit, 
							GmdJUR_alleiniger_Vertreter, 
							GmdJUR_weiterere_Vertreter, 
							GmdJUR_Hinweistext, 
							GmdJUR_Anlagedatum, 
							GmdJUR_angelegt_durch, 
							GmdJUR_Letzte_Änderung, 
							GmdJUR_geändert_durch)

    VALUES (				@intGmd_ID,
							@intJUR_ID,
							@bGmdJUR_ist_Mitglied, 
							@dGmdJUR_ist_Mitglied_seit,
							@bGmdJUR_Mitgliedschaft_beantragt,
							@bGmdJUR_Mitgliedschaft_beendet,
							@dGmdJUR_Mitgliedschaft_beendet_seit,
							@bGmdJUR_alleiniger_Vertreter,
							@strGmdJUR_weiterere_Vertreter,
							@strGmdJUR_Hinweistext,
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID)


    SET @intGmdJUR_ID = SCOPE_IDENTITY()

	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intGmdJUR_ID
	END

	ELSE

	BEGIN
	SELECT @intGmdJUR_ID as GmdJUR_ID
	END



RETURN





GO
