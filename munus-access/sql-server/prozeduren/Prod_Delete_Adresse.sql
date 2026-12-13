USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Adresse] 
           
@intAdr_ID			int
		

AS

SET NOCOUNT ON


/*****************************************
 * 1.  Verknüpfungen zur Adresse löschen *
 *****************************************/

DELETE FROM PersAdr WHERE Adr_ID = @intAdr_ID

UPDATE XML 
SET Adr_ID = NULL
WHERE Adr_ID = @intAdr_ID



/************************************
 * 2.  Adresse selbst löschen *
 ************************************/

DELETE FROM Adressen WHERE Adr_ID = @intAdr_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 









GO
