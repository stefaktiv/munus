USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeit_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeit_Übersicht] 


@intFZ_ID						int,
@strÜberschrift					nvarchar(150)	= NULL
		


AS  


DECLARE	@strÜberschrift_Zusatz		nvarchar(20)



SELECT		FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, VER_ID, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Ende,
			FZ_Alter_min, FZ_Alter_max, FZ_Art, FZ_TN_max, FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_TN_min, 
			FZ_Preis, FZ_Anzahlung, FZ_Frühbucherrabatt, FZ_Frühbucherrabatt_Datum, FZ_Frühbucherrabatt_Preis,
			CASE WHEN FZ_Status <> 5 THEN @strÜberschrift ELSE 'ABGESAGT -' + @strÜberschrift END AS Überschrift,

			(	SELECT		COUNT(*)
				FROM		dbo.IS_Anmeldungen_Aktuell
				WHERE		FZ_ID = @intFZ_ID 
						AND	PersFZ_Status_Person < 300
			) AS Teilnehmerzahl

FROM		dbo.Freizeiten

WHERE		FZ_ID = @intFZ_ID



RETURN




GO
