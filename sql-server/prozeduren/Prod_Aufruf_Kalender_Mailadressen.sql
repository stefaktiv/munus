USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Kalender_Mailadressen]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Kalender_Mailadressen]

AS

-- E-Mail-Adressen (klein geschrieben) mit der Person, zu der sie gehören. Nur Adressen, die
-- genau einer Person zugeordnet sind (eine gemeinsame Familienadresse lässt keine eindeutige
-- Zuordnung zu). Der Outlookimport verknüpft damit die Teilnehmer eines Termins.

SET NOCOUNT ON

SELECT	LOWER(LTRIM(RTRIM(E.Email_Adresse))) AS Email_Adresse,
		MIN(PE.Pers_ID) AS Pers_ID
FROM	dbo.PersEmail PE
		INNER JOIN
		dbo.Emailadressen E		ON	E.Email_ID = PE.Email_ID
		INNER JOIN
		dbo.Personen P			ON	P.Pers_ID = PE.Pers_ID
WHERE	PE.PersEmail_inaktuell = 0
	AND	E.Email_Adresse LIKE N'%_@_%'
GROUP BY LOWER(LTRIM(RTRIM(E.Email_Adresse)))
HAVING	COUNT(DISTINCT PE.Pers_ID) = 1

RETURN
GO
