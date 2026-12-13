USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Prüfung_FÜZ_benötigt]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Prüfung_FÜZ_benötigt] 


@intPersFZ_ID				int
           
AS  



/************************************************
 * Prüfung ob ein Führungszeugnis benötigt wird *
 ************************************************/

--Wenn es sich gar nicht um eine relevante Mitarbeiteranmeldung handelt, dann aussteigen
IF (SELECT	COUNT(*)
    FROM		dbo.PersFZ
    WHERE		PersFZ_Status_Person >= 300 
			AND	PersFZ_ID = @intPersFZ_ID
    ) = 0
	BEGIN
	SELECT 0 as FÜZ_erforderlich
	RETURN
	END

--Wenn für die Freizeit gar kein Führungszeugnis verlangt wird, dann aussteigen
IF	(	SELECT		COUNT(*)
		FROM		dbo.PersFZ PFZ
				
					RIGHT OUTER JOIN 
					dbo.Freizeiten F		ON		PFZ.FZ_ID = F.FZ_ID
		
		WHERE		PersFZ_ID = @intPersFZ_ID 
				AND	FZ_Führungszeugnis_erforderlich = 1
	) = 0
	BEGIN
	SELECT 0 as FÜZ_erforderlich
	RETURN
	END


--Die Person hat ein Führungszeugnis, das jünger als 4 Jahre ist und keinen relevanten Eintrag hat
IF	(	SELECT		COUNT(*)
		FROM		dbo.PersFZ PFZ 
							
					LEFT OUTER JOIN 
					dbo.Führungszeugnisse FÜZ	ON	PFZ.Pers_ID = FÜZ.Pers_ID
		WHERE		PFZ.PersFZ_ID = @intPersFZ_ID 
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1460
				AND FÜZ_72a_Abs1_SGB_8 = 0
	) > 0
	BEGIN
	SELECT 0 as FÜZ_erforderlich
	RETURN
	END
					
-- Jetzt noch prüfen, ob ggf. ein Führungszeugnis vorhanden ist, dieses aber älter als 4 Jahre, aber jünger als 5 Jahre ist
IF (	SELECT		COUNT(*)
		FROM		dbo.PersFZ PFZ 
							
					LEFT OUTER JOIN 
					dbo.Führungszeugnisse FÜZ	ON	PFZ.Pers_ID = FÜZ.Pers_ID
		WHERE		PFZ.PersFZ_ID = @intPersFZ_ID 
				AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
				AND FÜZ_72a_Abs1_SGB_8 = 0
	) > 0
	BEGIN
	SELECT 2 as FÜZ_erforderlich
	RETURN
	END


--Kein Führungszeugnis vorhanden - es wird aber eines benötigt
SELECT 1 as FÜZ_erforderlich


RETURN






GO
