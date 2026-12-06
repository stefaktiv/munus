USE [Munus]
GO
/****** Objekt:  Table [dbo].[Dokumentenspeicher]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Dokumentenspeicher](
	[DS_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[FZ_Versand] [bit] NOT NULL,
	[PersFZ_ID] [int] NULL,
	[DS_Verwendungszweck] [int] NULL,
	[DS_Zielgruppe] [int] NULL,
	[DS_Dokument] [varbinary](max) NULL,
	[DS_Dateiname] [nvarchar](50) NULL,
	[DS_Dateiendung] [nvarchar](10) NULL,
	[DS_Copyright] [nvarchar](100) NULL,
	[DS_Copyright_Link] [nvarchar](100) NULL,
	[DS_Hashwert] [nvarchar](50) NULL,
	[DS_Anlagedatum] [datetime] NULL,
	[DS_angelegt_durch] [int] NULL,
	[DS_Letzte_Änderung] [datetime] NULL,
	[DS_geändert_durch] [int] NULL,
	[DS_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Dokumentenspeicher_PK] PRIMARY KEY CLUSTERED 
(
	[DS_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Dokumentenspeicher] ADD  CONSTRAINT [DF_Dokumentenspeicher_FZ_Versand]  DEFAULT ((0)) FOR [FZ_Versand]
GO
ALTER TABLE [dbo].[Dokumentenspeicher] ADD  CONSTRAINT [DF_Dokumentenspeicher_DS_Verwendungszweck]  DEFAULT ((100)) FOR [DS_Verwendungszweck]
GO
ALTER TABLE [dbo].[Dokumentenspeicher] ADD  CONSTRAINT [DF_Dokumentenspeicher_DS_Zielgruppe]  DEFAULT ((0)) FOR [DS_Zielgruppe]
GO
