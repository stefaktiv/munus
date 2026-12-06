USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Konto_Umsätze]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Konto_Umsätze] 
           
	@intKto_ID			int,
	@dDatum_Beginn		date,
	@dDatum_Ende		date

		

AS


SELECT		K.Kto_ID, Ums_ID, BU_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber,
			Ums_Verwendungszweck
			   
FROM		Konten K

			INNER JOIN
			Umsätze U		ON U.Ums_Kto_ID_Partner = K.Kto_ID
		   
WHERE		K.Kto_ID = @intKto_ID 
		AND	U.Ums_Buchungsdatum >= @dDatum_Beginn
		AND	U.Ums_Buchungsdatum <= @dDatum_Ende
	

RETURN






GO
