USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[FZ_Präp]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[FZ_Präp]
	(	
	@intPersFZ_ID				int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING 

AS  
RETURN 

(

SELECT		F.FZ_ID, 
			(CASE WHEN FZ_Titel_Geschlecht = 'die' THEN 'zur' ELSE
				CASE WHEN FZ_Titel_Geschlecht = 'der' OR FZ_Titel_Geschlecht = 'das' THEN 'zum' 
					ELSE 'zur/zum' END END) AS Präposition

FROM		dbo.Freizeiten F

			INNER JOIN
			dbo.PersFZ PFZ	ON PFZ.FZ_ID = F.FZ_ID
			
WHERE		PersFZ_ID = @intPersFZ_ID

)

GO
