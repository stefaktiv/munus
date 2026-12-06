USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersQF]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersQF] 
           
@intPers_ID				int
	


AS  



SELECT		QF_ID, ZQF_ID, Pers_ID, PersFZ_ID, QF.VER_ID, VER_Name, (CASE WHEN QF_Status = 2 THEN -1 ELSE 0 END) AS QF_Kopie, 
			QF_Art, K.Kat_Klartext AS QF_Art_Klartext, QF_beschränkte_Gültigkeit, QF_Stufe, K1.Kat_Klartext AS QF_Stufe_Klartext

FROM		dbo.Qualifikationen QF

			LEFT OUTER JOIN
			dbo.Verbände G			ON		QF.VER_ID = G.VER_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte K	ON		K.Kat_Schlüssel = 18
									AND	K.Kat_Wert = QF_Art

			LEFT OUTER JOIN
			dbo.Katalogwerte K1	ON		K1.Kat_Schlüssel = 19
									AND	K1.Kat_Wert = QF_Stufe


		   
WHERE		Pers_ID = @intPers_ID
        

RETURN




GO
