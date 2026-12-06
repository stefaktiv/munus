USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Ressourcen_Sortierung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Ressourcen_Sortierung] 

           
		@intRes_ID						int				= 0,
		@intHochOderRunter				int				= 0,
		@intBenutzer_ID					int				= 0,
		@bRückgabeID					bit				= 1	


AS

DECLARE @intFZO_ID					int
DECLARE @intRes_Sortierung			int
DECLARE	@intRes_nächste_Sortierung	int
DECLARE @intAnzahl_Res				int
DECLARE @intGeänderte_Zeilen		int



SET NOCOUNT ON


--Fehler abfangen
If @intRes_ID = 0 OR @intBenutzer_ID = 0
   RETURN



SET	@intFZO_ID =			(	SELECT	FZO_ID	
								FROM	Ressourcen
								WHERE	Res_ID = @intRes_ID
							)

SET	@intRes_Sortierung	=	(	SELECT	Res_Sortierung
								FROM	Ressourcen
								WHERE	Res_ID = @intRes_ID
							)

SET	@intAnzahl_Res		=	(	SELECT	COUNT(*)
								FROM	Ressourcen
								WHERE	FZO_ID = @intFZO_ID
							)



-- Fehlerhafte Sortierungseinträge mit 0 abfangen
IF	@intRes_Sortierung = 0
	BEGIN
	
	-- Es gibt nur eine Auswahlmöglichkeit - gleich die 1 als Sortierung eintragen
	IF	@intAnzahl_Res = 1
		BEGIN
		UPDATE	Ressourcen
		SET		Res_Sortierung = 1
		WHERE	Res_ID = @intRes_ID
		END

	-- Es gibt mehrere Auswahlmöglichkeiten - den nächsten freien Wert bestimmen
	IF	@intAnzahl_Res > 1
		BEGIN
		SET	@intRes_nächste_Sortierung	=	(	SELECT		MIN(R1.Res_Sortierung + 1)
												FROM		Ressourcen R1
												WHERE		FZO_ID = @intFZO_ID 
														AND	R1.Res_Sortierung + 1 NOT IN	(	SELECT	R2.Res_Sortierung
																								FROM	Ressourcen R2
																								WHERE	FZO_ID = @intFZO_ID
																							)
											)
		
		UPDATE	Ressourcen
		SET		Res_Sortierung = @intRes_nächste_Sortierung
		WHERE	Res_ID = @intRes_ID
		END
	

	END


-- Wenn es nur eine Ressource gibt, dann Sortierungsänderung ignorieren
IF	@intAnzahl_Res = 1
	BEGIN
	SELECT -1 AS Ergebnis
	RETURN
	END


-- Wenn der Datensatz schon 1 als Sortierung hat, dann kleinerwerden ignorieren
IF	@intRes_Sortierung < 2	AND @intHochOderRunter = -1
	BEGIN
	SELECT -1 AS Ergebnis
	RETURN
	END

-- Wenn der Datensatz schon die maximale Sortierung erreicht hat, dann größerwerden ignorieren
IF	@intRes_Sortierung = @intAnzahl_Res AND @intHochOderRunter = 1
	BEGIN
	SELECT -1 AS Ergebnis
	RETURN
	END


-- Eine Umsortierung kann stattfinden - neuen Wert setzen
UPDATE	Ressourcen
SET		Res_Sortierung = @intRes_Sortierung + @intHochOderRunter,
		Res_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
		Res_geändert_durch				= @intBenutzer_ID

WHERE	Res_ID = @intRes_ID


SET @intGeänderte_Zeilen = @@ROWCOUNT


-- Eine Umsortierung kann stattfinden - überschriebenen Wert anpassen
UPDATE		Ressourcen
SET			Res_Sortierung = @intRes_Sortierung,
			Res_Letzte_Änderung				= CONVERT(DATE, GETDATE()),
			Res_geändert_durch				= @intBenutzer_ID

WHERE		Res_ID <> @intRes_ID
		AND	FZO_ID = @intFZO_ID
		AND	Res_Sortierung = @intRes_Sortierung + @intHochOderRunter



SELECT @intGeänderte_Zeilen AS Geänderte_Zeilen



RETURN 





GO
