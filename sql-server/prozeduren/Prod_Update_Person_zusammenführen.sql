USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Person_zusammenführen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_Person_zusammenführen] 
           
		@intPers_ID_1			int,
		@intPers_ID_2			int,
		@intAufrufart			int = 0
		

AS

SET NOCOUNT ON


DECLARE @strRückmeldung nvarchar(MAX)


-- Fehlaufrufe abfangen
IF	@intAufrufart = 0
	BEGIN
	SELECT 0 AS Anzahl_Gelöschte, 'Keine Aufrufart übergeben' AS Rückmeldung
	RETURN
	END


-- Überprüfung, ob die doppelten Personen ggf. gemeinsame Freizeitanmeldungen haben
IF	@intAufrufart = 1
	BEGIN
	
	SELECT	COUNT(FZ_ID) AS Anzahl
	FROM	dbo.PersFZ
	WHERE		Pers_ID = @intPers_ID_1
			AND FZ_ID IN	(	SELECT FZ_ID FROM dbo.PersFZ WHERE Pers_ID = @intPers_ID_2)
	
	RETURN
	END


-- Hier folgt die eigentliche Startroutine
IF	@intAufrufart = 2

	BEGIN

	/************************************************
	* 1. Adressverknüpfungen der Person übertragen *
	************************************************/
	BEGIN

			UPDATE	PersAdr

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					ADR_ID NOT IN (SELECT ADR_ID FROM PersAdr WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Adressverknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersAdr WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersAdr WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Adressverknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/************************************************************
	 * 2. Verknüpfung der Person zu einem Jugendring übertragen *
	 ************************************************************/
	BEGIN

			UPDATE	PersJUR

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					JUR_ID NOT IN (SELECT JUR_ID FROM PersJUR WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Jugendring-Verknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersJUR WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersJUR WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Jugendring-Verknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/**********************************************
	 * 3. E-Mailverknüpfung der Person übertragen *
	 **********************************************/
	BEGIN

			UPDATE	PersEmail

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					Email_ID NOT IN (SELECT Email_ID FROM PersEmail WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Emailverknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersEmail WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersEmail WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Emailverknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/********************************************************
	 * 4. Buchhaltungsverknüpfung der Person zusammenführen *
	 ********************************************************/
	BEGIN

			UPDATE	Buchungen

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2

			END



	/****************************************************
	 * 5. Freizeitanmeldungen der Person zusammenführen *
	 ****************************************************/
	BEGIN

			UPDATE	dbo.PersFZ

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					FZ_ID NOT IN (SELECT FZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID_1)

			END



	-- Doppelte Freizeitverknüpfungen löschen
	IF	(SELECT COUNT(*) FROM PersFZ WHERE Pers_ID = @intPers_ID_2) > 0 
		BEGIN
	
		-- Zusatzoptionen der doppelten Freizeitanmeldung löschen
		DELETE FROM PersFZRES WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID_2)
   
		-- Logfile der doppelten Freizeitanmeldung löschen
		DELETE FROM LogPersFZ WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID_2)
   
		-- Buchungen löschen, die keine EÜR-Relevanz haben
		DELETE	
		FROM		dbo.Buchungen 
		WHERE		PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID_2)
				AND BUA_ID IN ( SELECT BUA_ID FROM dbo.Buchungsart WHERE BUA_EÜR = 0)
   
	   -- TODO: Buchungen mit EÜR-Relevanz müssen auf die neue ID umgestellt werden

	   -- Jetzt die eigentlich doppelte Freizeitanmeldung löschen
		DELETE FROM PersFZ WHERE Pers_ID = @intPers_ID_2
		SET @strRückmeldung = @strRückmeldung + 'Achtung! Doppelte Freizeitverknüpfungen gelöscht' + CHAR(13) + CHAR(10)
		END



	/**************************************************************
	 * 6. Mitarbeiterdaten in einem Verband der Person zusammenführen *
	 **************************************************************/
	BEGIN

			UPDATE	PersVER

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					VER_ID NOT IN (SELECT VER_ID FROM PersVER WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Verbands-Verknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersVER WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersVER WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Verbands-Verknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/*******************************************************************
	 * 7. Mitarbeiterdaten in einer Gemeinde der Person zusammenführen *
	 *******************************************************************/
	BEGIN

			UPDATE	PersGmd

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					Gmd_ID NOT IN (SELECT Gmd_ID FROM PersGmd WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Gemeinde-Verknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersGmd WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersGmd WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Gemeinde-Verknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END




	/*************************************************
	 * 8. Kontoverknüpfung der Person zusammenführen *
	 *************************************************/
	 BEGIN

			UPDATE	PersKto

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					Kto_ID NOT IN (SELECT Kto_ID FROM PersKto WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Kontoverknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersKto WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersKto WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Kontoverknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/************************************************************
	 * 9. Verknüpfungen zu Rufnummern der Person zusammenführen *
	 ************************************************************/
	BEGIN

			UPDATE	PersTel

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2 AND
					Tel_ID NOT IN (SELECT Tel_ID FROM PersTel WHERE Pers_ID = @intPers_ID_1)

			END


	-- Doppelte Rufnummerverknüpfungen löschen
	IF (SELECT COUNT(*) FROM PersTel WHERE Pers_ID = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersTel WHERE Pers_ID = @intPers_ID_2
	   SET @strRückmeldung = @strRückmeldung + 'Doppelte Rufnummerverknüpfungen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/****************************************************************************
	 * 10. Beziehungen zu anderen Personen zusammenführen (je Paar eine         *
	 *     Beziehung, beide Richtungen)                                         *
	 ****************************************************************************/
	BEGIN

			-- Eine Beziehung zwischen den beiden zusammengeführten Personen entfällt
			DELETE FROM PersPers
			WHERE	(Pers_ID = @intPers_ID_1 AND Pers_ID_Bezugsperson = @intPers_ID_2)
				OR	(Pers_ID = @intPers_ID_2 AND Pers_ID_Bezugsperson = @intPers_ID_1)

			-- Beziehungen übernehmen, die die erste Person noch nicht hat
			UPDATE	PersPers
			SET		Pers_ID = @intPers_ID_1
			WHERE	Pers_ID = @intPers_ID_2 AND
					Pers_ID_Bezugsperson NOT IN (SELECT Pers_ID_Bezugsperson FROM PersPers WHERE Pers_ID = @intPers_ID_1)

			UPDATE	PersPers
			SET		Pers_ID_Bezugsperson = @intPers_ID_1
			WHERE	Pers_ID_Bezugsperson = @intPers_ID_2 AND
					Pers_ID NOT IN (SELECT Pers_ID FROM PersPers WHERE Pers_ID_Bezugsperson = @intPers_ID_1)

			END


	-- Doppelte Beziehungen löschen
	IF (SELECT COUNT(*) FROM PersPers WHERE Pers_ID = @intPers_ID_2 OR Pers_ID_Bezugsperson = @intPers_ID_2) > 0 
	   BEGIN
	   DELETE FROM PersPers WHERE Pers_ID = @intPers_ID_2 OR Pers_ID_Bezugsperson = @intPers_ID_2
	   SET @strRückmeldung = ISNULL(@strRückmeldung, '') + 'Doppelte Beziehungen zu anderen Personen gelöscht' + CHAR(13) + CHAR(10)
	   END



	/*******************************************************************************
	 * 11. Falls die Person Gruppenleiter war - diese Informationen zusammenführen *
	 *******************************************************************************/
	BEGIN

			UPDATE	Ressourcen

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2

			END



	/*********************************************************************************************************
	 * 12. In der Tabelle mit den Freizeitanmeldungen aus der Onlinekomponente muss die ID umgestellt werden *
	 *********************************************************************************************************/
	BEGIN

			UPDATE	dbo.XML

			SET		Pers_ID = @intPers_ID_1

			WHERE	Pers_ID = @intPers_ID_2

			END



	/******************************************************************************
	 * 12a. Verknüpfungen zu Organisationen und Kalendereinträgen übertragen;     *
	 *      bestehen sie bei beiden Personen, bleibt die der ersten Person stehen *
	 ******************************************************************************/
	BEGIN

			DELETE	OV2
			FROM	dbo.OrgVerknüpfung OV2
			WHERE	OV2.Pers_ID = @intPers_ID_2
				AND	EXISTS (SELECT 1 FROM dbo.OrgVerknüpfung OV1 WHERE OV1.Pers_ID = @intPers_ID_1 AND OV1.Org_ID = OV2.Org_ID)

			UPDATE	dbo.OrgVerknüpfung
			SET		Pers_ID = @intPers_ID_1
			WHERE	Pers_ID = @intPers_ID_2

			DELETE	KV2
			FROM	dbo.KalVerknüpfung KV2
			WHERE	KV2.Pers_ID = @intPers_ID_2
				AND	EXISTS (SELECT 1 FROM dbo.KalVerknüpfung KV1 WHERE KV1.Pers_ID = @intPers_ID_1 AND KV1.Kal_ID = KV2.Kal_ID)

			UPDATE	dbo.KalVerknüpfung
			SET		Pers_ID = @intPers_ID_1
			WHERE	Pers_ID = @intPers_ID_2

			END



	/*********************************************************
	 * 13. Letztlich noch die doppelte Person selbst löschen *
	 *********************************************************/
	BEGIN
		  DELETE FROM Personen WHERE Pers_ID=@intPers_ID_2
		  END



	SELECT @@ROWCOUNT AS Anzahl_Gelöschte, @strRückmeldung AS Rückmeldung

	RETURN @@ROWCOUNT

	END



RETURN



GO
