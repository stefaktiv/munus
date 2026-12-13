USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Tabelle_Spaltenausgabe]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Tabelle_Spaltenausgabe] 

		@strTabellenname 	varchar(250)	= NULL


AS


SET NOCOUNT ON


SELECT 
         table_name=sysobjects.name,
         column_name=syscolumns.name,
         datatype=systypes.name,
		 datatypeL= CASE WHEN systypes.name = 'nvarchar' THEN CAST(systypes.name AS NVARCHAR(MAX))  + '(' + CAST(syscolumns.length AS NVARCHAR(MAX))  + ')' ELSE  CAST(systypes.name AS NVARCHAR(MAX))  END,
         length=syscolumns.length,
		 Stringname='@' + dbo.Variablenbezeichnungen.Var_Kurztext + syscolumns.name,
		 StringnameVBA= dbo.Variablenbezeichnungen.Var_Kurztext + syscolumns.name
		 

FROM 
         sysobjects 
                 JOIN syscolumns ON sysobjects.[id] = syscolumns.[id]
                 JOIN systypes ON syscolumns.xtype=systypes.xtype
				 LEFT OUTER JOIN dbo.Variablenbezeichnungen ON sys.systypes.name = dbo.Variablenbezeichnungen.Var_Langtext

WHERE 
         sysobjects.[xtype]='U'
		 AND sysobjects.name = @strTabellenname
		 AND systypes.name <> 'sysname'


ORDER BY 
         sysobjects.[name], 
         syscolumns.colid






RETURN






GO
