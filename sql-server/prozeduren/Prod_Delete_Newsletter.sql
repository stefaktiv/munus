USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Newsletter] 
           
@intNL_ID			int


AS

SET NOCOUNT ON


/********************************************
 * 1.  Verknüpfungen zum Newsletter löschen *
 ********************************************/

DELETE FROM EmailNL WHERE NL_ID = @intNL_ID



/*********************************
 * 2.  Newsletter selbst löschen *
 *********************************/

DELETE FROM Newsletter WHERE NL_ID = @intNL_ID



RETURN @@ROWCOUNT









GO
