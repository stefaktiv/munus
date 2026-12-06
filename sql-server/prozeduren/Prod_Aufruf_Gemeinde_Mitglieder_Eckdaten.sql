USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeinde_Mitglieder_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeinde_Mitglieder_Eckdaten] 
           
@intGmd_ID		int
		

AS


SET NOCOUNT ON


SELECT		@intGmd_ID AS Gmd_ID, 

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID
						AND PersGmd_inaktuell = 0
						AND	PersGmd_Mitarbeiter = 1) AS Mitarbeiterzahl,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID
						AND PersGmd_inaktuell = 0
						AND	PersGmd_Mitglied = 1) AS Mitgliederzahl,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID
						AND PersGmd_inaktuell = 0
						AND	PersGmd_Freundesliste = 1) AS Freundeszahl,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID
						AND PersGmd_inaktuell = 0
						AND	PersGmd_Dauerbesuch = 1) AS Besucherzahl,

			(	SELECT	COUNT(*)
				FROM	PersGmd
				WHERE	Gmd_ID = @intGmd_ID
						AND PersGmd_inaktuell = 0
						AND	(PersGmd_Mitglied = 1 OR PersGmd_Dauerbesuch = 1 OR PersGmd_Dauerbesuch = 1)) AS Gesamtzahl




RETURN





GO
