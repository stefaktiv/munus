USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Datenbankeinstellungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Datenbankeinstellungen]
	(	
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(


-- Dann die Ausgabe erstellen
SELECT	Benutzer_ID, B.VER_ID, Benutzer_Vorname, Benutzer_Nachname, Benutzer_Funktion, Benutzer_Emailadresse, Benutzer_Vorwahl, Benutzer_Rufnummer, 
		Benutzer_Durchwahl, Benutzer_Vorwahl_Fax, Benutzer_Rufnummer_Fax, Benutzer_Durchwahl_Fax, Benutzer_Ort, 
		DE_VER_URL, DE_VER_Email, DE_VER_Bezeichnung, DE_VER_Bezeichnung_mittel, DE_VER_Bezeichnung_kurz, 
		DE_VER_Bezeichnung_Zusatz, DE_VER_Straße, DE_VER_Ort, DE_VER_Telefon, DE_VER_Fax, 
		VER_Name, VER_Kürzel

FROM	dbo.Benutzer B

		INNER JOIN 
		dbo.Datenbankeinstellungen DE ON B.VER_ID = DE.DE_VER_ID

		INNER JOIN
		dbo.Verbände G	ON B.VER_ID = G.VER_ID


)
GO
