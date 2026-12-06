USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersVER] 
           
@intPersVER_ID			int 

AS

SET NOCOUNT ON


/*********************************************
 * 1. Verknüpfung der Person zum Verband löschen *
 *********************************************/
DELETE FROM dbo.PersVER WHERE PersVER_ID = @intPersVER_ID


/*************************
 * 2.  Hinweise ausgeben *
 *************************/
SELECT @@ROWCOUNT AS Gelöschte_Zeilen


RETURN








GO
