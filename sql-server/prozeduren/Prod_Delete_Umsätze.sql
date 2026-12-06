USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Umsätze]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Delete_Umsätze] 
           
@intUms_ID				int,
@dUms_Buchungsdatum		date,
@intAufrufart			int
		

AS

SET NOCOUNT OFF




-- Reguläre Datenlöschung mit einer ID
If	@intAufrufart = 1
	BEGIN

	-- Zuerst ggf. vorhandene Buchungen umschreiben
	UPDATE dbo.Buchungen SET Ums_ID = NULL WHERE Ums_ID = @intUms_ID
	
	-- Dann den Umsatz selbst löschen
	DELETE FROM dbo.Umsätze WHERE Ums_ID = @intUms_ID
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen
	END


-- Datenlöschung anhand des Buchungsdatums
If	@intAufrufart = 2
	BEGIN
	DELETE FROM dbo.Umsätze WHERE Ums_Buchungsdatum = @dUms_Buchungsdatum
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen
	END





RETURN 










GO
