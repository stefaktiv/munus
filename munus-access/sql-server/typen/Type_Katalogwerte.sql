USE [Munus]
GO
/****** Objekt:  UserDefinedTableType [dbo].[Type_Katalogwerte]    Skriptdatum: 14.11.2026 23:19:06 ******/
CREATE TYPE [dbo].[Type_Katalogwerte] AS TABLE(
	[Kat_ID] [int] NOT NULL,
	[Kat_Schlüssel] [int] NOT NULL,
	[Kat_Wert] [int] NOT NULL,
	[Kat_Kürzel] [nvarchar](20) NULL,
	[Kat_Klartext] [nvarchar](255) NULL,
	[Kat_Beschreibung] [nvarchar](255) NULL,
	[Kat_nicht_löschbar] [bit] NOT NULL,
	[Kat_inaktuell] [bit] NOT NULL,
	[Kat_Anlagedatum] [datetime] NULL,
	[Kat_angelegt_durch] [nvarchar](100) NULL,
	[Kat_Letzte_Änderung] [datetime] NULL,
	[Kat_geändert_durch] [nvarchar](100) NULL,
	PRIMARY KEY NONCLUSTERED 
(
	[Kat_ID] ASC
)WITH (IGNORE_DUP_KEY = OFF)
)
GO
