USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersGmd_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_PersGmd_XML] 

		@intPersGmd_XML_ID				int,
		@intAktion						int,
		@intBenutzer_ID				int,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang




AS

DECLARE @strRückmeldung	nvarchar(MAX)


-- Rückmeldung leeren
SET @strRückmeldung = ''


SET NOCOUNT ON


--	Ein Datensatz soll nur auf "bearbeitet" oder "nicht bearbeitet" gestellt werden
IF	@intAktion = 0 OR @intAktion = 1
	
	BEGIN

	UPDATE	PersGmd_XML 

	SET		GM_bearbeitet = @intAktion

	WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID

	-- Anzahl der geänderten Zeilen ausgeben
	SELECT @@ROWCOUNT AS Trefferzahl

	RETURN

	END




--	Abarbeitung eines neu importierten Datensatzes mit Markierung "aktuell"
IF	@intAktion = 2
	
	BEGIN

	-- a) Änderungsdatum der Person heraufsetzen
	UPDATE	Personen
	SET		Pers_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
			Pers_geändert_durch		= @intBenutzer_ID,
			Pers_Änderungshinweis = @strÄnderungshinweis
	WHERE	Pers_ID =	(	SELECT	Pers_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)			

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Personen: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10) 


	-- b) Änderungsdatum der Adresse und Adressverknüpfung heraufsetzen
	UPDATE	Adressen
	SET		Adr_aktuell				= 1,
			Adr_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
			Adr_geändert_durch		= @intBenutzer_ID,
			Adr_Änderungshinweis = @strÄnderungshinweis
	WHERE	Adr_ID =	(	SELECT	Adr_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Adressen: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)

	
	UPDATE		PersAdr
	SET			PersAdr_inaktuell		= 0,
				PersAdr_inaktuell_seit	= NULL,
				PersAdr_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				PersAdr_geändert_durch	= @intBenutzer_ID,
				PersAdr_Änderungshinweis = @strÄnderungshinweis
	WHERE		Adr_ID =	(	SELECT	Adr_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)
			AND	Pers_ID	=	(	SELECT	Pers_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Adressverknüpfungen: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)



	-- c) Änderungsdatum der E-Mailadresse und Verknüpfung zur E-Mailadresse heraufsetzen
	UPDATE	Emailadressen
	SET		Email_aktuell				= 1,
			Email_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
			Email_geändert_durch		= @intBenutzer_ID,
			Email_Änderungshinweis = @strÄnderungshinweis
	WHERE	Email_ID =	(	SELECT	Email_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte E-Mailadressen: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)

	
	UPDATE		PersEmail
	SET			PersEmail_inaktuell		= 0,
				PersEmail_inaktuell_seit	= NULL,
				PersEmail_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				PersEmail_geändert_durch	= @intBenutzer_ID,
				PersEmail_Änderungshinweis = @strÄnderungshinweis
	WHERE		Email_ID =	(	SELECT	Email_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)
			AND	Pers_ID	=	(	SELECT	Pers_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Verknüpfungen zu E-Mailadressen: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)



	-- d) Änderungsdatum der Rufnummer und Verknüpfung zur Rufnummer heraufsetzen
	UPDATE	Rufnummern
	SET		Tel_aktuell				= 1,
			Tel_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
			Tel_geändert_durch		= @intBenutzer_ID,
			Tel_Änderungshinweis = @strÄnderungshinweis
	WHERE	Tel_ID =	(	SELECT	Tel_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Rufnummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)

	
	UPDATE		PersTel
	SET			PersTel_inaktuell		= 0,
				PersTel_inaktuell_seit	= NULL,
				PersTel_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				PersTel_geändert_durch	= @intBenutzer_ID,
				PersTel_Änderungshinweis = @strÄnderungshinweis
	WHERE		Tel_ID =	(	SELECT	Tel_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)
			AND	Pers_ID	=	(	SELECT	Pers_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Verknüpfungen zu Rufnummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)



	-- e) Änderungsdatum der Handynummer und Verknüpfung zur Handynummer heraufsetzen
	UPDATE	Rufnummern
	SET		Tel_aktuell				= 1,
			Tel_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
			Tel_geändert_durch		= @intBenutzer_ID,
			Tel_Änderungshinweis = @strÄnderungshinweis
	WHERE	Tel_ID =	(	SELECT	Handy_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Handynummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)

	
	UPDATE		PersTel
	SET			PersTel_inaktuell		= 0,
				PersTel_inaktuell_seit	= NULL,
				PersTel_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				PersTel_geändert_durch	= @intBenutzer_ID,
				PersTel_Änderungshinweis = @strÄnderungshinweis
	WHERE		Tel_ID =	(	SELECT	Handy_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)
			AND	Pers_ID	=	(	SELECT	Pers_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Verknüpfungen zu Handynummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)



	-- f) Änderungsdatum der Faxnummer und Verknüpfung zur Faxnummer heraufsetzen
	UPDATE	Rufnummern
	SET		Tel_aktuell				= 1,
			Tel_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
			Tel_geändert_durch		= @intBenutzer_ID,
			Tel_Änderungshinweis = @strÄnderungshinweis
	WHERE	Tel_ID =	(	SELECT	Fax_ID
							FROM	PersGmd_XML
							WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Faxnummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)

	
	UPDATE		PersTel
	SET			PersTel_inaktuell		= 0,
				PersTel_inaktuell_seit	= NULL,
				PersTel_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				PersTel_geändert_durch	= @intBenutzer_ID,
				PersTel_Änderungshinweis = @strÄnderungshinweis
	WHERE		Tel_ID =	(	SELECT	Fax_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)
			AND	Pers_ID	=	(	SELECT	Pers_ID
								FROM	PersGmd_XML
								WHERE	PersGmd_XML_ID = @intPersGmd_XML_ID)

	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Verknüpfungen zu Faxnummern: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)


	-- g) Jetzt noch die Gemeindemitarbeit selbst aktualisieren
	UPDATE		PG

	SET			PersGmd_inaktuell			= 0,
				PersGmd_inaktuell_seit		= NULL,
				PersGmd_Link_bestätigt_am	= GM_Link_bestätigt_am,
				PersGmd_Link_bestätigt_IP	= GM_Link_bestätigt_IP,
				PersGmd_Letzte_Änderung		= CONVERT(DATE, GETDATE()),
				PersGmd_geändert_durch		= @intBenutzer_ID,
				PersGmd_Änderungshinweis = @strÄnderungshinweis
	
	FROM		PersGmd PG

				INNER JOIN
				PersGmd_XML PGX ON PG.PersGmd_ID = PGX.PersGmd_ID
	
	WHERE		PersGmd_XML_ID = @intPersGmd_XML_ID


	IF	@@ROWCOUNT > 0
		SET @strRückmeldung = @strRückmeldung + 'Aktualisierte Verknüpfungen zur Gemeinde: ' + CONVERT(varchar, @@ROWCOUNT) + CHAR(13) + CHAR(10)


	-- Ergebnis zurückgeben & Datensatz als bearbeitet markieren
	IF	@strRückmeldung = ''
		BEGIN
		SELECT 0 AS Geänderte_Datensätze
		END
		ELSE
		BEGIN
		UPDATE PersGmd_XML SET GM_bearbeitet = 1 WHERE PersGmd_XML_ID = @intPersGmd_XML_ID
		SELECT 1 AS Geänderte_PersGmd_XML_ID, @strRückmeldung AS Rückmeldungen
		END


	END


