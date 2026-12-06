USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Text_für_Statistik]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Text_für_Statistik]

AS

DECLARE @SQL	VARCHAR(1000) 
DECLARE @DB		sysname 


DECLARE	curDB CURSOR FORWARD_ONLY STATIC FOR 
		
SELECT [name] 
FROM master..sysdatabases
WHERE [name] NOT IN ('model', 'tempdb')
ORDER BY [name]
    
OPEN curDB 
FETCH NEXT FROM curDB INTO @DB 

WHILE @@FETCH_STATUS = 0 
   BEGIN 
       SELECT @SQL = 'USE [' + @DB +']' + CHAR(13) + 'EXEC sp_updatestats' + CHAR(13) 
       PRINT @SQL 
       FETCH NEXT FROM curDB INTO @DB 
   END 
   
CLOSE curDB 
DEALLOCATE curDB




RETURN
GO
