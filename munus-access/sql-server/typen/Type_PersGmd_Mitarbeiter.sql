USE [Munus]
GO
/****** Objekt:  UserDefinedTableType [dbo].[Type_PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:06 ******/
CREATE TYPE [dbo].[Type_PersGmd_Mitarbeiter] AS TABLE(
	[PGMA_ID_ID] [int] IDENTITY(1,1) NOT NULL,
	[PersGmd_ID] [int] NULL,
	[PGMA_Art] [int] NULL,
	[PGMA_Funktion] [int] NULL,
	[PGMA_inaktuell] [bit] NOT NULL,
	PRIMARY KEY NONCLUSTERED 
(
	[PGMA_ID_ID] ASC
)WITH (IGNORE_DUP_KEY = OFF)
)
GO
