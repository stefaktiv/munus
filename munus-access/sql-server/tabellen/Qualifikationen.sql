USE [Munus]
GO
/****** Objekt:  Table [dbo].[Qualifikationen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Qualifikationen](
	[QF_ID] [int] IDENTITY(1,1) NOT NULL,
	[ZQF_ID] [int] NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[PersFZ_ID] [int] NOT NULL,
	[VER_ID] [int] NOT NULL,
	[QF_Status] [int] NOT NULL,
	[QF_Art] [int] NOT NULL,
	[QF_beschränkte_Gültigkeit] [bit] NOT NULL,
	[QF_gültig_von] [datetime] NULL,
	[QF_gültig_bis] [datetime] NULL,
	[QF_Stufe] [int] NOT NULL,
	[QF_Hinweistext] [nvarchar](255) NULL,
	[QF_Anlagedatum] [datetime] NULL,
	[QF_angelegt_durch] [int] NULL,
	[QF_Letzte_Änderung] [datetime] NULL,
	[QF_geändert_durch] [int] NULL,
	[QF_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Qualifikationen_PK] PRIMARY KEY CLUSTERED 
(
	[QF_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_ZQF_ID]  DEFAULT ((0)) FOR [ZQF_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_PersFZ_ID]  DEFAULT ((0)) FOR [PersFZ_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Status]  DEFAULT ((0)) FOR [QF_Status]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_beschränkte_Gültigkeit]  DEFAULT ((0)) FOR [QF_beschränkte_Gültigkeit]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Stufe]  DEFAULT ((0)) FOR [QF_Stufe]
GO
