USE [Munus]
GO
/****** Objekt:  Table [dbo].[Logfile]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Logfile](
	[Log_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[PersFZ_ID] [int] NULL,
	[BU_ID] [int] NULL,
	[FÜZ_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[Benutzer_ID] [int] NULL,
	[Log_Art] [int] NOT NULL,
	[Log_Art_Klartext] [nvarchar](100) NULL,
	[Log_Wert_1] [bit] NULL,
	[Log_Wert_2] [int] NULL,
	[Log_Wert_3] [int] NULL,
	[Log_Logtext] [nvarchar](255) NULL,
	[Log_Datum] [date] NULL,
	[Log_Zeit] [time](7) NULL,
	[Log_Benutzer] [int] NULL,
	[Log_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Logfile_PK] PRIMARY KEY CLUSTERED 
(
	[Log_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Logfile] ADD  CONSTRAINT [DF_Log_Art]  DEFAULT ((0)) FOR [Log_Art]
GO
ALTER TABLE [dbo].[Logfile] ADD  CONSTRAINT [DF_Log_Wert_1]  DEFAULT ((0)) FOR [Log_Wert_1]
GO
