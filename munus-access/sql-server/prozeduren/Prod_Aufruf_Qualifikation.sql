USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Qualifikation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Qualifikation] 
           
@intQF_ID		int,
@intAufrufart	int	= 1
		


AS  



-- Standardaufruf der QF-Daten
IF	@intAufrufart = 1

	BEGIN
	
	SELECT	QF_ID, ZQF_ID, Pers_ID, PersFZ_ID, VER_ID, QF_Status, QF_Art, QF_beschränkte_Gültigkeit, QF_gültig_von, QF_gültig_bis, 
			QF_Stufe, QF_Hinweistext, QF_Anlagedatum, QF_angelegt_durch, QF_Letzte_Änderung, QF_geändert_durch
	
	FROM	dbo.Qualifikationen
		   
	WHERE	QF_ID = @intQF_ID

	RETURN

	END








GO
