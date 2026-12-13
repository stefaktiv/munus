USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Buchungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Buchungen]
           
@intPersFZ_ID		int
		


AS  




SELECT  BU_ID, BUA_ID, BU_Datum, BU_Betrag, BU_Text

FROM	dbo.Buchungen 

WHERE	PersFZ_ID = @intPersFZ_ID



RETURN







GO
