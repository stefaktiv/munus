USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Auftrag]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Auftrag] 
           
@intAuf_ID			int
		

AS

SET NOCOUNT ON


-- Zuerst einmal die Abrechnungen bereinigen
UPDATE	[Zentraldateien].[dbo].[Abrechnungen] 
SET		Auf_ID = NULL 
WHERE	Auf_ID = @intAuf_ID


-- Dann den Auftrag selbst löschen
DELETE FROM [Zentraldateien].[dbo].[Aufträge] WHERE Auf_ID = @intAuf_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 









GO
