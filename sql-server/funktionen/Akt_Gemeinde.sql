USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Gemeinde]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Akt_Gemeinde]
	(	
	@intID						int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(



SELECT		P.Pers_ID, PK.PersGmd_ID, PK.Gmd_ID, Gmd_Name, Gmd_Ort,
			PersGmd_Mitglied, PersGmd_Freundesliste, PersGmd_Dauerbesuch, PersGmd_Mitarbeiter, PersGmd_Hauptamtlicher,
			PersGmd_Gemeindebrief, PersGmd_Sonntagsbrief, PersGmd_Musik, PersGmd_Technik, PersGmd_Seelsorge, PersGmd_Mitarbeiterpflege,
			PersGmd_Vorstandsmitglied, PersGmd_Ältester, PersGmd_Gemeindeleiter, PersGmd_Webmaster, PersGmd_Kassierer,
			PersGmd_KJE, PersGmd_Jugendarbeit, PersGmd_Teenagerarbeit, PersGmd_Jungschararbeit, PersGmd_Gemeindeunterricht,
			PersGmd_Kinderarbeit, PersGmd_Pfadfinderarbeit, PersGmd_Frauenarbeit, PersGmd_Männerarbeit, PersGmd_Seniorenarbeit,
			PersGmd_Pastor, PersGmd_Diakon, PersGmd_Hausmeister, PersGmd_Sonstige_Aufgabe
			   
FROM		dbo.Personen P
			
			INNER JOIN
			(	SELECT	PersGmd_ID, Pers_ID, Gmd_ID, 
						PersGmd_Mitglied, PersGmd_Freundesliste, PersGmd_Dauerbesuch, PersGmd_Mitarbeiter, PersGmd_Hauptamtlicher,
						PersGmd_Gemeindebrief, PersGmd_Sonntagsbrief, PersGmd_Musik, PersGmd_Technik, PersGmd_Seelsorge, PersGmd_Mitarbeiterpflege,
						PersGmd_Vorstandsmitglied, PersGmd_Ältester, PersGmd_Gemeindeleiter, PersGmd_Webmaster, PersGmd_Kassierer,
						PersGmd_KJE, PersGmd_Jugendarbeit, PersGmd_Teenagerarbeit, PersGmd_Jungschararbeit, PersGmd_Gemeindeunterricht,
						PersGmd_Kinderarbeit, PersGmd_Pfadfinderarbeit, PersGmd_Frauenarbeit, PersGmd_Männerarbeit, PersGmd_Seniorenarbeit,
						PersGmd_Pastor, PersGmd_Diakon, PersGmd_Hausmeister, PersGmd_Sonstige_Aufgabe, PersGmd_TS
				FROM	dbo.PersGmd WHERE PersGmd_inaktuell = 0) AS PK	ON	PK.Pers_ID = P.Pers_ID 

			INNER JOIN
			(	SELECT		Gmd_ID, Gmd_Name, Gmd_Ort
				FROM		dbo.Gemeinden 

			)	AS G ON G.Gmd_ID = PK.Gmd_ID

  WHERE		(P.Pers_ID = @intID OR @intID=0)
		
		AND
		
			((PK.PersGmd_TS IS NULL) OR
			(PK.PersGmd_ID =	(	SELECT TOP 1	PersGmd_ID
									FROM		(SELECT PersGmd_ID, Pers_ID, PersGmd_TS FROM dbo.PersGmd WHERE PersGmd_inaktuell = 0) AS PersGmd3		
									WHERE		Pers_ID = P.Pers_ID
											AND PersGmd_TS = (		SELECT		MAX(PersGmd_TS) AS Expr1
																	FROM		(SELECT PersGmd_ID, Pers_ID, PersGmd_TS FROM dbo.PersGmd WHERE PersGmd_inaktuell = 0) AS PersGmd2
																	WHERE		Pers_ID = P.Pers_ID))))


)
GO
