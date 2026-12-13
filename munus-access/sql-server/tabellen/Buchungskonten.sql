USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungskonten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungskonten](
	[BK_ID] [int] IDENTITY(1,1) NOT NULL,
	[BUK_ID] [int] NOT NULL,
	[BK_Nummer] [int] NOT NULL,
	[BK_Titel] [nvarchar](150) NULL,
	[BK_Zusatztext] [nvarchar](255) NULL,
	[BK_inaktuell] [bit] NOT NULL,
	[BK_Anlagedatum] [datetime] NULL,
	[BK_angelegt_durch] [int] NULL,
	[BK_Letzte_Änderung] [datetime] NULL,
	[BK_geändert_durch] [int] NULL,
	[BK_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Buchungskonten_PK] PRIMARY KEY CLUSTERED 
(
	[BK_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungskonten] ADD  CONSTRAINT [DF_Buchungskonten_BK_Nummer_Unterkategorie]  DEFAULT ((0)) FOR [BUK_ID]
GO
ALTER TABLE [dbo].[Buchungskonten] ADD  CONSTRAINT [DF_Buchungskonten_BK_Nummer]  DEFAULT ((0)) FOR [BK_Nummer]
GO
ALTER TABLE [dbo].[Buchungskonten] ADD  CONSTRAINT [DF_Buchungskonten_BK_inaktuell]  DEFAULT ((0)) FOR [BK_inaktuell]
GO
