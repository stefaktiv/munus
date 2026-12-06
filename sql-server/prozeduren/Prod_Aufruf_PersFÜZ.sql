USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersFÜZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersFÜZ] 
           
@intPers_ID				int
	


AS  



SELECT		FÜZ_ID, Pers_ID, FÜZ.VER_ID, VER_Name, (CASE WHEN FÜZ_Status = 2 THEN -1 ELSE 0 END) AS FÜZ_Kopie, FÜZ_Ausstellungsdatum, FÜZ_eingesehen_am, FÜZ_eingesehen_durch, FÜZ_72a_Abs1_SGB_8, FÜZ_ohne_Einträge, 
			FÜZ_Hinweistext, FÜZ_Anlagedatum, FÜZ_angelegt_durch, FÜZ_Letzte_Änderung, FÜZ_geändert_durch

FROM		dbo.Führungszeugnisse FÜZ

			LEFT OUTER JOIN
			dbo.Verbände G	ON FÜZ.VER_ID = G.VER_ID
		   
WHERE		Pers_ID = @intPers_ID
        

RETURN




GO
