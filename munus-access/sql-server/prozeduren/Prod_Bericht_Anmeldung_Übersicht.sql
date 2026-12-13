USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Anmeldung_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_Anmeldung_Übersicht] 


@intPersFZ_ID						int,
@strÜberschrift						nvarchar(150)	= NULL
		

AS


SELECT		PF.PersFZ_ID, P.Pers_ID, F.FZ_ID,
			Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, 
			FZ_Titel, FZ_Ort, FZ_Beginn, FZ_Ende,
			@strÜberschrift AS Überschrift

FROM		PersFZ PF

			INNER JOIN
			Personen P ON P.Pers_ID = PF.Pers_ID

			INNER JOIN
			Freizeiten F ON F.FZ_ID = PF.FZ_ID

WHERE		PersFZ_ID = @intPersFZ_ID




RETURN






GO
