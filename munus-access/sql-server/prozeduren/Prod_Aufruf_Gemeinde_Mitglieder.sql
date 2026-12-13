USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeinde_Mitglieder]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeinde_Mitglieder] 
           
@intGmd_ID		int
		

AS


SET NOCOUNT ON


SELECT		PersGmd_ID, PGM.Pers_ID, Gmd_ID, 
			PersGmd_Mitglied, PersGmd_Freundesliste, PersGmd_Dauerbesuch, PersGmd_inaktuell,
			P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, P.Pers_Geschlecht

FROM		dbo.Personen P 
			INNER JOIN
			dbo.PersGmd PGM ON P.Pers_ID = PGM.Pers_ID

WHERE		Gmd_ID = @intGmd_ID

ORDER BY	P.Pers_Nachname, P.Pers_Vorname


RETURN





GO
