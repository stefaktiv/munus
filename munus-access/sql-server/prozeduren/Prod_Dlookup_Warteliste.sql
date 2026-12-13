USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup_Warteliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Dlookup_Warteliste] 

@intPersFZ_ID					int	= 0,
@intFZ_ID						int	= 0,
@intPers_Geschlecht				int = 0


AS

DECLARE @intAnzahlFreiePlätze	int
DECLARE @intAnzahlAufWarteliste	int



-- *** 1. Variante - eine Anmelde-ID, aber keine FZ-ID wurde übergeben ***
IF	@intPersFZ_ID > 0 AND @intFZ_ID = 0

	BEGIN

	-- FZ-ID der Anmeldung holen
	SET @intFZ_ID = (SELECT FZ_ID FROM PersFZ WHERE PersFZ_ID = @intPersFZ_ID)

	-- Geschlecht der Person holen
	SET @intPers_Geschlecht = (SELECT Pers_Geschlecht FROM PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID WHERE PersFZ_ID = @intPersFZ_ID)



	-- Prüfung, ob das Geschlecht egal ist
	IF	(	SELECT		FZ_TN_Geschlecht_egal
			FROM		PersFZ PFZ INNER JOIN Freizeiten F ON PFZ.FZ_ID = F.FZ_ID
			WHERE		PersFZ_ID = @intPersFZ_ID) = 1


		-- Das Geschlecht der Freizeitteilnehmer ist egal
		BEGIN

		-- Es gibt noch freie Plätze
		IF	(	SELECT FZ_TN_max FROM Freizeiten WHERE FZ_ID = @intFZ_ID) >
			(	SELECT			COUNT(*)
				FROM			PersFZ PFZ
				WHERE			FZ_ID = @intFZ_ID
						AND		PersFZ_ID <> @intPersFZ_ID
						AND		PersFZ_Status_Person < 300
						AND		PersFZ_Warteliste = 0
						AND		PersFZ_Absage = 0
						AND		PersFZ_Stornierung = 0)
			
			BEGIN
			SELECT 1 AS TREFFER
			RETURN
			END

			-- Keine freien Plätze mehr vorhanden - Geschlecht egal
			ELSE
				
			BEGIN
			SELECT 2 AS Treffer
			RETURN
			END	

		END


		-- Das Geschlecht der Freizeitteilnehmer ist NICHT egal
		ELSE

		BEGIN

		-- Prüfung, ob ein Geschlecht beim TN eingetragen ist - sonst aussteigen
		IF	@intPers_Geschlecht IS NULL OR @intPers_Geschlecht = 30
			BEGIN
			SELECT -1 AS Treffer
			RETURN
			END

		-- Freie Plätze bei männlichen Teilnehmern prüfen
		IF	@intPers_Geschlecht = 10
			BEGIN
	
			IF	(	SELECT FZ_TN_max_männlich FROM Freizeiten WHERE FZ_ID = @intFZ_ID) >
				(	SELECT			COUNT(*)
					FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
					WHERE			FZ_ID = @intFZ_ID
							AND		Pers_Geschlecht = 10
							AND		PersFZ_ID <> @intPersFZ_ID
							AND		PersFZ_Status_Person < 300
							AND		PersFZ_Warteliste = 0
							AND		PersFZ_Absage = 0
							AND		PersFZ_Stornierung = 0)
			
				-- Es ist noch ein Platz für einen männlichen Teilnehmer vorhanden
				BEGIN
				SELECT 1 AS Treffer
				RETURN
				END
					
				-- Es ist kein Platz mehr für einen männlichen Teilnehmer vorhanden
				ELSE
				BEGIN
				SELECT 3 AS Treffer
				RETURN
				END
					

			END


		-- Freie Plätze bei weiblich Teilnehmern prüfen
		IF	@intPers_Geschlecht = 20
			BEGIN
				
			IF	(	SELECT FZ_TN_max_weiblich FROM Freizeiten WHERE FZ_ID = @intFZ_ID) >
				(	SELECT			COUNT(*)
					FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
					WHERE			FZ_ID = @intFZ_ID
							AND		Pers_Geschlecht = 20
							AND		PersFZ_ID <> @intPersFZ_ID
							AND		PersFZ_Status_Person < 300
							AND		PersFZ_Warteliste = 0
							AND		PersFZ_Absage = 0
							AND		PersFZ_Stornierung = 0)
				
				-- Es ist noch ein Platz für eine Teilnehmerin vorhanden
				BEGIN
				SELECT 1 AS Treffer
				RETURN
				END

				-- Es ist kein Platz mehr für eine Teilnehmerin vorhanden
				ELSE
				BEGIN
				SELECT 4 AS Treffer
				RETURN
				END


			END

		END


	-- Fehlerroutine, falls der Quelltext hierher kommt
	SELECT 0 AS Treffer
	RETURN

	END



