USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_JUR_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_JUR_Eckdaten] 
           
@intJUR_ID		int
		


AS  



SELECT	JUR_ID, JUR_Ort, JUR_Art, JUR_Bezirk
			   
FROM	dbo.Jugendringe
		   
WHERE	JUR_ID = @intJUR_ID



RETURN






GO
