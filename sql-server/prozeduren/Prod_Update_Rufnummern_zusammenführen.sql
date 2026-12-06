USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Rufnummern_zusammenführen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Rufnummern_zusammenführen]

    @intTel_ID_bleibt				int				= NULL,
	@intTel_ID_löschen				int				= NULL,
    @intBenutzer_ID				int	= NULL


AS


SET NOCOUNT ON



-- Zuerst alle Rufnummernverknüpfungen der zu löschenden ID anpassen
UPDATE	PersTel

SET		Tel_ID = @intTel_ID_bleibt,
		PersTel_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		PersTel_geändert_durch		= @intBenutzer_ID,
		PersTel_Änderungshinweis		= 'Rufnummern zusammengeführt - alte Tel_ID: ' + CONVERT(nvarchar, Tel_ID)

WHERE	Tel_ID = @intTel_ID_löschen


-- Jetzt die ungültig gewordene Rufnummer löschen
DELETE FROM Rufnummern
WHERE Tel_ID = @intTel_ID_löschen


-- Jetzt die gültige Adresse updaten
UPDATE	Rufnummern
SET		Tel_Letzte_Änderung		=	CONVERT(DATE, GETDATE()), 
		Tel_geändert_durch		=	@intBenutzer_ID,
		Tel_Änderungshinweis		=	'Rufnummern zusammengeführt - alte Tel_ID: ' + CONVERT(nvarchar, @intTel_ID_löschen)
WHERE	Tel_ID = @intTel_ID_bleibt



SELECT @@ROWCOUNT AS Treffer


RETURN



GO
