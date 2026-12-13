USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_EmailNL]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_EmailNL] 
           
		@intEmailNL_ID				int					OUTPUT,
        @intEmail_ID				int					= NULL,
		@intNL_ID					int					= NULL,
		@bEmailNL_inaktuell			bit					= NULL,
		@dEmailNL_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL



AS


SET NOCOUNT ON


-- Erst einmal die übergebenen Werte prüfen / wenn diese bereits vorkommen, dann ID übergeben --
IF (SELECT Count(*) 
    FROM EmailNL
	WHERE Email_ID = @intEmail_ID AND NL_ID = @intNL_ID) > 0

	BEGIN
	
	-- Wenn die Verknüpfung aktuell sein soll, dann zwingend auf aktuell schalten
	IF @bEmailNL_inaktuell = 0

	   BEGIN

	   UPDATE EmailNL 
	   SET EmailNL_inaktuell = 0, EmailNL_inaktuell_seit = NULL, EmailNL_Letzte_Änderung = CONVERT(DATE, GETDATE()), 
	       EmailNL_geändert_durch = @intBenutzer_ID
	   WHERE Email_ID = @intEmail_ID AND NL_ID = @intNL_ID

	   END


	-- Jetzt die ID der bereits vorhandenen Verknüpfung holen
	SET  @intEmailNL_ID = (SELECT EmailNL_ID
	                       FROM EmailNL
						   WHERE Email_ID = @intEmail_ID AND NL_ID = @intNL_ID)

	END

	
	-- Es ist noch keine Verbindung vorhanden - diese jetzt eintragen --
	ELSE

	BEGIN
     
    INSERT INTO EmailNL (Email_ID, NL_ID,
                         EmailNL_inaktuell, EmailNL_inaktuell_seit, EmailNL_Anlagedatum, EmailNL_angelegt_durch, 
		    			 EmailNL_Letzte_Änderung, EmailNL_geändert_durch)

    VALUES (@intEmail_ID, @intNL_ID, @bEmailNL_inaktuell, @dEmailNL_inaktuell_seit, 
		    CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID)


    SET  @intEmailNL_ID = SCOPE_IDENTITY();

	END



RETURN @intEmailNL_ID






GO
