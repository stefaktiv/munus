USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[PersFZ_GL]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[PersFZ_GL]
	(	
	@intID							int				= 0,
	@strZusatz						nvarchar(10)	= ''
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(



SELECT		@intID AS PersFZ_ID, (CASE WHEN P.Pers_ID IS NULL THEN NULL ELSE Pers_Vorname + ' ' + Pers_Nachname + @strZusatz END) AS Gruppenleiter

FROM		dbo.PersFZ PFZ

			INNER JOIN
			dbo.PersFZRes PFR	ON PFZ.PersFZ_ID = PFR.PersFZ_ID
			
			INNER JOIN
			dbo.Ressourcen R	ON PFR.Res_ID = R.Res_ID
			
			LEFT OUTER JOIN
			dbo.Personen P		ON R.Pers_ID = P.Pers_ID

WHERE		R.Res_Kategorie = 100
		AND PFZ.PersFZ_ID = @intID


)
GO
