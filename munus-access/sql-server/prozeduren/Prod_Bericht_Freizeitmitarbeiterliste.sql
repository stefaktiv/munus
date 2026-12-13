USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitmitarbeiterliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitmitarbeiterliste] 


@intFreizeit					int				= NULL,
@intEvent						int				= NULL,
@intSchulung					int				= NULL,
@bFreizeitleiter				bit				= NULL,
@bKassierer						bit				= NULL,
@bKüche							bit				= NULL,
@bMaterialwart					bit				= NULL,
@dDatumVon						date			= NULL,
@dDatumBis						date			= NULL

		

AS



SELECT		P.Pers_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Preis, FZ_Titel, Pers_Nachname, Pers_Vorname, 
			PersFZ_Freizeitleiter, PersFZ_Kassierer, PersFZ_Materialwart, PersFZ_Küche, 
			Tel_Vorwahl, Tel_Rufnummer, Email_Adresse

FROM		Personen P

			INNER JOIN
			PersFZ PFZ		ON	P.Pers_ID = PFZ.Pers_ID

			INNER JOIN
			Freizeiten F	ON	F.FZ_ID = PFZ.FZ_ID

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

			LEFT OUTER JOIN
			Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 
	
WHERE			PersFZ_Warteliste = 0 
			AND PersFZ_Absage = 0 
			AND PersFZ_Stornierung = 0 
			AND PersFZ_Status_Person >= 300
			AND (FZ_Beginn > @dDatumVon OR @dDatumVon IS NULL)
			AND (FZ_Beginn < @dDatumBis OR @dDatumBis IS NULL)
			AND (FZ_Art = @intFreizeit OR FZ_Art = @intEvent OR FZ_Art = @intSchulung)
			AND (PersFZ_Freizeitleiter = @bFreizeitleiter OR @bFreizeitleiter IS NULL) 
			AND	(PersFZ_Kassierer = @bKassierer OR @bKassierer IS NULL)
			AND	(PersFZ_Küche = @bKüche OR @bKüche IS NULL)
			AND (PersFZ_Materialwart = @bMaterialwart OR @bMaterialwart IS NULL)




RETURN






GO
