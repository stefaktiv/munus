USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Rufnummer] 
           
@intTel_ID			int
		

AS

SET NOCOUNT ON


/*******************************************
 * 1.  Verknüpfungen zur Rufnummer löschen *
 *******************************************/

DELETE FROM PersTel WHERE Tel_ID = @intTel_ID

UPDATE dbo.XML 
SET Tel_ID = NULL
WHERE Tel_ID = @intTel_ID



/********************************
 * 2.  Rufnummer selbst löschen *
 ********************************/

DELETE FROM dbo.Rufnummern WHERE Tel_ID = @intTel_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 









GO
