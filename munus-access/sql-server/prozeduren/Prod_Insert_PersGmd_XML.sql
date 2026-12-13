USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersGmd_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_PersGmd_XML]

	@strXML				XML,
	@intBenutzer_ID	int


AS

DECLARE @intPersGmd_XML_ID      int
DECLARE @xmlDaten              XML


-- Falls die temporäre Tabelle versehentlich noch existiert, dann löschen
IF	object_id(N'tempdb..##PersGmd_XML_temp') is not null
	DROP TABLE [##PersGmd_XML_temp]


EXEC Prod_Insert_PersGmd_XML_temp_Tabelle @strXML

EXEC Prod_Insert_PersGmd_XML_Update @intBenutzer_ID

-- Aufgaben einer Rückmeldung mit Status 2 "Angaben ändern" speichern: neue Aufgaben (PGMA_ID = 0)
-- und beendete Aufgaben (PGMA_inaktuell = -1) werden im "Import Menü Gemeindemitarbeiter" übernommen
-- oder verworfen (Prod_Update_PersGmd_Mitarbeiter_XML); unverändert bestätigte Aufgaben werden für den
-- Bericht "Bericht Person Mitarbeiterrückmeldung" mit Status 3 gespeichert
SET @xmlDaten = dbo.XML_Vorbereitung(@strXML)

INSERT INTO dbo.PersGmd_Mitarbeiter_XML (	PersGmd_XML_ID, PersGmd_ID, PGMA_ID_online, PGMA_ID, PGMA_Art, PGMA_Funktion,
											PGMA_Funktion_Freitext, PGMA_Beginn, PGMA_Ende, PGMA_online_angelegt_durch,
											PGMX_Änderung, PGMX_Status)
SELECT		PGX.PersGmd_XML_ID, PGX.PersGmd_ID, A.PGMA_ID_online, NULLIF(A.PGMA_ID, 0), A.PGMA_Art, A.PGMA_Funktion,
			NULLIF(A.PGMA_Funktion_Freitext, N''), A.PGMA_Beginn, A.PGMA_Ende, A.PGMA_online_angelegt_durch,
			CASE WHEN ISNULL(A.PGMA_ID, 0) = 0 THEN 1 WHEN ISNULL(A.PGMA_inaktuell, 0) <> 0 THEN 2 ELSE 0 END,
			CASE WHEN ISNULL(A.PGMA_ID, 0) = 0 OR ISNULL(A.PGMA_inaktuell, 0) <> 0 THEN 0 ELSE 3 END
FROM		(	SELECT	G.g.value('(GM_ID/text())[1]', 'int')									AS GM_ID,
						X.a.value('(PGMA_ID_online/text())[1]', 'int')							AS PGMA_ID_online,
						X.a.value('(PGMA_ID/text())[1]', 'int')									AS PGMA_ID,
						X.a.value('(PGMA_Art/text())[1]', 'int')								AS PGMA_Art,
						X.a.value('(PGMA_Funktion/text())[1]', 'int')							AS PGMA_Funktion,
						X.a.value('(PGMA_Funktion_Freitext/text())[1]', 'nvarchar(100)')		AS PGMA_Funktion_Freitext,
						X.a.value('(PGMA_Beginn/text())[1]', 'date')							AS PGMA_Beginn,
						X.a.value('(PGMA_Ende/text())[1]', 'date')								AS PGMA_Ende,
						X.a.value('(PGMA_inaktuell/text())[1]', 'int')							AS PGMA_inaktuell,
						X.a.value('(PGMA_online_angelegt_durch/text())[1]', 'nvarchar(100)')	AS PGMA_online_angelegt_durch
				FROM	@xmlDaten.nodes('/Mitarbeiterdaten/Gemeindemitarbeiter') AS G(g)
						CROSS APPLY G.g.nodes('Aufgaben/Aufgabe') AS X(a)
			) AS A
			CROSS APPLY (	SELECT TOP 1 PersGmd_XML_ID, PersGmd_ID, GM_Status
							FROM	dbo.PersGmd_XML
							WHERE	GM_ID = A.GM_ID
							ORDER BY PersGmd_XML_ID DESC) AS PGX
WHERE		PGX.GM_Status = 2
		AND	NOT EXISTS (	SELECT	1
							FROM	dbo.PersGmd_Mitarbeiter_XML M
							WHERE	M.PersGmd_XML_ID = PGX.PersGmd_XML_ID
								AND	M.PGMA_ID_online = A.PGMA_ID_online)


SELECT	PersGmd_XML_ID, PersGmd_ID, GM_ID, GM_Link_ZC, GM_Status
FROM	PersGmd_XML
WHERE	PersGmd_ID IN	(	SELECT PersGmd_ID
							FROM ##PersGmd_XML_temp) 
		AND GM_bearbeitet = 0


DROP TABLE ##PersGmd_XML_temp


RETURN



GO
