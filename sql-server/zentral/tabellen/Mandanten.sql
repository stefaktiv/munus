USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Mandanten]    neu für Munus ******/
-- Datenbanken, die an diese Zentraldatei angeschlossen sind (eine Zeile pro Verband).
-- Die Verwaltungsprozeduren der Zentraldatei arbeiten alle aktiven Einträge ab.
--   Mand_Datenbank: Name der Munus-Datenbank auf diesem Server, z.B. Munus
--   Mand_Vorlage:   1 = Quelle für Versionsnummern und Katalogwerte (genau eine Zeile)
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Mandanten](
	[Mand_ID] [int] IDENTITY(1,1) NOT NULL,
	[Mand_Datenbank] [sysname] NOT NULL,
	[Mand_Bezeichnung] [nvarchar](100) NULL,
	[VER_ID] [int] NULL,
	[Mand_Vorlage] [bit] NOT NULL,
	[Mand_aktiv] [bit] NOT NULL,
 CONSTRAINT [PK_Mandanten] PRIMARY KEY CLUSTERED 
(
	[Mand_ID] ASC
) ON [PRIMARY],
 CONSTRAINT [UQ_Mandanten_Datenbank] UNIQUE NONCLUSTERED 
(
	[Mand_Datenbank] ASC
) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Mandanten] ADD  CONSTRAINT [DF_Mandanten_Mand_Vorlage]  DEFAULT ((0)) FOR [Mand_Vorlage]
GO
ALTER TABLE [dbo].[Mandanten] ADD  CONSTRAINT [DF_Mandanten_Mand_aktiv]  DEFAULT ((1)) FOR [Mand_aktiv]
GO
