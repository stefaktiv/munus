USE [Munus]
GO
/****** Objekt:  Table [dbo].[LogPersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LogPersFZ](
	[LogPersFZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[PersFZ_ID] [int] NULL,
	[LogPersFZ_Aktion] [nvarchar](255) NULL,
	[LogPersFZ_Art] [int] NOT NULL,
	[LogPersFZ_Hinweis] [nvarchar](1000) NULL,
	[LogPersFZ_Datum] [date] NULL,
	[LogPersFZ_Zeit] [time](7) NULL,
	[LogPersFZ_Benutzer] [int] NULL,
	[LogPersFZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [LogPersFZ_PK] PRIMARY KEY CLUSTERED 
(
	[LogPersFZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LogPersFZ] ADD  CONSTRAINT [DF_LogPersFZ_LogPersFZ_Art]  DEFAULT ((0)) FOR [LogPersFZ_Art]
GO
