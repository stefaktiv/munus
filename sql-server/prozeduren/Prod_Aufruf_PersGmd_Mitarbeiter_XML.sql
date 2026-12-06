USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersGmd_Mitarbeiter_XML]    Skriptdatum: 28.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersGmd_Mitarbeiter_XML]
		@intPersGmd_XML_ID		int,
		@intAufrufart			int		= 1
AS
/*****************************************************************************
 * Aufgaben einer Rückmeldung
 *   Aufrufart 1: nur Änderungen (Import Menü Gemeindemitarbeiter, Seite Mitarbeit)
 *   Aufrufart 2: alle gemeldeten Aufgaben (Bericht Person Mitarbeiterrückmeldung Aufgaben)
 *****************************************************************************/
SET NOCOUNT ON

SELECT		M.PGMX_ID,
			CASE M.PGMX_Änderung WHEN 0 THEN N'unverändert' WHEN 1 THEN N'neu' ELSE N'beendet' END	AS Änderung,
			M.PGMX_Änderung,
			COALESCE(K36.Kat_Klartext, N'Funktion ' + CAST(M.PGMA_Funktion AS nvarchar(10)))
				+ CASE WHEN M.PGMA_Funktion_Freitext IS NULL THEN N'' ELSE N': ' + M.PGMA_Funktion_Freitext END	AS Funktion,
			ISNULL(K35.Kat_Klartext, N'')															AS Art,
			CONVERT(nvarchar(10), CASE M.PGMX_Änderung WHEN 1 THEN M.PGMA_Beginn ELSE M.PGMA_Ende END, 104)	AS Datum,
			CASE M.PGMX_Status WHEN 0 THEN N'offen' WHEN 1 THEN N'übernommen' WHEN 2 THEN N'verworfen' ELSE N'' END	AS Status,
			M.PGMA_Beginn, M.PGMA_Ende,
			M.PGMX_Status
FROM		dbo.PersGmd_Mitarbeiter_XML M
			LEFT OUTER JOIN
			dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = M.PGMA_Funktion
			LEFT OUTER JOIN
			dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = M.PGMA_Art
WHERE		M.PersGmd_XML_ID = @intPersGmd_XML_ID
		AND	(@intAufrufart = 2 OR M.PGMX_Änderung > 0)
ORDER BY	M.PGMX_Änderung, M.PGMX_ID

RETURN
GO