-- *** 2. Variante - eine Freizeit-ID wurde übergeben ***
IF	@intFZ_ID > 0

	BEGIN

	-- Prüfung, ob das Geschlecht egal ist
	IF	(	SELECT FZ_TN_Geschlecht_egal FROM Freizeiten WHERE FZ_ID = @intFZ_ID) = 1

		-- Das Geschlecht der Freizeitteilnehmer ist egal
		BEGIN

		-- Anzahl freier Plätze bestimmen
		SET @intAnzahlFreiePlätze = (
									(	SELECT FZ_TN_max FROM Freizeiten WHERE FZ_ID = @intFZ_ID) -
									(	SELECT			COUNT(*)
										FROM			PersFZ PFZ
										WHERE			FZ_ID = @intFZ_ID
												AND		PersFZ_Status_Person < 300
												AND		PersFZ_Warteliste = 0
												AND		PersFZ_Absage = 0
												AND		PersFZ_Stornierung = 0))
		
		-- Anzahl auf Warteliste bestimmen
		SET @intAnzahlAufWarteliste = (	SELECT			COUNT(*)
										FROM			PersFZ PFZ
										WHERE			FZ_ID = @intFZ_ID
												AND		PersFZ_Status_Person < 300
												AND		PersFZ_Warteliste = 1
												AND		PersFZ_Absage = 0
												AND		PersFZ_Stornierung = 0
												AND		(PersFZ_ID <> @intPersFZ_ID OR @intPersFZ_ID = 0))


		-- Es gibt keine Warteliste - aussteigen
		If	@intAnzahlAufWarteliste = 0
			BEGIN
			SELECT -1 AS Treffer
			RETURN
			END

		-- Es gibt eine Warteliste - allerdings ist kein Platz mehr frei - aussteigen
		IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze < 1
			BEGIN
			SELECT -2 AS Treffer
			RETURN
			END
		
		-- Es gibt eine Warteliste, aber auch vorher wäre bereits ein Platz frei gewesen - aussteigen
		IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze > 1
			BEGIN
			SELECT -3 AS Treffer
			RETURN
			END

		-- Es gibt eine Warteliste und ein Platz wurde frei -> ID des zuerst angemeldeten TN suchen
		IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze = 1
			BEGIN
			
			SELECT TOP 1	PersFZ_ID
			FROM			PersFZ
			WHERE			FZ_ID = @intFZ_ID
					AND		PersFZ_Status_Person < 300
					AND		PersFZ_Warteliste = 1
					AND		PersFZ_Absage = 0
					AND		PersFZ_Stornierung = 0
					AND		(PersFZ_ID <> @intPersFZ_ID OR @intPersFZ_ID = 0)
			ORDER BY		PersFZ_Anmeldedatum

			RETURN
			END

		-- Fehlerbehandlung
		SELECT 0 AS Treffer
		RETURN
		END

		
		-- Das Geschlecht des TN ist nicht egal		
		ELSE
		BEGIN


		-- Es wird nach männlichen TN selektiert
		If	@intPers_Geschlecht = 10

			BEGIN

			-- Anzahl freier Plätze bestimmen
			SET @intAnzahlFreiePlätze = (
										(	SELECT FZ_TN_max_männlich FROM Freizeiten WHERE FZ_ID = @intFZ_ID) -
										(	SELECT			COUNT(*)
											FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
											WHERE			FZ_ID = @intFZ_ID
													AND		Pers_Geschlecht = 10
													AND		PersFZ_Status_Person < 300
													AND		PersFZ_Warteliste = 0
													AND		PersFZ_Absage = 0
													AND		PersFZ_Stornierung = 0))
				
			-- Anzahl auf Warteliste bestimmen
			SET @intAnzahlAufWarteliste = (	SELECT			COUNT(*)
											FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
											WHERE			FZ_ID = @intFZ_ID
													AND		Pers_Geschlecht = 10
													AND		PersFZ_Status_Person < 300
													AND		PersFZ_Warteliste = 1
													AND		PersFZ_Absage = 0
													AND		PersFZ_Stornierung = 0)


			-- Es gibt keine Warteliste - aussteigen
			If	@intAnzahlAufWarteliste = 0
				BEGIN
				SELECT -1 AS Treffer
				RETURN
				END

			-- Es gibt eine Warteliste - allerdings ist kein Platz mehr frei - aussteigen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze < 1
				BEGIN
				SELECT -4 AS Treffer
				RETURN
				END
		
			-- Es gibt eine Warteliste, aber auch vorher wäre bereits ein Platz frei gewesen - aussteigen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze > 1
				BEGIN
				SELECT -5 AS Treffer
				RETURN
				END

			-- Es gibt eine Warteliste und ein Platz wurde frei -> ID des zuerst angemeldeten TN suchen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze = 1
				BEGIN
			
				SELECT TOP 1	PersFZ_ID
				FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
				WHERE			FZ_ID = @intFZ_ID
						AND		Pers_Geschlecht = 10
						AND		PersFZ_Status_Person < 300
						AND		PersFZ_Warteliste = 1
						AND		PersFZ_Absage = 0
						AND		PersFZ_Stornierung = 0
						AND		(PersFZ_ID <> @intPersFZ_ID OR @intPersFZ_ID = 0)
				ORDER BY		PersFZ_Anmeldedatum

				RETURN
				END

			-- Fehlerbehandlung
			SELECT 0 AS Treffer
			RETURN
			END


		-- Es wird nach weiblichen TN selektiert
		If	@intPers_Geschlecht = 20

			BEGIN

			-- Anzahl freier Plätze bestimmen
			SET @intAnzahlFreiePlätze = (
										(	SELECT FZ_TN_max_weiblich FROM Freizeiten WHERE FZ_ID = @intFZ_ID) -
										(	SELECT			COUNT(*)
											FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
											WHERE			FZ_ID = @intFZ_ID
													AND		Pers_Geschlecht = 20
													AND		PersFZ_Status_Person < 300
													AND		PersFZ_Warteliste = 0
													AND		PersFZ_Absage = 0
													AND		PersFZ_Stornierung = 0))
				
			-- Anzahl auf Warteliste bestimmen
			SET @intAnzahlAufWarteliste = (	SELECT			COUNT(*)
											FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
											WHERE			FZ_ID = @intFZ_ID
													AND		Pers_Geschlecht = 20
													AND		PersFZ_Status_Person < 300
													AND		PersFZ_Warteliste = 1
													AND		PersFZ_Absage = 0
													AND		PersFZ_Stornierung = 0)


			-- Es gibt keine Warteliste - aussteigen
			If	@intAnzahlAufWarteliste = 0
				BEGIN
				SELECT -1 AS Treffer
				RETURN
				END

			-- Es gibt eine Warteliste - allerdings ist kein Platz mehr frei - aussteigen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze < 1
				BEGIN
				SELECT -6 AS Treffer
				RETURN
				END
		
			-- Es gibt eine Warteliste, aber auch vorher wäre bereits ein Platz frei gewesen - aussteigen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze > 1
				BEGIN
				SELECT -7 AS Treffer
				RETURN
				END

			-- Es gibt eine Warteliste und ein Platz wurde frei -> ID des zuerst angemeldeten TN suchen
			IF	@intAnzahlAufWarteliste > 0 AND @intAnzahlFreiePlätze = 1
				BEGIN
			
				SELECT TOP 1	PersFZ_ID
				FROM			PersFZ PFZ INNER JOIN Personen P ON PFZ.Pers_ID = P.Pers_ID
				WHERE			FZ_ID = @intFZ_ID
						AND		Pers_Geschlecht = 20
						AND		PersFZ_Status_Person < 300
						AND		PersFZ_Warteliste = 1
						AND		PersFZ_Absage = 0
						AND		PersFZ_Stornierung = 0
						AND		(PersFZ_ID <> @intPersFZ_ID OR @intPersFZ_ID = 0)
				ORDER BY		PersFZ_Anmeldedatum

				RETURN
				END

			-- Fehlerbehandlung
			SELECT 0 AS Treffer
			RETURN
			END

		
		-- Fehlerbehandlung
		SELECT 0 AS Treffer
		RETURN

		END
	END



RETURN








GO