--	Abarbeitung eines neu importierten Datensatzes mit Markierung "inaktuell"
IF	@intAktion = 3
	
	BEGIN

	UPDATE	PG

	SET		PersGmd_Link_bestätigt_am = GM_Link_bestätigt_am,
			PersGmd_Link_bestätigt_IP = GM_Link_bestätigt_IP,
			PersGmd_Link_inaktuell_am = GM_Link_inaktuell_am,
			PersGmd_Link_inaktuell_IP = GM_Link_inaktuell_IP,
			PersGmd_inaktuell = 1,
			PersGmd_inaktuell_seit = GM_Link_bestätigt_am,
			PersGmd_Letzte_Änderung = CONVERT(DATE, GETDATE()),
			PersGmd_geändert_durch = @intBenutzer_ID,
			PersGmd_Änderungshinweis = @strÄnderungshinweis

	FROM	PersGmd PG

			INNER JOIN
			PersGmd_XML PGX	ON	PG.PersGmd_ID = PGX.PersGmd_ID

	WHERE	PGX.PersGmd_XML_ID = @intPersGmd_XML_ID
	DECLARE @intAnzahl int = @@ROWCOUNT
	-- 28.11.2026: Mit der Mitarbeit enden auch alle aktiven Funktionen zur Gemeindemitarbeit
	UPDATE	PGMA
	SET		PGMA_inaktuell			= 1,
			PGMA_Ende				= COALESCE(PGMA.PGMA_Ende, CONVERT(date, PGX.GM_Link_bestätigt_am), CONVERT(date, GETDATE())),
			PGMA_Letzte_Änderung	= CONVERT(date, GETDATE()),
			PGMA_TS					= SYSDATETIME()
	FROM	dbo.PersGmd_Mitarbeiter PGMA
			INNER JOIN
			PersGmd_XML PGX	ON	PGMA.PersGmd_ID = PGX.PersGmd_ID
	WHERE	PGX.PersGmd_XML_ID = @intPersGmd_XML_ID
		AND	PGMA.PGMA_inaktuell = 0
	-- Anzahl der geänderten Zeilen ausgeben
	SELECT @intAnzahl AS Trefferzahl
	RETURN
	END



RETURN 





GO
