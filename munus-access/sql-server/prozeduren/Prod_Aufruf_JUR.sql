USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_JUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_JUR] 
           
@intJUR_ID		int
		


AS  



SELECT	JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, JUR_Zusatz, JUR_aktuell, JUR_Anlagedatum, JUR_angelegt_durch, JUR_Letzte_Änderung, JUR_geändert_durch
			   
FROM	dbo.Jugendringe
		   
WHERE	JUR_ID = @intJUR_ID



RETURN






GO
