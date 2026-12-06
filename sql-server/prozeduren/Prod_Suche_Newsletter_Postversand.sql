USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_Postversand]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_Postversand] 
           
		@dGeburtstag_von		date			= NULL,
		@dGeburtstag_bis		date			= NULL,
		@intGeschlecht			int				= NULL,
		@intFZ_ID_excl			int				= NULL,
		@intFZ_ID_incl_TN		int				= NULL,
		@intFZ_ID_incl_MA		int				= NULL,
		@dPersFZ_excl_von		date			= NULL,
		@dPersFZ_excl_bis		date			= NULL,
		@dPersFZ_incl_von_TN	date			= NULL,
		@dPersFZ_incl_bis_TN	date			= NULL,
		@dPersFZ_incl_von_MA	date			= NULL,
		@dPersFZ_incl_bis_MA	date			= NULL,
		@strBundesland			nvarchar(50)	= NULL,
		@strBezirk				nvarchar(50)	= NULL,
		@strKreis				nvarchar(50)	= NULL
		

AS


SELECT		P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,
			PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land

FROM		Personen P

			INNER JOIN
			Akt_Adresse(0, NULL) AS PA	ON PA.Pers_ID = P.Pers_ID   
			
			LEFT OUTER JOIN
			(SELECT PersFZ_ID, FZ_ID, Pers_ID, PersFZ_Status_Person FROM dbo.PersFZ WHERE PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste = 0) As PFZ ON PFZ.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			Freizeiten F				ON	PFZ.FZ_ID = F.FZ_ID 


WHERE				(Pers_Geburtsdatum <= @dGeburtstag_von OR @dGeburtstag_von IS NULL)

			AND		(Pers_Geburtsdatum >= @dGeburtstag_bis OR @dGeburtstag_bis IS NULL)

			AND		(Pers_Geschlecht = @intGeschlecht OR @intGeschlecht IS NULL)
	
			AND		((P.Pers_ID NOT IN (SELECT Pers_ID FROM [PersFZ] WHERE FZ_ID = @intFZ_ID_excl)) OR @intFZ_ID_excl IS NULL)
			
	        AND		((F.FZ_ID = @intFZ_ID_incl_TN AND PersFZ_Status_Person < 200) OR @intFZ_ID_incl_TN IS NULL)
				
	        AND		((F.FZ_ID = @intFZ_ID_incl_MA AND PersFZ_Status_Person >= 300) OR @intFZ_ID_incl_MA IS NULL)
		
			AND		((P.Pers_ID NOT IN	(	SELECT		Pers_ID 
											FROM		Freizeiten F 
														INNER JOIN 
														PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID 
											WHERE		FZ_Beginn >= @dPersFZ_excl_von 
													AND FZ_Ende <= @dPersFZ_excl_bis 
													AND PersFZ_Absage =0 
													AND PersFZ_Stornierung=0
													AND PersFZ_Warteliste=0)) OR @dPersFZ_excl_von IS NULL)
			
			AND		((P.Pers_ID IN		(	SELECT		Pers_ID 
											FROM		Freizeiten F 
														INNER JOIN 
														PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
											WHERE		PersFZ_Status_Person < 200
													AND FZ_Beginn	>= @dPersFZ_incl_von_TN 
													AND FZ_Ende		<= @dPersFZ_incl_bis_TN 
													AND PersFZ_Absage =0 
													AND PersFZ_Stornierung=0
													AND PersFZ_Warteliste=0)) OR @dPersFZ_incl_von_TN IS NULL)

			AND		((P.Pers_ID IN		(	SELECT		Pers_ID 
											FROM		Freizeiten F 
														INNER JOIN 
														PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
											WHERE		PersFZ_Status_Person >= 300
													AND FZ_Beginn	>= @dPersFZ_incl_von_MA 
													AND FZ_Ende		<= @dPersFZ_incl_bis_MA
													AND PersFZ_Absage =0 
													AND PersFZ_Stornierung=0
													AND	PersFZ_Warteliste=0)) OR @dPersFZ_incl_von_MA IS NULL)

			AND		(Adr_Bundesland_Klartext = @strBundesland OR @strBundesland IS NULL)
			AND		(Adr_Bezirk_Klartext = @strBezirk OR @strBezirk IS NULL)
			AND		(Adr_Kreis_Klartext = @strKreis OR @strKreis IS NULL)
                         
GROUP BY	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land



RETURN






GO
