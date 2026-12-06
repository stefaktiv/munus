USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_aktuelle_Prozesse_who2]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_aktuelle_Prozesse_who2]


AS

BEGIN

EXEC sp_who2

END



GO
