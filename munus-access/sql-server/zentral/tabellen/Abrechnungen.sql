USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Abrechnungen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Abrechnungen](
	[Abr_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NOT NULL,
	[Re_ID] [int] NOT NULL,
	[Auf_ID] [int] NULL,
	[Abr_Datum] [datetime] NULL,
	[Abr_Uhrzeit_von] [time](0) NULL,
	[Abr_Uhrzeit_bis] [time](0) NULL,
	[Abr_Anzahl_Stunden] [int] NULL,
	[Abr_Anzahl_Minuten] [int] NULL,
	[Abr_Stundensatz] [money] NULL,
	[Abr_Ehrenamtspauschale] [bit] NOT NULL,
	[Abr_Übungsleiterpauschale] [bit] NOT NULL,
	[Abr_Kostenvoranschlag] [bit] NOT NULL,
	[Abr_Zusatztext] [nvarchar](max) NULL,
	[Abr_Anlagedatum] [datetime] NULL,
	[Abr_angelegt_durch] [nvarchar](100) NULL,
	[Abr_Letzte_Änderung] [datetime] NULL,
	[Abr_geändert_durch] [nvarchar](100) NULL,
	[Abr_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Abrechnung] PRIMARY KEY CLUSTERED 
(
	[Abr_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_Re_ID]  DEFAULT ((0)) FOR [Re_ID]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_Abr_Stundensatz]  DEFAULT ((15)) FOR [Abr_Stundensatz]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Ehrenamtspauschale]  DEFAULT ((0)) FOR [Abr_Ehrenamtspauschale]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Übungsleiterpauschale]  DEFAULT ((0)) FOR [Abr_Übungsleiterpauschale]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Kostenvoranschlag]  DEFAULT ((0)) FOR [Abr_Kostenvoranschlag]
GO
