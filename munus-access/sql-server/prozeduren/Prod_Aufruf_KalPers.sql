USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_KalPers]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_KalPers] 

@intKal_ID		int

AS  

-- Personen, die mit einem Kalendereintrag verknüpft sind (Kalender Menü, Reiter Personen);
-- KalVer_inaktuell als -1/0 wie ein Ja/Nein-Feld in Access

SET NOCOUNT ON

SELECT		KV.KalPers_ID, KV.Kal_ID, -CAST(KV.KalVer_inaktuell AS int) AS KalVer_inaktuell,
			P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, P.Pers_Geschlecht,
			PA.Adr_Ort, PE.Email_Adresse

FROM		dbo.KalVerknüpfung KV

			INNER JOIN
			dbo.Personen P	ON	P.Pers_ID = KV.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

WHERE		KV.Kal_ID = @intKal_ID

RETURN
GO
