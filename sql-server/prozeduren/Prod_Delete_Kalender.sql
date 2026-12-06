USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Kalender]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Kalender] 
           
@intKal_ID			int
		

AS

SET NOCOUNT ON


/*************************************************
 * 1.  Verknüpfungen zum Kalendereintrag löschen *
 *************************************************/

DELETE FROM KalVerknüpfung WHERE Kal_ID = @intKal_ID



/*******************************************************************
 * 1a. Ausnahmen der Serie löschen; war der Eintrag ein aus einer  *
 *     Serie herausgelöster Termin, bleibt der Termin in der Serie *
 *     ausgelassen                                                 *
 *******************************************************************/

DELETE FROM KalAusnahme WHERE Kal_ID = @intKal_ID

UPDATE KalAusnahme SET KalAus_Ersatz_Kal_ID = NULL WHERE KalAus_Ersatz_Kal_ID = @intKal_ID



/**************************************
 * 2.  Kalendereintrag selbst löschen *
 **************************************/

DELETE FROM Kalender WHERE Kal_ID = @intKal_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 










GO
