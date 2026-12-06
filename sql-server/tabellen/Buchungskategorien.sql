USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungskategorien]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungskategorien](
	[BUK_ID] [int] IDENTITY(1,1) NOT NULL,
	[BUK_Nummer] [int] NOT NULL,
	[BUK_Titel] [nvarchar](150) NULL,
	[BUK_Zusatztext] [nvarchar](255) NULL,
	[BUK_Freizeiten] [bit] NOT NULL,
	[BUK_inaktuell] [bit] NOT NULL,
	[BUK_Anlagedatum] [datetime] NULL,
	[BUK_angelegt_durch] [int] NULL,
	[BUK_Letzte_Änderung] [datetime] NULL,
	[BUK_geändert_durch] [int] NULL,
	[BUK_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Buchungskategorien_PK] PRIMARY KEY CLUSTERED 
(
	[BUK_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungskategorien] ADD  CONSTRAINT [DF_Buchungsunterkategorie_BUK_Nummer]  DEFAULT ((0)) FOR [BUK_Nummer]
GO
ALTER TABLE [dbo].[Buchungskategorien] ADD  CONSTRAINT [DF_Buchungskategorien_BUK_Freizeiten]  DEFAULT ((0)) FOR [BUK_Freizeiten]
GO
ALTER TABLE [dbo].[Buchungskategorien] ADD  CONSTRAINT [DF_Buchungskategorien_BUK_inaktuell]  DEFAULT ((0)) FOR [BUK_inaktuell]
GO
