USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Buchungsschlagwort]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Delete_Buchungsschlagwort] 
           
	@intBUS_ID				int,
	@intBenutzer_ID			int			= 0
		

AS

SET NOCOUNT ON


DECLARE	@intVER_ID				int				= 0


-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SET @intVER_ID = (SELECT VER_ID FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)
	END



-- Zuerst die ID aus allen Buchungen entfernen
UPDATE	Buchungen
SET		BUS_ID = 0
WHERE	BUS_ID = @intBUS_ID



-- Jetzt erst die eigentliche Löschung durchführen
DELETE FROM Buchungsschlagworte WHERE BUS_ID = @intBUS_ID


-- Die Anzahl der gelöschten Datensätze zurückgeben (= 1)
SELECT @@ROWCOUNT AS Gelöschte_Datensätze



RETURN 












GO
