USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Tabellen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Tabellen] 
           
	@intAufrufart			int				= 0,
	@intBenutzer_ID			int				= 0,
	@strName_Tabelle		nvarchar(50)	= NULL,
	@strFilter				nvarchar(255)	= NULL

		

AS


DECLARE	@intBenutzer_Berechtigungen_setzen	int
DECLARE	@strSQL								nvarchar(MAX)



-- Zuerst prüfen, ob der Benutzer über ausreichend Rechte verfügt
SET	@intBenutzer_Berechtigungen_setzen	=	(	SELECT	Benutzer_Berechtigungen_setzen
												FROM	Benutzer
												WHERE	Benutzer_ID = @intBenutzer_ID
											)


IF	@intBenutzer_Berechtigungen_setzen	=	0
	BEGIN
	SELECT	'Fehler - der Benutzer verfügt nicht über ausreichend Rechte für diese Aktion' AS Fehlermeldung
	RETURN
	END



-- Die Namen der Tabellen aufrufen
IF	@intAufrufart = 1
	BEGIN
	SELECT	[name] AS Tabelle
	FROM	sys.tables
	RETURN
	END


-- Die Daten einer konkreten Tabelle aufrufen
IF	@intAufrufart = 2
	BEGIN
	SELECT @strSQL =	'SELECT	*
						 FROM	' + @strName_Tabelle
	
	EXEC sp_executesql @strSQL
	RETURN
	END


-- Die Tabellenbeschreibungen aufrufen
IF	@intAufrufart = 3
	BEGIN
	SELECT	Tabelle = tbl.table_name, 
			Beschreibung = CONVERT(nvarchar(MAX), ISNULL(tableProp.value, ''))

	FROM	information_schema.tables tbl

			LEFT JOIN 
			sys.extended_properties tableProp	ON tableProp.major_id = object_id(tbl.table_schema + '.' + tbl.table_name) 
												AND tableProp.minor_id = 0
												AND tableProp.name = 'MS_Description' 
	WHERE tbl.table_type = 'base table'
	END


-- Die Beschreibung der einzelnen Datenfelder aufrufen
IF	@intAufrufart = 4
	BEGIN
	SELECT	Tabelle = tbl.table_name, 
			Spalte = col.column_name, 
			Datentyp = col.data_type,
			Beschreibung = CONVERT(nvarchar(MAX), ISNULL(colDesc.ColumnDescription, ''))

	FROM	information_schema.tables tbl

			INNER JOIN 
			information_schema.columns col	ON col.table_name = tbl.table_name

			LEFT JOIN 
			sys.extended_properties tableProp	ON tableProp.major_id = object_id(tbl.table_schema + '.' + tbl.table_name) 
												AND tableProp.minor_id = 0
												AND tableProp.name = 'MS_Description' 
			LEFT JOIN 
		(	SELECT	sc.object_id, sc.column_id, sc.name, colProp.[value] AS ColumnDescription
			FROM	sys.columns sc
					
					INNER JOIN 
					sys.extended_properties colProp	ON colProp.major_id = sc.object_id
													AND colProp.minor_id = sc.column_id
													AND colProp.name = 'MS_Description' 
		
		) colDesc	ON colDesc.object_id = object_id(tbl.table_schema + '.' + tbl.table_name)
					AND colDesc.name = col.COLUMN_NAME

	WHERE tbl.table_type = 'base table'
	END


-- Die Daten einer konkreten Tabelle mit Filter aufrufen
IF	@intAufrufart = 5
	BEGIN
	SELECT @strSQL =	'SELECT	*
						 FROM	' + @strName_Tabelle +
						'WHERE ' + @strFilter
	
	EXEC sp_executesql @strSQL
	RETURN
	END





RETURN





GO
