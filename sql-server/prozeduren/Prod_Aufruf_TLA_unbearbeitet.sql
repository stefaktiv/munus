USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_TLA_unbearbeitet]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_TLA_unbearbeitet] 
           
@intTLA_ID_min		int,
@intTLA_ID_max		int
		

AS


SELECT	TLA_ID, TLA_Listenart, F.FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, FZ_Beginn, FZ_Ende, FZ_Ort
			   
FROM	TLA_XML T

		INNER JOIN
		Freizeiten F ON T.FZ_ID = F.FZ_ID
		   
WHERE			TLA_ID > @intTLA_ID_min 
		AND		TLA_ID < (@intTLA_ID_max + 1)
		AND		TLA_bearbeitet = 0



RETURN





GO
