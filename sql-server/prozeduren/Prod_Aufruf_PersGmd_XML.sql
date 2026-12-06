USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersGmd_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_PersGmd_XML] 
           
@intPersGmd_XML_ID				int


AS



SELECT		*
			   
FROM		PersGmd_XML

WHERE		PersGmd_XML_ID = @intPersGmd_XML_ID



RETURN







GO
