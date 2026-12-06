USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Buchungsart]    Skriptdatum: 15.11.2026 16:09:00 ******/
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
	[BUA_Kostenvoranschlag] [bit] NOT NULL
) ON [PRIMARY]
GO
