USE [Munus]
GO
/****** Objekt:  View [dbo].[IS_Anmeldungen_Aktuell]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[IS_Anmeldungen_Aktuell]

WITH SCHEMABINDING 

AS

SELECT		PFZ.PersFZ_ID, PFZ.Pers_ID, PFZ.FZ_ID, PFZ.PersFZ_Status_Person, 
			(CASE WHEN PersFZ_Status_Person >= 100 AND PersFZ_Status_Person < 200 THEN 1 ELSE 0 END) AS PersFZ_IST_Teilnehmer, 
			(CASE WHEN PersFZ_Status_Person >= 200 AND PersFZ_Status_Person < 300 THEN 1 ELSE 0 END) AS PersFZ_IST_BP, 
			(CASE WHEN PersFZ_Status_Person >= 300 AND PersFZ_Status_Person < 400 THEN 1 ELSE 0 END) AS PersFZ_IST_Mitarbeiter, 
			P.Pers_Vorname, P.Pers_Nachname, P.Pers_Geburtsdatum, P.Pers_Geschlecht, P.Pers_Status, COUNT_BIG(*) AS COUNT

FROM		dbo.PersFZ AS PFZ

			INNER JOIN
			dbo.Personen AS P ON PFZ.Pers_ID = P.Pers_ID

WHERE		PFZ.PersFZ_Warteliste = 0
		AND	PFZ.PersFZ_Absage = 0
		AND PFZ.PersFZ_Stornierung = 0

GROUP BY	PFZ.PersFZ_ID, PFZ.Pers_ID, PFZ.FZ_ID, PFZ.PersFZ_Status_Person, P.Pers_Vorname, P.Pers_Nachname, P.Pers_Geburtsdatum, P.Pers_Geschlecht, P.Pers_Status
GO
SET ARITHABORT ON
SET CONCAT_NULL_YIELDS_NULL ON
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
SET ANSI_PADDING ON
SET ANSI_WARNINGS ON
SET NUMERIC_ROUNDABORT OFF
GO
/****** Objekt:  Index [IX_PersFZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE UNIQUE CLUSTERED INDEX [IX_PersFZ_ID] ON [dbo].[IS_Anmeldungen_Aktuell]
(
	[PersFZ_ID] ASC,
	[Pers_ID] ASC,
	[FZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
