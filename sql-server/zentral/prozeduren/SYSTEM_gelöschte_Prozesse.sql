USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_gelöschte_Prozesse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_gelöschte_Prozesse]


AS

BEGIN

SELECT spid, kpid, login_time, last_batch, status, hostname, nt_username, loginame, hostprocess, cpu, memusage, physical_io
FROM sys.sysprocesses
WHERE cmd = 'KILLED/ROLLBACK'


END



GO
