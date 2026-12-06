USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Gemeinde_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_Gemeinde_Übersicht] 


@intGmd_ID						int,
@strÜberschrift					nvarchar(150)	= NULL
		

AS


SELECT		Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession, Gmd_Erwachsenenverband, Gmd_Bezirk, Gmd_Brüdergemeinde,
			Gmd_Homepage, @strÜberschrift AS Überschrift,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID AND
						PersGmd_inaktuell = 0 AND
						PersGmd_Mitglied = 1) AS Gemeindemitglieder,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID AND
						PersGmd_inaktuell = 0 AND
						PersGmd_Mitarbeiter = 1) AS Gemeindemitarbeiter,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID AND
						PersGmd_inaktuell = 0 AND
						PersGmd_Hauptamtlicher = 1) AS Hauptamtliche


FROM		dbo.Gemeinden

WHERE		Gmd_ID = @intGmd_ID



RETURN






GO
