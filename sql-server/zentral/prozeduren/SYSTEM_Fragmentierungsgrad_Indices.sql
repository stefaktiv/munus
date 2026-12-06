USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_Fragmentierungsgrad_Indices]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



 
CREATE PROCEDURE [dbo].[SYSTEM_Fragmentierungsgrad_Indices]

	@strDatenbank_Name	nvarchar(100)	= NULL

AS

BEGIN

SELECT		a.object_id, object_name(a.object_id) AS Tabelle,
			a.index_id AS Index_ID, name AS Index_Name, avg_fragmentation_in_percent AS Fragmentierung_in_Prozent, 
			index_type_desc AS Index_Typ, alloc_unit_type_desc, index_depth AS Index_Tiefe, fragment_count AS Anzahl_Fragmente

FROM		sys.dm_db_index_physical_stats	(DB_ID (@strDatenbank_Name), NULL, NULL, NULL, NULL) AS a
			
			INNER JOIN sys.indexes AS b		ON	a.object_id = b.object_id
											AND	a.index_id = b.index_id

ORDER BY	avg_fragmentation_in_percent DESC


END


GO
