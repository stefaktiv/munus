USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Qualifikationen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Qualifikationen](
	[ZQF_ID] [int] IDENTITY(1,1) NOT NULL,
	[ZQF_Hash_Person] [varbinary](50) NULL,
	[ZQF_Hash_Person_ohne_Vorname] [varbinary](50) NULL,
	[ZQF_Hash_Person_nur_Namen] [varbinary](50) NULL,
	[VER_ID] [int] NOT NULL,
	[Benutzer_ID] [int] NOT NULL,
	[QF_ID] [int] NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[PersFZ_ID] [int] NOT NULL,
	[QF_Status] [int] NOT NULL,
	[QF_Art] [int] NOT NULL,
	[QF_beschränkte_Gültigkeit] [bit] NOT NULL,
	[QF_gültig_von] [datetime] NULL,
	[QF_gültig_bis] [datetime] NULL,
	[QF_Stufe] [int] NOT NULL,
	[QF_Hinweistext] [nvarchar](255) NULL,
	[QF_Anlagedatum] [datetime] NULL,
	[QF_angelegt_durch] [nvarchar](100) NULL,
	[QF_Letzte_Änderung] [datetime] NULL,
	[QF_geändert_durch] [nvarchar](100) NULL,
	[ZQF_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Qualifikationen] PRIMARY KEY CLUSTERED 
(
	[ZQF_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_Benutzer_ID]  DEFAULT ((0)) FOR [Benutzer_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_ID]  DEFAULT ((0)) FOR [QF_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_PersFZ_ID]  DEFAULT ((0)) FOR [PersFZ_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Status]  DEFAULT ((0)) FOR [QF_Status]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_beschränkte_Gültigkeit]  DEFAULT ((0)) FOR [QF_beschränkte_Gültigkeit]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Stufe]  DEFAULT ((0)) FOR [QF_Stufe]
GO
