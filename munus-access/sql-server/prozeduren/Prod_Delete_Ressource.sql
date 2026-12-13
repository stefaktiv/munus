USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Ressource]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Ressource] 
           
@intRes_ID			int 

		

AS

SET NOCOUNT ON

DECLARE @strRückmeldung				nvarchar(250)
DECLARE @strRes_Kategorie_Text		nvarchar(250)
DECLARE @intRes_Kategorie			int
DECLARE @intFreizeitverknüpfungen	int



-- Die Kategorie der zu löschenden Ressource herausfinden
SET	@intRes_Kategorie = (SELECT Res_Kategorie FROM Ressourcen WHERE RES_ID=@intRes_ID)

-- Text anpassen
IF	@intRes_Kategorie = 100
	BEGIN
	SET @strRes_Kategorie_Text = 'zur Gruppe'
	END

IF	@intRes_Kategorie = 200
	BEGIN
	SET @strRes_Kategorie_Text = 'zur Auswahlmöglichkeit'
	END



-- Zuerst einmal die Freizeitverknüpfungen zur Ressource löschen
DELETE
FROM	dbo.PersFZRes
WHERE	Res_ID = @intRes_ID

SET @intFreizeitverknüpfungen = @@ROWCOUNT


IF	@intFreizeitverknüpfungen > 0
	BEGIN
	SET @strRückmeldung = 'Es wurden ' + CONVERT(nvarchar, @intFreizeitverknüpfungen) + ' Freizeitverknüpfungen ' + @strRes_Kategorie_Text + ' gelöscht'
	END
	ELSE
	BEGIN
	SET @strRückmeldung = ''
	END



-- Dann die Ressource selbst löschen
DELETE 
FROM	dbo.Ressourcen 
WHERE	Res_ID = @intRes_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung


RETURN








GO
