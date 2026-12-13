USE [Munus]
GO
/****** Objekt:  Table [dbo].[Freizeitoptionen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Freizeitoptionen](
	[FZO_ID] [int] IDENTITY(1,1) NOT NULL,
	[FZ_ID] [int] NOT NULL,
	[FZO_Titel] [nvarchar](255) NULL,
	[FZO_Beschreibung] [nvarchar](255) NULL,
	[FZO_Anzahl_pro_Person] [int] NOT NULL,
	[FZO_Online] [bit] NOT NULL,
	[FZO_Anzahl_Felder_online] [int] NOT NULL,
	[FZO_oberste_Auswahl_als_Standard] [bit] NOT NULL,
	[FZO_Vorlage] [bit] NOT NULL,
	[FZO_aktuell] [bit] NOT NULL,
	[FZO_Anlagedatum] [datetime] NULL,
	[FZO_angelegt_durch] [int] NULL,
	[FZO_Letzte_Änderung] [datetime] NULL,
	[FZO_geändert_durch] [int] NULL,
	[FZO_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Freizeitoptionen_PK] PRIMARY KEY CLUSTERED 
(
	[FZO_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZ_ID]  DEFAULT ((0)) FOR [FZ_ID]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_Anzahl_pro_Person]  DEFAULT ((1)) FOR [FZO_Anzahl_pro_Person]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_Online]  DEFAULT ((-1)) FOR [FZO_Online]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_Anzahl_Felder_online]  DEFAULT ((1)) FOR [FZO_Anzahl_Felder_online]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_oberste_Auswahl_als_Standard]  DEFAULT ((0)) FOR [FZO_oberste_Auswahl_als_Standard]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_Vorlage]  DEFAULT ((0)) FOR [FZO_Vorlage]
GO
ALTER TABLE [dbo].[Freizeitoptionen] ADD  CONSTRAINT [DF_Freizeitoptionen_FZO_aktuell]  DEFAULT ((-1)) FOR [FZO_aktuell]
GO
