USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Dlookup] 

@Spalte		sysname,
@Schema		sysname = 'dbo',
@Tabelle	sysname,
@Bedingung	nvarchar(max) = NULL

AS

DECLARE @Sql As nvarchar(max);
DECLARE @Wert sql_variant;


SET NOCOUNT ON


SET @Sql = 'SELECT ' + @Spalte + ' FROM ' + @Schema + '.' + @Tabelle

IF @Bedingung Is Not Null
   BEGIN
   SET @Sql = @Sql + ' WHERE ' + @Bedingung
   END


EXEC sp_executesql @sql;



RETURN







GO
