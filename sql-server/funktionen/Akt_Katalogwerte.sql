USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Katalogwerte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Akt_Katalogwerte]
	(	
	@intKat_Schlüssel					int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(

SELECT		Kat_ID, Kat_Wert, Kat_Klartext
FROM		dbo.Katalogwerte
WHERE		Kat_Schlüssel	=	@intKat_Schlüssel
		AND	Kat_inaktuell = 0	

)
GO
