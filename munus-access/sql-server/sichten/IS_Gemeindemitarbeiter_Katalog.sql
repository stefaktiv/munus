USE [Munus]
GO
/****** Objekt:  View [dbo].[IS_Gemeindemitarbeiter_Katalog]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [dbo].[IS_Gemeindemitarbeiter_Katalog]
WITH SCHEMABINDING 
AS
SELECT        K36.Kat_ID, K36.Kat_Wert, K36.Kat_Klartext, COUNT_BIG(*) AS Kat_Anzahl_Werte
FROM            dbo.Katalogwerte AS K36 INNER JOIN
                         dbo.PersGmd_Mitarbeiter AS PGMA ON K36.Kat_Wert = PGMA.PGMA_Funktion
WHERE        (K36.Kat_Schlüssel = 36) AND (K36.Kat_inaktuell = 0) AND (K36.Kat_Wert <> 99999)
GROUP BY K36.Kat_Wert, K36.Kat_Klartext, K36.Kat_ID
GO
SET ARITHABORT ON
SET CONCAT_NULL_YIELDS_NULL ON
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
SET ANSI_PADDING ON
SET ANSI_WARNINGS ON
SET NUMERIC_ROUNDABORT OFF
GO
/****** Objekt:  Index [IX_Kat_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE UNIQUE CLUSTERED INDEX [IX_Kat_ID] ON [dbo].[IS_Gemeindemitarbeiter_Katalog]
(
	[Kat_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
