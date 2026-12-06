USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_VER_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_VER_Übersicht] 


@intVER_ID						int,
@strÜberschrift					nvarchar(150)	= NULL,
@strAusgabetext					nvarchar(250)	= NULL
		

AS


SELECT		VER_ID, VER_Name, VER_Homepage, @strÜberschrift AS Überschrift, @strAusgabetext AS Ausgabetext

FROM		Verbände

WHERE		VER_ID = @intVER_ID



RETURN






GO
