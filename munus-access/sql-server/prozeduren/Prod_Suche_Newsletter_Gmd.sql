USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_Gmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_Gmd] 
           
		@strNL_Konfession			nvarchar(50)		= NULL,
		@strNL_Erwachsenenverband		nvarchar(50)		= NULL,
		@strNL_Bezirk				nvarchar(50)		= NULL,
		@bNL_Brüdergemeinde			bit					= NULL,
		@bNL_Nicht_Brüdergemeinde	bit					= NULL,
		@strBundesland				nvarchar(50)		= NULL,
		@strBezirk					nvarchar(50)		= NULL,
		@strKreis					nvarchar(50)		= NULL
		

AS


SELECT	G.Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession, Gmd_Erwachsenenverband, Email_Adresse

FROM	dbo.Gemeinden as G	
		
		INNER JOIN
		Akt_Emailadresse_Gmd(0, NULL) AS PE ON PE.Gmd_ID = G.Gmd_ID
		
		LEFT OUTER JOIN
		Akt_Adresse_Gmd(0, NULL) AS PA ON PA.Gmd_ID = G.Gmd_ID  
	
WHERE	(Gmd_Konfession = @strNL_Konfession or @strNL_Konfession IS NULL)  AND
		(Gmd_Erwachsenenverband = @strNL_Erwachsenenverband or @strNL_Erwachsenenverband IS NULL)  AND
		(Gmd_Bezirk = @strNL_Bezirk or @strNL_Bezirk IS NULL)  AND
		(Gmd_Brüdergemeinde = 1 or @bNL_Brüdergemeinde IS NULL)  AND
		(Gmd_Brüdergemeinde = 0 or @bNL_Nicht_Brüdergemeinde IS NULL)  AND
		(Adr_Bundesland_Klartext = @strBundesland or @strBundesland IS NULL) AND
		(Adr_Bezirk_Klartext = @strBezirk or @strBezirk IS NULL) AND
		(Adr_Kreis_Klartext = @strKreis or @strKreis IS NULL) 
		   
GROUP BY Email_Adresse, G.Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession, Gmd_Erwachsenenverband


OPTION (RECOMPILE)



RETURN






GO
