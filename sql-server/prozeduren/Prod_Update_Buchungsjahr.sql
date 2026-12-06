USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Buchungsjahr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_Buchungsjahr]

	@intBuchungsjahr		int				= 0,
	@intSperrstatus			int				= 0,
	@intBenutzer_ID		int	= NULL


AS

SET NOCOUNT ON

DECLARE	@dJahresbeginn		nvarchar(14)
DECLARE	@dJahresende		nvarchar(14)


IF  @intBuchungsjahr = 0
    RETURN


SET	@dJahresbeginn = CONVERT(nvarchar, @intBuchungsjahr) + '0101'
SET	@dJahresende = CONVERT(nvarchar, @intBuchungsjahr) + '1231'



-- In der Tabelle Buchungsjahr vorherige Einträge löschen
DELETE FROM Buchungsjahr WHERE BUJ_Buchungsjahr=@intBuchungsjahr

-- Jetzt den Status des aktuellen Jahres eintragen
INSERT INTO Buchungsjahr	(	BUJ_Buchungsjahr, BUJ_Status, BUJ_Letzte_Änderung, BUJ_geändert_durch)
VALUES						(	@intBuchungsjahr, @intSperrstatus, CONVERT(DATE, GETDATE()), @intBenutzer_ID)


-- Nun die Buchungen selbst sperren
UPDATE		Buchungen

SET			BU_gesperrt	=  @intSperrstatus

WHERE		BU_Datum >= @dJahresbeginn 
		AND	BU_Datum <= @dJahresende



SELECT @@ROWCOUNT AS Treffer


RETURN



GO
