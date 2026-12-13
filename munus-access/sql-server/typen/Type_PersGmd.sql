USE [Munus]
GO
/****** Objekt:  UserDefinedTableType [dbo].[Type_PersGmd]    Skriptdatum: 14.11.2026 23:19:06 ******/
CREATE TYPE [dbo].[Type_PersGmd] AS TABLE(
	[PersGmd_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[PersGmd_Mitglied] [bit] NOT NULL,
	[PersGmd_Freundesliste] [bit] NOT NULL,
	[PersGmd_Dauerbesuch] [bit] NOT NULL,
	[PersGmd_inaktuell] [bit] NOT NULL,
	PRIMARY KEY NONCLUSTERED 
(
	[PersGmd_ID] ASC
)WITH (IGNORE_DUP_KEY = OFF)
)
GO
