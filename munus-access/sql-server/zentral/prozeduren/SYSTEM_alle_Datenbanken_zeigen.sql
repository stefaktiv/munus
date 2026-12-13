USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_alle_Datenbanken_zeigen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_alle_Datenbanken_zeigen]


AS

BEGIN

SELECT name, database_id, create_date  
FROM sys.databases
ORDER by name


END



GO
