USE [Munus]
GO
/****** Objekt:  Table [dbo].[LogBU]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LogBU](
	[LogBU_ID] [int] IDENTITY(1,1) NOT NULL,
	[BU_ID] [int] NOT NULL,
	[LogBU_Art] [int] NOT NULL,
	[LogBU_Aktion] [nvarchar](255) NULL,
	[LogBU_Hinweis] [nvarchar](255) NULL,
	[LogBU_Auswirkung_EÜR] [nvarchar](255) NULL,
	[LogBU_Datum] [date] NULL,
	[LogBU_Zeit] [time](7) NULL,
	[LogBU_Benutzer_ID] [int] NOT NULL,
	[LogBU_Benutzer] [int] NULL,
	[LogBU_VER_ID] [int] NOT NULL,
	[LogBU_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [LogBU_PK] PRIMARY KEY CLUSTERED 
(
	[LogBU_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LogBU] ADD  CONSTRAINT [DF_LogBU_BU_ID]  DEFAULT ((0)) FOR [BU_ID]
GO
ALTER TABLE [dbo].[LogBU] ADD  CONSTRAINT [DF_LogBU_LogBU_Art]  DEFAULT ((0)) FOR [LogBU_Art]
GO
ALTER TABLE [dbo].[LogBU] ADD  CONSTRAINT [DF_LogBU_LogBU_Benutzer_ID]  DEFAULT ((0)) FOR [LogBU_Benutzer_ID]
GO
ALTER TABLE [dbo].[LogBU] ADD  CONSTRAINT [DF_LogBU_LogBU_VER_ID]  DEFAULT ((0)) FOR [LogBU_VER_ID]
GO
