USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_aktuelle_Prozesse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_aktuelle_Prozesse]


AS

BEGIN

SELECT sqltext.TEXT,
req.session_id,
req.status,
req.command,
req.cpu_time,
req.total_elapsed_time
FROM sys.dm_exec_requests req
CROSS APPLY sys.dm_exec_sql_text(sql_handle) AS sqltext


END



GO
