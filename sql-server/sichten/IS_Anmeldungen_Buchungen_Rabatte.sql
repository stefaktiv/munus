USE [Munus]
GO
/****** Objekt:  View [dbo].[IS_Anmeldungen_Buchungen_Rabatte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE VIEW [dbo].[IS_Anmeldungen_Buchungen_Rabatte]
WITH SCHEMABINDING 
AS

-- Die Berechnung mit ISNULL(JUR_ID, 1) ist ein Workaround/Trick, weil hier mit der aktuellen Programmierung immer NULL kommt. Damit steht im Ergebnis immer 1.
-- Ein indexed view lässt einen reinen Wert leider nicht zu
SELECT			PersFZ_ID, SUM(ISNULL(BU_Betrag, 0)) AS Anmeldung_Rabattsumme, COUNT_BIG(*) AS Anzahl_Rabatte
					   
FROM			dbo.Buchungen BU
							
WHERE			PersFZ_ID IS NOT NULL
			AND	BUA_ID > 150

GROUP BY		PersFZ_ID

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
CREATE UNIQUE CLUSTERED INDEX [IX_PersFZ_ID] ON [dbo].[IS_Anmeldungen_Buchungen_Rabatte]
(
	[PersFZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
