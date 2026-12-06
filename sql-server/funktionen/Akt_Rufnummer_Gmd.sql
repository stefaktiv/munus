USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Rufnummer_Gmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Rufnummer_Gmd]
	(	
	@intID						int		= 0,
	@intTel_Handy				int		= NULL,
	@intTel_Fax					int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS

RETURN 

(



SELECT		G.Gmd_ID, PT.PersTel_ID, PT.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Handy, Tel_Fax
			   
FROM		dbo.Gemeinden G
			
			INNER JOIN
			(SELECT PersTel_ID, Tel_ID, Gmd_ID, PersTel_TS FROM dbo.PersTel WHERE PersTel_inaktuell = 0) AS PT	ON	PT.Gmd_ID = G.Gmd_ID 

			INNER JOIN
			(	SELECT		Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Handy, Tel_Fax 
				FROM		dbo.Rufnummern 
				WHERE		Tel_aktuell = 1
						AND	(Tel_Handy	= @intTel_Handy OR @intTel_Handy IS NULL)
						AND	(Tel_Fax	= @intTel_Fax OR @intTel_Fax IS NULL)

			)	AS E ON E.Tel_ID = PT.Tel_ID

  WHERE		(G.Gmd_ID = @intID OR @intID=0)
		
		AND
		
			((PT.PersTel_TS IS NULL) OR
			(PT.PersTel_ID =	(	SELECT TOP 1	PersTel_ID
									FROM		(SELECT PersTel_ID, Gmd_ID, PersTel_TS FROM dbo.PersTel WHERE PersTel_inaktuell = 0) AS PersTel3		
									WHERE		Gmd_ID = G.Gmd_ID
											AND PersTel_TS = (		SELECT		MAX(PersTel_TS) AS Expr1
																	FROM		(SELECT PersTel_ID, Gmd_ID, PersTel_TS FROM dbo.PersTel WHERE PersTel_inaktuell = 0) AS PersTel2
																	WHERE		Gmd_ID = G.Gmd_ID))))


)
GO
