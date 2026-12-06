USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Indices_Fragmentierung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Indices_Fragmentierung]

AS

SELECT avg_fragmentation_in_percent, object_id, object_name(object_id) AS Objektname

FROM sys.dm_db_index_physical_stats (NULL, NULL, NULL, NULL, 'LIMITED')

WHERE object_name(object_id) IS NOT NULL


GO
