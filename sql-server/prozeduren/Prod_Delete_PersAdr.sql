USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersAdr] 
           
@intPersAdr_ID			int 

		

AS

SET NOCOUNT ON

DECLARE @intTempAdr			int
DECLARE @strRückmeldung		varchar(250)



/*********************************************
 * Adressverknüpfungen der Person löschen    *
 *********************************************/
SET @intTempAdr = (SELECT Adr_ID FROM PersAdr WHERE PersAdr_ID = @intPersAdr_ID)

-- Es sind weitere Personen mit der Adresse verknüpft
IF	(SELECT COUNT(*) FROM PersAdr WHERE Adr_ID=@intTempAdr) > 1 
	BEGIN
	DELETE FROM PersAdr WHERE PersAdr_ID = @intPersAdr_ID
	SET @strRückmeldung = 'Die Adresse selbst wurde nicht gelöscht, weil sie noch mit weiteren Personen verbunden ist.'
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung
	END
		 
	-- Nur die aktuelle Person war mit der Adresse verknüpft
	ELSE
	BEGIN
	UPDATE XML SET Adr_ID = NULL WHERE Adr_ID = @intTempAdr
	DELETE FROM PersAdr WHERE PersAdr_ID = @intPersAdr_ID
	DELETE FROM Adressen WHERE Adr_ID = @intTempAdr
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen
	END



RETURN








GO
