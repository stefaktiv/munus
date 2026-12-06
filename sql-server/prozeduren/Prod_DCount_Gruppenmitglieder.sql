USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_DCount_Gruppenmitglieder]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_DCount_Gruppenmitglieder] 
           
@intFZ_ID		int,
@intRes_ID		int = 0


AS


SET NOCOUNT ON


DECLARE @intAnzahl_Gruppenmitglieder	int



SET @intAnzahl_Gruppenmitglieder = 

   (SELECT COUNT(*)

   FROM		   dbo.Freizeiten AS FZ 
			
			   INNER JOIN
			   dbo.PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
			   LEFT OUTER JOIN
			   dbo.PersFZRes AS PFR ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
			   LEFT OUTER JOIN
			   dbo.Ressourcen AS RES ON RES.Res_ID = PFR.Res_ID


   WHERE		FZ.FZ_ID = @intFZ_ID 
			AND	(RES.Res_ID = @intRes_ID OR @intRes_ID = 0) 
			AND	RES.Res_Kategorie = 100 
			AND RES.Res_aktuell = 1 
			AND	PFZ.PersFZ_Warteliste = 0 
			AND	PFZ.PersFZ_Absage = 0 
			AND	PFZ.PersFZ_Stornierung = 0 
			AND	PFZ.PersFZ_Status_Person < 300
	)



SELECT @intAnzahl_Gruppenmitglieder AS Anzahl


		

RETURN








GO
