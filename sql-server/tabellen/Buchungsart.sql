USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungsart]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungsart](
	[BUA_ID] [int] NOT NULL,
	[BUA_Titel] [nvarchar](50) NULL,
	[BUA_Wert] [int] NOT NULL,
	[BUA_PersFZ] [bit] NOT NULL,
	[BUA_PersFZ_manuell] [bit] NOT NULL,
	[BUA_PersFZ_Storno] [bit] NOT NULL,
	[BUA_PersFZ_Zielgruppe] [int] NOT NULL,
	[BUA_pro_PersFZ] [bit] NOT NULL,
	[BUA_Titelübernahme] [bit] NOT NULL,
	[BUA_FZ] [bit] NOT NULL,
	[BUA_JUR] [bit] NOT NULL,
	[BUA_Pers] [bit] NOT NULL,
	[BUA_Pers_Pflicht] [bit] NOT NULL,
	[BUA_EÜR] [bit] NOT NULL,
	[BUA_Spendenquittung] [bit] NOT NULL,
	[BUA_Kostenvoranschlag] [bit] NOT NULL,
	[BUA_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Buchungsart_PK] PRIMARY KEY CLUSTERED 
(
	[BUA_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Wert]  DEFAULT ((0)) FOR [BUA_Wert]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_PersFZ]  DEFAULT ((0)) FOR [BUA_PersFZ]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_PersFZ_manuell]  DEFAULT ((0)) FOR [BUA_PersFZ_manuell]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_PersFZ_Storno]  DEFAULT ((0)) FOR [BUA_PersFZ_Storno]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_PersFZ_Zielgruppe]  DEFAULT ((0)) FOR [BUA_PersFZ_Zielgruppe]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_pro_Person]  DEFAULT ((0)) FOR [BUA_pro_PersFZ]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Titelübernahme]  DEFAULT ((0)) FOR [BUA_Titelübernahme]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_FZ]  DEFAULT ((0)) FOR [BUA_FZ]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_JUR]  DEFAULT ((0)) FOR [BUA_JUR]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Pers]  DEFAULT ((0)) FOR [BUA_Pers]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Pers_Pflicht]  DEFAULT ((0)) FOR [BUA_Pers_Pflicht]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_EÜR]  DEFAULT ((0)) FOR [BUA_EÜR]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Spendenquittung]  DEFAULT ((0)) FOR [BUA_Spendenquittung]
GO
ALTER TABLE [dbo].[Buchungsart] ADD  CONSTRAINT [DF_Buchungsart_BUA_Kostenvoranschlag]  DEFAULT ((0)) FOR [BUA_Kostenvoranschlag]
GO
