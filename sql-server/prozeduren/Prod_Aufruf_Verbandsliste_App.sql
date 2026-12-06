USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Verbandsliste_App]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


-- Verbände der Zentraldatei, die in der App „Munus Freizeitanmeldung“ erscheinen sollen
-- (VER_App_anzeigen = 1 und Adresse der Onlinekomponente vorhanden). Access lädt die Liste
-- mit „Verbandsliste hochladen“ zur zentralen Onlinekomponente (verbandsliste_insert.php).
CREATE PROCEDURE [dbo].[Prod_Aufruf_Verbandsliste_App]

AS

SET NOCOUNT ON

SELECT		VER_ID, VER_Name, VER_Kürzel, VER_Homepage, VER_Online_URL
FROM		[Zentraldateien].[dbo].[Verbände]
WHERE		VER_App_anzeigen = 1
			AND NULLIF(LTRIM(RTRIM(VER_Online_URL)), N'') IS NOT NULL
ORDER BY	VER_Name, VER_ID


RETURN


GO
