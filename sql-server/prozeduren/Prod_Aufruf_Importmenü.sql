USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Importmenü]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Importmenü] 
           
@intXML_ID		int
		

AS

SELECT	*
FROM	dbo.[XML]
WHERE	ID = @intXML_ID




RETURN





GO
