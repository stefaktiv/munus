USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_PLZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_PLZ] 
           
	@strAdr_PLZ		nvarchar(10)	= NULL
		
AS  


DECLARE	@intAnzahl		int



-- Prüfen, ob die PLZ geändert wurde - falls, dann Eckdaten aus der Zentraldatei holen
IF  @strAdr_PLZ IS NOT NULL
   
    BEGIN

    SET @intAnzahl =    (   SELECT  COUNT(*)
                            FROM    [Zentraldateien].[dbo].[PLZVorwahl]
                            WHERE   PLZ_PLZ = @strAdr_PLZ
                        )

    
	IF	@intAnzahl = 0
		BEGIN
		SELECT	0 AS PLZ_ID, NULL AS PLZ_Bundesland_Schlüssel, NULL AS PLZ_Bundesland_Klartext, NULL AS PLZ_Bezirk_Schlüssel,
				NULL AS PLZ_Bezirk_Klartext, NULL AS PLZ_Kreis_Schlüssel, NULL AS PLZ_Kreis_Klartext, NULL AS PLZ_Gemeinde_Schlüssel,
				NULL AS PLZ_Gemeinde_Klartext
		RETURN
		END


    IF	@intAnzahl > 0
        
		BEGIN

		SELECT TOP(1)	PLZ_ID, PLZ_Bundesland_Schlüssel, PLZ_Bundesland_Klartext, PLZ_Bezirk_Schlüssel,
						PLZ_Bezirk_Klartext, PLZ_Kreis_Schlüssel, PLZ_Kreis_Klartext, PLZ_Gemeinde_Schlüssel,
						PLZ_Gemeinde_Klartext

        FROM			[Zentraldateien].[dbo].[PLZVorwahl] as plzvw
    
        WHERE			plzvw.PLZ_PLZ = @strAdr_PLZ

		RETURN

        END


   END



RETURN


GO
