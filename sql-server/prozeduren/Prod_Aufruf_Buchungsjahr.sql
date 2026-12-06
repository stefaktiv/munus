USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungsjahr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungsjahr] 
           
	@BUJ_Status			int		= NULL

		


AS  




SELECT	BUJ_ID, BUJ_Buchungsjahr, BUJ_Status, BUJ_Letzte_Änderung, BUJ_geändert_durch

FROM	dbo.Buchungsjahr

WHERE	(BUJ_Status = @BUJ_Status OR @BUJ_Status IS NULL)



RETURN






GO
