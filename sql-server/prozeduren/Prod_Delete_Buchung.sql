USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Buchung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Delete_Buchung] 
           
	@intBU_ID				int,
	@intBenutzer_ID			int			= 0
		

AS

SET NOCOUNT ON


DECLARE	@intVER_ID				int				= 0
DECLARE @intBuchungsart			int
DECLARE	@intBuchungsjahr		int


-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SET @intVER_ID = (SELECT VER_ID FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)
	END


-- Die Eckdaten der Buchung holen
SELECT	@intBuchungsart = BUA_ID,
		@intBuchungsjahr = CONVERT(int, YEAR(BU_Datum))
FROM	dbo.Buchungen
WHERE	BU_ID = @intBU_ID


-- Prüfung, ob die Buchung in einem gesperrten Buchungsjahr liegt
IF (	SELECT		COUNT(BUJ_ID) 
		FROM		dbo.Buchungsjahr 
		WHERE		BUJ_Buchungsjahr = @intBuchungsjahr
				AND BUJ_Status = 1
	) > 0
	BEGIN
	SELECT -1 AS Gelöschte_Datensätze, ('Das Buchungsjahr ' + CONVERT(NVARCHAR, @intBuchungsjahr) + ' ist für Änderungen gesperrt!') AS Rückmeldung
	RETURN
	END



-- Dann noch einen Logeintrag erzeugen, falls es sich nicht um einen Kostenrahmen handelt, der gelöscht wird
IF	@intBuchungsart	<> 100
	BEGIN
	INSERT INTO	LogBU		(	BU_ID, 
								LogBU_Art, 
								LogBU_Aktion, 
								LogBU_Hinweis, 
								LogBU_Auswirkung_EÜR,
								LogBU_Datum,
								LogBU_Zeit,
								LogBU_Benutzer_ID, 
								LogBU_Benutzer, 
								LogBU_VER_ID
							) 

	SELECT						BU_ID, 
								11, 
								'Buchung gelöscht', 
								'Ums_ID: ' + CONVERT(nvarchar, Ums_ID) + CHAR(13) + CHAR(10) + 
								'BU_Datum: ' + CONVERT(nvarchar, BU_Datum, 104) + CHAR(13) + CHAR(10) + 
								'BU_Betrag: ' + CONVERT(nvarchar, BU_Betrag) + CHAR(13) + CHAR(10) + 
								'BU_Text: ' + BU_Text,
								[dbo].[Buchungsrelevanz](@intBU_ID), 
								CONVERT(DATE, GETDATE()), 
								CONVERT(TIME, GETDATE()), 
								@intBenutzer_ID,
								@intBenutzer_ID, 
								@intVER_ID

	FROM	Buchungen BU
		
	WHERE	BU_ID = @intBU_ID
	END



-- Jetzt erst die eigentliche Löschung durchführen
DELETE FROM Buchungen WHERE BU_ID = @intBU_ID


-- Die Anzahl der gelöschten Datensätze zurückgeben (= 1)
SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 










GO
