USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Frontendspeicher]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Frontendspeicher] 

@intFE_ID			int

AS

SET NOCOUNT ON


DELETE FROM [dbo].[Frontendspeicher]
       WHERE FE_ID > @intFE_ID 



RETURN @@ROWCOUNT







GO
