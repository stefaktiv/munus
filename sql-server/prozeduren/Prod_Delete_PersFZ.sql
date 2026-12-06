USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersFZ] 
           
@intPersFZ_ID			int 

		

AS

SET NOCOUNT ON


-- Zuerst einmal die Verknüpfungen zur Freizeitanmeldung löschen
DELETE
FROM	PersFZRes
WHERE	PersFZ_ID = @intPersFZ_ID


-- Auch die Buchungen zur Freizeitanmeldung löschen
DELETE
FROM	Buchungen
WHERE	PersFZ_ID = @intPersFZ_ID


-- Jetzt die Freizeitanmeldung löschen
DELETE 
FROM	PersFZ 
WHERE	PersFZ_ID = @intPersFZ_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen


RETURN








GO
