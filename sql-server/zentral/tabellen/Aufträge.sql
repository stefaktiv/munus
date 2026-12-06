USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Aufträge]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Aufträge](
	[Auf_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[Version_Nr] [int] NOT NULL,
	[Auf_Datum] [datetime] NULL,
	[Auf_Auftraggeber] [nvarchar](100) NULL,
	[Auf_Titel] [nvarchar](150) NULL,
	[Auf_Beschreibung] [nvarchar](max) NULL,
	[Auf_erledigt] [bit] NOT NULL,
	[Auf_Forenlink] [nvarchar](255) NULL,
	[Auf_Forum_ID] [int] NULL,
	[Auf_Thread_ID] [int] NULL,
	[Auf_Anlagedatum] [datetime] NULL,
	[Auf_angelegt_durch] [nvarchar](100) NULL,
	[Auf_Letzte_Änderung] [datetime] NULL,
	[Auf_geändert_durch] [nvarchar](100) NULL,
	[Auf_Timestamp] [timestamp] NULL,
 CONSTRAINT [PK_Aufträge] PRIMARY KEY CLUSTERED 
(
	[Auf_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Aufträge] ADD  CONSTRAINT [DF_Aufträge_Version_Nr]  DEFAULT ((0)) FOR [Version_Nr]
GO
ALTER TABLE [dbo].[Aufträge] ADD  CONSTRAINT [DF_Aufträge_Auf_erledigt]  DEFAULT ((0)) FOR [Auf_erledigt]
GO
