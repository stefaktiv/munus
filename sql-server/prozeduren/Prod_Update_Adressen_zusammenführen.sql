USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Adressen_zusammenführen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Adressen_zusammenführen]

    @intAdr_ID_bleibt				int				= NULL,
	@intAdr_ID_löschen				int				= NULL,
    @intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON



-- Zuerst alle Adressverknüpfungen der zu löschenden ID anpassen
UPDATE	PersAdr

SET		Adr_ID = @intAdr_ID_bleibt,
		PersAdr_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		PersAdr_geändert_durch		= @intBenutzer_ID,
		PersAdr_Änderungshinweis		= 'Adressen zusammengeführt - alte Adr_ID: ' + CONVERT(nvarchar, Adr_ID)

WHERE	Adr_ID = @intAdr_ID_löschen


-- Jetzt die ungültig gewordene Adresse löschen
DELETE FROM Adressen
WHERE Adr_ID = @intAdr_ID_löschen


-- Jetzt die gültige Adresse updaten
UPDATE	Adressen
SET		Adr_Letzte_Änderung		=	CONVERT(DATE, GETDATE()), 
		Adr_geändert_durch		=	@intBenutzer_ID,
		Adr_Änderungshinweis		=	'Adressen zusammengeführt - alte Adr_ID: ' + CONVERT(nvarchar, @intAdr_ID_löschen)
WHERE	Adr_ID = @intAdr_ID_bleibt



SELECT @@ROWCOUNT AS Treffer


RETURN



GO
