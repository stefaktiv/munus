USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Dokument]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Delete_Dokument] 
           
	@intDS_ID			int
		

AS


DELETE
			   
FROM	dbo.Dokumentenspeicher
		   
WHERE	DS_ID = @intDS_ID
					
SELECT @@ROWCOUNT AS Gelöschte_Zeilen



RETURN






GO
