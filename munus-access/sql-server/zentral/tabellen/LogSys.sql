USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[LogSys]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LogSys](
	[LogSys_ID] [int] IDENTITY(1,1) NOT NULL,
	[LogSys_Art] [int] NOT NULL,
	[LogSys_Art_Klartext] [nvarchar](100) NULL,
	[LogSys_VER_ID] [int] NOT NULL,
	[LogSys_Benutzer_ID] [int] NOT NULL,
	[LogSys_Benutzer_Klartext] [nvarchar](100) NULL,
	[LogSys_Zusatztext] [nvarchar](255) NULL,
	[LogSys_Timestamp] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_LogSys] PRIMARY KEY CLUSTERED 
(
	[LogSys_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Art]  DEFAULT ((0)) FOR [LogSys_Art]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_VER_ID]  DEFAULT ((0)) FOR [LogSys_VER_ID]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Benutzer_ID]  DEFAULT ((0)) FOR [LogSys_Benutzer_ID]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Timestamp]  DEFAULT (sysdatetime()) FOR [LogSys_Timestamp]
GO
