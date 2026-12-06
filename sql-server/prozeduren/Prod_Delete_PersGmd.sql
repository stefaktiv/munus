USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersGmd] 
           
@intPersGmd_ID			int
		

AS

SET NOCOUNT ON


-- 1. Zuerst müssen die Funktionen in der Gemeinde gelöscht werden
DELETE 
FROM	dbo.PersGmd_Mitarbeiter 
WHERE	PersGmd_ID = @intPersGmd_ID



-- 2. Dann kann der eigentliche Eintrag zur Mitarbeit / Mitgliedschaft in der Gemeinde gelöscht werden
DELETE 
FROM	dbo.PersGmd 
WHERE	PersGmd_ID = @intPersGmd_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen



RETURN








GO
