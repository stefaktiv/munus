USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_PersFZ] 
           
@intPers_ID				int,
@bPersFZ_inaktuell		bit				= NULL,
@bFilterMitarbeiter		bit				= NULL,
@strFilterFreizeiten	varchar(20)		= NULL		



AS  




SELECT PersFZ_ID, F.FZ_ID, PersFZ_Status_Person, FZ_Art, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, Pers_ID, PersFZ_Warteliste,
	   
	   (CASE WHEN PersFZ_Status_Person >= 300 THEN 1 ELSE 0 END) AS Pers_Ist_Mitarbeiter, 
       
	   (CASE WHEN PersFZ_Stornierung = 1 OR
                  PersFZ_Absage = 1 THEN 1 ELSE 0 END) AS PersFZ_inaktuell


FROM	dbo.Freizeiten F

		INNER JOIN 
		dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

		   
WHERE	Pers_ID = @intPers_ID 

        AND ((PersFZ_Stornierung = @bPersFZ_inaktuell OR PersFZ_Absage = @bPersFZ_inaktuell)  OR @bPersFZ_inaktuell is null)

		AND (PersFZ_Status_Person < 300 OR @bFilterMitarbeiter is null)

		AND (FZ_Art = @strFilterFreizeiten OR @strFilterFreizeiten is null)



RETURN



GO
