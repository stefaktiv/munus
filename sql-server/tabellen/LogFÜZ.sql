USE [Munus]
GO
/****** Objekt:  Table [dbo].[LogFÜZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LogFÜZ](
	[LogFÜZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[FÜZ_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[LogFÜZ_Datum] [datetime] NULL,
	[LogFÜZ_Zeit] [time](7) NULL,
	[LogFÜZ_Benutzer] [int] NULL,
	[LogFÜZ_Art] [int] NOT NULL,
	[LogFÜZ_Logtext] [nvarchar](255) NULL,
	[LogFÜZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [LogFÜZ_PK] PRIMARY KEY CLUSTERED 
(
	[LogFÜZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LogFÜZ] ADD  CONSTRAINT [DF_LogFÜZ_LogFÜZ_Art]  DEFAULT ((0)) FOR [LogFÜZ_Art]
GO
