USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Adresse] 
           
        @strAdr_Straße				nvarchar(50)		= NULL,
		@intAdr_Nr_von				int					= NULL,
		@intAdr_Nr_bis				int					= NULL,
		@strAdr_Buchstabe			nvarchar(10)		= NULL,
		@strAdr_PLZ					nvarchar(10)		= NULL,
		@strAdr_Ort					nvarchar(50)		= NULL,
		@strAdr_Land				nvarchar(50)		= NULL,
		@strAdr_Zusatz				nvarchar(50)		= NULL,
		@bAdr_aktuell				bit					= 1,
		@bAdr_Newslettersperre		bit					= 0,
		@strAdr_Quelle				nvarchar(50)		= NULL,
		@intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang

		

AS  


SET NOCOUNT ON

DECLARE	@intAdr_ID						int
DECLARE	@strPLZ_Bundesland_Schlüssel	nvarchar(2)
DECLARE	@strPLZ_Bundesland_Klartext		nvarchar(50)
DECLARE @strPLZ_Bezirk_Schlüssel		nvarchar(3)
DECLARE @strPLZ_Bezirk_Klartext			nvarchar(100)
DECLARE	@strPLZ_Kreis_Schlüssel			nvarchar(5)
DECLARE	@strPLZ_Kreis_Klartext			nvarchar(100)
DECLARE	@strPLZ_Gemeinde_Schlüssel		nvarchar(15)
DECLARE	@strPLZ_Gemeinde_Klartext		nvarchar(100)



-- Das Land ergänzen, wenn ein leerer Wert übergeben wurde
If @strAdr_Land IS NULL
   SET @strAdr_Land = 'Deutschland'



-- Prüfen, ob eine PLZ angegeben wurde - falls ja, dann Eckdaten aus der Zentraldatei holen
IF  @strAdr_PLZ IS NOT NULL
   
    BEGIN

    IF	(	SELECT  COUNT(*)
			FROM    [Zentraldateien].[dbo].[PLZVorwahl]
			WHERE   PLZ_PLZ = @strAdr_PLZ
		) > 0
        
		BEGIN

		SELECT TOP(1)	@strPLZ_Bundesland_Schlüssel	=	PLZ_Bundesland_Schlüssel, 
						@strPLZ_Bundesland_Klartext		=	PLZ_Bundesland_Klartext, 
						@strPLZ_Bezirk_Schlüssel		=	PLZ_Bezirk_Schlüssel,
						@strPLZ_Bezirk_Klartext			=	PLZ_Bezirk_Klartext, 
						@strPLZ_Kreis_Schlüssel			=	PLZ_Kreis_Schlüssel, 
						@strPLZ_Kreis_Klartext			=	PLZ_Kreis_Klartext, 
						@strPLZ_Gemeinde_Schlüssel		=	PLZ_Gemeinde_Schlüssel,
						@strPLZ_Gemeinde_Klartext		=	PLZ_Gemeinde_Klartext

        FROM			[Zentraldateien].[dbo].[PLZVorwahl] as plzvw
    
        WHERE			plzvw.PLZ_PLZ = @strAdr_PLZ

        END


   END



INSERT INTO Adressen (	Adr_Straße, 
						Adr_Nr_von, 
						Adr_Nr_bis, 
						Adr_Buchstabe, 
						Adr_PLZ, 
						Adr_Ort, 
						Adr_Land,
						Adr_Zusatz, 
						Adr_aktuell, 
						Adr_Newslettersperre, 
						Adr_Bundesland_Schlüssel,
						Adr_Bundesland_Klartext, 
						Adr_Bezirk_Schlüssel,
						Adr_Bezirk_Klartext, 
						Adr_Kreis_Schlüssel, 
						Adr_Kreis_Klartext, 
						Adr_Gemeinde_Schlüssel,
						Adr_Gemeinde_Klartext,
						Adr_Quelle, 
						Adr_Anlagedatum, 
						Adr_angelegt_durch, 
						Adr_Letzte_Änderung, 
						Adr_geändert_durch, Adr_Änderungshinweis
					)

VALUES				(	[dbo].[ohne_Sternchen](@strAdr_Straße), 
						@intAdr_Nr_von, 
						@intAdr_Nr_bis, 
						[dbo].[ohne_Sternchen](@strAdr_Buchstabe), 
						[dbo].[ohne_Sternchen](@strAdr_PLZ), 
						[dbo].[ohne_Sternchen](@strAdr_Ort), 
						[dbo].[ohne_Sternchen](@strAdr_Land),
						[dbo].[ohne_Sternchen](@strAdr_Zusatz), 
						@bAdr_aktuell, 
						@bAdr_Newslettersperre, 
						@strPLZ_Bundesland_Schlüssel,
						@strPLZ_Bundesland_Klartext,
						@strPLZ_Bezirk_Schlüssel,
						@strPLZ_Bezirk_Klartext,
						@strPLZ_Kreis_Schlüssel,
						@strPLZ_Kreis_Klartext,
						@strPLZ_Gemeinde_Schlüssel,
						@strPLZ_Gemeinde_Klartext,
						[dbo].[ohne_Sternchen](@strAdr_Quelle), 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, @strÄnderungshinweis
					)

SET @intAdr_ID = SCOPE_IDENTITY()



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intAdr_ID
	END

	ELSE

	BEGIN
	SELECT @intAdr_ID AS Adr_ID
	END



RETURN @intAdr_ID




GO
