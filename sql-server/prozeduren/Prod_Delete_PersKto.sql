USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersKto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersKto] 
           
@intPersKto_ID			int 
		

AS

SET NOCOUNT ON


DECLARE @intTempKto			int
DECLARE @strRückmeldung		varchar(250)



/********************************************
 *   Kontoverknüpfungen der Person löschen  *
 ********************************************/
BEGIN

	  SET @intTempKto = (SELECT Kto_ID FROM PersKto WHERE PersKto_ID = @intPersKto_ID)

	  IF (SELECT COUNT(*) FROM dbo.PersKto WHERE Kto_ID=@intTempKto) > 1 
         BEGIN
		 DELETE FROM dbo.PersKto WHERE PersKto_ID = @intPersKto_ID
		 SET @strRückmeldung = 'Das Konto wurde nicht gelöscht, weil es noch mit weiteren Personen verbunden ist.'
		 SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung
		 END
		 
		 -- Nur die aktuelle Person war mit dem Konto verknüpft
		 ELSE
		 BEGIN
		 DELETE FROM dbo.PersKto WHERE PersKto_ID = @intPersKto_ID
		 DELETE FROM dbo.Konten WHERE Kto_ID = @intTempKto
		 SELECT @@ROWCOUNT AS Gelöschte_Zeilen
		 END

      END



RETURN








GO
