USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersTel]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersTel] 
           
@intPersTel_ID			int 

AS

SET NOCOUNT ON


DECLARE @intTempTel			int
DECLARE @strRückmeldung		varchar(250)



/**********************************************
 *   Telefonverknüpfungen der Person löschen  *
 **********************************************/
SET @intTempTel = (SELECT Tel_ID FROM PersTel WHERE PersTel_ID = @intPersTel_ID)

-- Es sind weitere Personen mit der Rufnummer verknüpft
IF	(SELECT COUNT(*) FROM PersTel WHERE Tel_ID=@intTempTel) > 1 
	BEGIN
	DELETE FROM dbo.PersTel WHERE PersTel_ID = @intPersTel_ID
	SET @strRückmeldung = 'Die Telefonnummer wurde nicht gelöscht, weil sie noch mit weiteren Personen verbunden ist.'
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung
	END
		 
	-- Nur die aktuelle Person war mit der Rufnummer verknüpft
	ELSE
	BEGIN
	UPDATE XML SET Tel_ID = NULL WHERE Tel_ID = @intTempTel
	DELETE FROM dbo.PersTel WHERE PersTel_ID = @intPersTel_ID
	DELETE FROM dbo.Rufnummern WHERE Tel_ID = @intTempTel
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen
	END



RETURN








GO
