USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Codezeilen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Codezeilen]

AS

BEGIN


SELECT	SUM(lines_ofcode) AS  Codezeilen

FROM	(	SELECT	t.sp_name, sum(t.lines_of_code) - 1 as lines_ofcode, t.type_desc
			FROM	(	SELECT	o.name as sp_name, 
								(len(c.text) - len(replace(c.text, char(10), ''))) as lines_of_code,
								CASE	WHEN o.xtype = 'P' THEN 'Stored Procedure'
										WHEN o.xtype in ('FN', 'IF', 'TF') THEN 'Function'
										END as type_desc
						FROM	sysobjects o
								
								inner join 
								syscomments c	ON c.id = o.id
						WHERE		o.xtype in ('P', 'FN', 'IF', 'TF')
								AND	o.category = 0
								AND	o.name not in ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram', 'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams', 'sysdiagrams')
					) t
			GROUP BY t.sp_name, t.type_desc

		) AS ZR


SELECT	t.sp_name, sum(t.lines_of_code) - 1 as lines_ofcode, t.type_desc
FROM	(	SELECT	o.name as sp_name, 
					(len(c.text) - len(replace(c.text, char(10), ''))) as lines_of_code,
					CASE	WHEN o.xtype = 'P' THEN 'Stored Procedure'
							WHEN o.xtype in ('FN', 'IF', 'TF') THEN 'Function'
							END as type_desc
			FROM	sysobjects o
								
					inner join 
					syscomments c	ON c.id = o.id
			WHERE		o.xtype in ('P', 'FN', 'IF', 'TF')
					AND	o.category = 0
					AND	o.name not in ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram', 'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams', 'sysdiagrams')
		) t

GROUP BY t.sp_name, t.type_desc




END

GO
