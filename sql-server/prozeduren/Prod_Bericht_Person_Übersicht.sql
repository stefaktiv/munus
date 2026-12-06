USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Person_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_Person_Übersicht] 


@intPers_ID						int,
@strÜberschrift					nvarchar(150)	= NULL
		

AS


SELECT		Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, @strÜberschrift AS Überschrift

FROM		Personen

WHERE		Pers_ID = @intPers_ID



RETURN






GO
