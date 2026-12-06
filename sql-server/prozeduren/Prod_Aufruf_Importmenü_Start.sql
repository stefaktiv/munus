USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Importmenü_Start]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Importmenü_Start] 
           
	@intXML_ID				int,
	@intBenutzer_ID		int


AS

DECLARE @intTreffer			int
DECLARE @strXML_Nachname	nvarchar(100)
DECLARE	@strXML_Vorname		nvarchar(100)
DECLARE	@strXML_Geburtstag	datetime
DECLARE	@strXML_Geschlecht	nvarchar(20)
DECLARE	@strXML_Straße		nvarchar(150)
DECLARE	@strXML_Nr_von		int
DECLARE	@strXML_Buchstabe	nvarchar(10)
DECLARE	@strXML_PLZ			nvarchar(10)
DECLARE	@strXML_Ort			nvarchar(50)





-- Personensuche durchführen






-- Adresssuche durchführen, wenn eine Adresse vorhanden ist
IF	(	SELECT	COUNT(*) 
		FROM	[XML] 
		WHERE	ID = @intXML_ID 
				AND XML_Ort<>'' 
				AND XML_Ort IS NOT NULL
				AND Adr_ID IS NULL) > 0

	BEGIN
	
	SELECT	@strXML_Straße = XML_Straße,
			@strXML_Nr_von = XML_Nr_von,
			@strXML_Buchstabe = XML_Buchstabe,
			@strXML_PLZ = XML_PLZ,
			@strXML_Ort = XML_Ort
	FROM	[XML]
	WHERE	ID = @intXML_ID
	
	EXEC Prod_Suche_Adresse NULL, @strXML_Straße, @strXML_Nr_von, NULL, @strXML_Buchstabe, @strXML_PLZ, @strXML_Ort, NULL, NULL, NULL, @intBenutzer_ID, 0, 0, 1

	END




RETURN





GO
