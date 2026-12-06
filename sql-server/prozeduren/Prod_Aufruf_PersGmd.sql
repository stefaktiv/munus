USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersGmd] 
           
@intPers_ID				int,
@bPersGmd_inaktuell		bit		= NULL
		


AS  




SELECT		PersGmd_ID, Pers_ID, G.Gmd_ID, PersGmd_inaktuell, Gmd_Name, Gmd_Ort, Gmd_Konfession
			   
FROM		dbo.PersGmd PG

			INNER JOIN 
			dbo.Gemeinden G ON PG.Gmd_ID = G.Gmd_ID

WHERE		Pers_ID = @intPers_ID 

			AND (PersGmd_inaktuell = @bPersGmd_inaktuell OR @bPersGmd_inaktuell is null)




RETURN





GO
