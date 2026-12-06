USE [Munus]
GO
/****** Objekt:  Table [dbo].[Umsätze]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Umsätze](
	[Ums_ID] [int] IDENTITY(1,1) NOT NULL,
	[BU_ID] [int] NOT NULL,
	[Kto_ID] [int] NOT NULL,
	[Ums_Kundennummer] [nvarchar](10) NULL,
	[Ums_Kontonummer] [nvarchar](50) NULL,
	[Ums_BLZ] [nvarchar](10) NULL,
	[Ums_Betrag] [money] NULL,
	[Ums_Währung] [nvarchar](10) NULL,
	[Ums_Buchungsdatum] [datetime] NULL,
	[Ums_Auftraggeber] [nvarchar](100) NULL,
	[Ums_Kto_ID_Partner] [int] NOT NULL,
	[Ums_Kontonummer_Partner] [nvarchar](30) NULL,
	[Ums_BLZ_Partner] [nvarchar](20) NULL,
	[Ums_IBAN_Partner] [nvarchar](30) NULL,
	[Ums_BIC_Partner] [nvarchar](10) NULL,
	[Ums_Verwendungszweck] [nvarchar](255) NULL,
	[Ums_Verwendungszweck_Sepa] [nvarchar](255) NULL,
	[Ums_Kontostand_Vorher_Betrag] [money] NULL,
	[Ums_Kontostand_Vorher_Datum] [datetime] NULL,
	[Ums_Kontostand_Nachher_Betrag] [money] NULL,
	[Ums_Kontostand_Nachher_Datum] [datetime] NULL,
	[Ums_Kontostand_laufend] [money] NULL,
	[Ums_Kontostand_Datum] [datetime] NULL,
	[Ums_bearbeitet] [bit] NOT NULL,
	[Ums_Anlagedatum] [datetime] NULL,
	[Ums_angelegt_durch] [int] NULL,
	[Ums_letzte_Änderung] [datetime] NULL,
	[Ums_geändert_durch] [int] NULL,
	[Ums_ID_extern] [int] NOT NULL,
	[Ums_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Umsätze_PK] PRIMARY KEY CLUSTERED 
(
	[Ums_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_BU_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_BU_ID] ON [dbo].[Umsätze]
(
	[BU_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Kto_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Kto_ID] ON [dbo].[Umsätze]
(
	[Kto_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Umsätze] ADD  CONSTRAINT [DF_Umsätze_BU_ID]  DEFAULT ((0)) FOR [BU_ID]
GO
ALTER TABLE [dbo].[Umsätze] ADD  CONSTRAINT [DF_Umsätze_Kto_ID]  DEFAULT ((0)) FOR [Kto_ID]
GO
ALTER TABLE [dbo].[Umsätze] ADD  CONSTRAINT [DF_Umsätze_Ums_Kto_ID_Partner]  DEFAULT ((0)) FOR [Ums_Kto_ID_Partner]
GO
ALTER TABLE [dbo].[Umsätze] ADD  CONSTRAINT [DF_Umsätze_Ums_bearbeitet]  DEFAULT ((0)) FOR [Ums_bearbeitet]
GO
