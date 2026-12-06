USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Konto] 
           
@intKto_ID			int
		

AS

SET NOCOUNT ON


/*****************************************
 * 1.  Verknüpfungen zum Konto löschen *
 *****************************************/

DELETE FROM PersKto WHERE Kto_ID = @intKto_ID

UPDATE	Umsätze 
SET		Kto_ID = NULL
WHERE	Kto_ID = @intKto_ID



/************************************
 * 2.  Konto selbst löschen *
 ************************************/

DELETE FROM Konten WHERE Kto_ID = @intKto_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 










GO
