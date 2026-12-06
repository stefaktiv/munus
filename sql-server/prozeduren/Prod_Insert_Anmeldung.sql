USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Anmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Anmeldung] 
           
@strXML				xml,
@intBenutzer_ID	int

		

AS

-- Falls die temporäre Tabelle versehentlich noch existiert, dann löschen
DROP TABLE IF EXISTS [dbo].[##Onlineanmeldungen]


-- Vorbereitung des XML-Codes und Einfügen in temporäre Tabelle
EXEC Prod_Insert_Anmeldung_temp_Tabelle @strXML


-- Übertrag der Daten aus der temporären Tabelle in die dauerhafte Tabelle
-- Bei diesem Schritt werden Anmeldungen ausgelassen, die schon in der dauerhaften Tabelle vorhanden sind
EXEC Prod_Insert_Anmeldung_temp_zu_permanent @intBenutzer_ID


-- Gibt die IDs der Datensätze zurück, die neu eingelesen wurden
-- ACHTUNG: doppelt importierte haben ggf. den Merker "XML_Importiert = 1"
SELECT	ID, XML_ID, XML_Importiert 
FROM	dbo.[XML] 
WHERE	XML_ID	IN	(	SELECT Anmeldung_ID FROM dbo.##Onlineanmeldungen)       


-- Die temporäre Tabelle wieder löschen
DROP TABLE IF EXISTS [dbo].[##Onlineanmeldungen]
      


RETURN





GO
