USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aktuelle_Versionsnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Aktuelle_Versionsnummer]

	@intTemp				int = 1


AS


SET NOCOUNT ON


BEGIN




SELECT		ACCDB.FE_ID				AS	FE_ID,
			ACCDB.FE_Version_Nr		AS	FE_Version_Nr,
			ACCDB.FE_Version_Datum	AS	FE_Version_Datum,
			'Munus'			AS	FE_Dateiname,
			'accdb'					AS	FE_Dateiendung,
			'Stefan Bauer'			AS	FE_Version_angelegt_durch,
			ACCDB.FE_ID				AS	ACCDB_FE_ID,
			ACCDB.FE_Typ			AS	ACCDB_FE_Typ,
			ACCDB.FE_Version_Nr		AS	ACCDB_FE_Version_Nr,
			ACCDB.FE_Version_Datum	AS	ACCDB_FE_Version_Datum,
			ACCDE.FE_ID				AS	ACCDE_FE_ID,
			ACCDE.FE_Typ			AS	ACCDE_FE_Typ,
			ACCDE.FE_Version_Nr		AS	ACCDE_FE_Version_Nr,
			ACCDE.FE_Version_Datum	AS	ACCDE_FE_Version_Datum,
            OB.FE_ID                AS  OB_FE_ID,
            OB.FE_Typ               AS  OB_FE_Typ,
            OB.FE_Version_Nr        AS  OB_FE_Version_Nr,
            OB.FE_Version_Datum     AS  OB_FE_Version_Datum,
			Icon.FE_ID              AS  Icon_FE_ID,
			Icon.FE_Typ				AS  Icon_FE_Typ,
            VU.FE_ID                AS  VU_FE_ID,
            VU.FE_Typ               AS  VU_FE_Typ,
            VU.FE_Version_Nr        AS  VU_FE_Version_Nr,
            VU.FE_Version_Datum     AS  VU_FE_Version_Datum

FROM	(
			SELECT		1 AS Temp, FE_ID, FE_Typ, FE_Version_Nr, FE_Version_Datum
	    
			FROM		Frontendspeicher

			WHERE		FE_Typ = 1
					AND	FE_Version_Nr = (	SELECT Max(FE_Version_Nr) 
											FROM Frontendspeicher	
											WHERE FE_Typ = 1)
 
		) AS ACCDB

		LEFT OUTER JOIN
		
		(
			SELECT		1 AS Temp, FE_ID, FE_Typ, FE_Version_Nr, FE_Version_Datum
	    
			FROM		Frontendspeicher

			WHERE		FE_Typ = 2
					AND	FE_Version_Nr = (	SELECT Max(FE_Version_Nr) 
											FROM Frontendspeicher	
											WHERE FE_Typ = 2)
 
		) AS ACCDE	ON ACCDB.Temp = ACCDE.Temp


		LEFT OUTER JOIN
		
		(
			SELECT		1 AS Temp, FE_ID, FE_Typ, FE_Version_Nr, FE_Version_Datum
	    
			FROM		Frontendspeicher

			WHERE		FE_Typ = 3
					AND	FE_Version_Nr = (	SELECT Max(FE_Version_Nr) 
											FROM Frontendspeicher	
											WHERE FE_Typ = 3)
 
		) AS OB	ON ACCDB.Temp = OB.Temp


		LEFT OUTER JOIN
		
		(
			SELECT		1 AS Temp, FE_ID, FE_Typ, FE_Version_Nr, FE_Version_Datum
	    
			FROM		Frontendspeicher

			WHERE		FE_Typ = 4
					AND	FE_Version_Nr = (	SELECT Max(FE_Version_Nr) 
											FROM Frontendspeicher	
											WHERE FE_Typ = 4)
 
		) AS Icon	ON ACCDB.Temp = Icon.Temp


		LEFT OUTER JOIN
		
		(
			SELECT		1 AS Temp, FE_ID, FE_Typ, FE_Version_Nr, FE_Version_Datum
	    
			FROM		Frontendspeicher

			WHERE		FE_Typ = 11
					AND	FE_Version_Nr = (	SELECT Max(FE_Version_Nr) 
											FROM Frontendspeicher	
											WHERE FE_Typ = 11)
 
		) AS VU	ON ACCDB.Temp = VU.Temp




RETURN 

END







GO
