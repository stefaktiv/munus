USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Freizeitoption]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Freizeitoption] 
           
	@intFZO_ID			int		= 0

		

AS

SET NOCOUNT ON



DECLARE @strRückmeldung				varchar(250)
DECLARE @intGelöschteVerbindungen	int




-- Zuerst einmal die Verknüpfungen von Anmeldungen zur Ressource löschen
DELETE
FROM	PersFZRes
WHERE	Res_ID	IN	(	SELECT	Res_ID
						FROM	dbo.Ressourcen
						WHERE	FZO_ID = @intFZO_ID)



-- Anhand der Anzahl der gelöschten Verbindungen den Ausgabetext zusammenstellen
SET @intGelöschteVerbindungen = @@ROWCOUNT


IF	@intGelöschteVerbindungen > 0
	BEGIN
	SET @strRückmeldung = 'Es wurden ' + CONVERT(nvarchar, @intGelöschteVerbindungen) + ' Verknüpfungen zu den Auswahlmöglichkeiten der Freizeitoption gelöscht. '
	END
	ELSE
	BEGIN
	SET @strRückmeldung = ''
	END



-- Dann die Auswahlmöglichkeiten zur Freizeitoption löschen
DELETE
FROM	Ressourcen
WHERE	FZO_ID = @intFZO_ID


-- Anhand der Anzahl der gelöschten Verbindungen den Ausgabetext zusammenstellen
SET @intGelöschteVerbindungen = @@ROWCOUNT


IF	@intGelöschteVerbindungen > 0
	BEGIN
	SET @strRückmeldung = @strRückmeldung + 'Es wurden ' + CONVERT(nvarchar, @intGelöschteVerbindungen) + ' Auswahlmöglichkeiten der Freizeitoption gelöscht. '
	END
	ELSE
	BEGIN
	SET @strRückmeldung = @strRückmeldung
	END



-- Zuletzt noch die Freizeitoption selbst löschen
DELETE 
FROM	dbo.Freizeitoptionen 
WHERE	FZO_ID = @intFZO_ID


-- Rückmeldung ausgeben
SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung


RETURN








GO
