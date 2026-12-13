USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Rechnungen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rechnungen](
	[Re_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[Re_Datum] [datetime] NULL,
	[Re_Nummer] [nvarchar](10) NULL,
	[Re_abgeschickt] [bit] NOT NULL,
	[Re_bezahlt] [bit] NOT NULL,
	[Re_Zusatztext] [nvarchar](max) NULL,
	[Re_Anlagedatum] [datetime] NULL,
	[Re_angelegt_durch] [nvarchar](100) NULL,
	[Re_Letzte_Änderung] [datetime] NULL,
	[Re_geändert_durch] [nvarchar](100) NULL,
	[Re_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Rechnungen] PRIMARY KEY CLUSTERED 
(
	[Re_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Rechnungen] ADD  CONSTRAINT [DF_Rechnungen_Re_abgeschickt]  DEFAULT ((0)) FOR [Re_abgeschickt]
GO
ALTER TABLE [dbo].[Rechnungen] ADD  CONSTRAINT [DF_Rechnungen_Re_bezahlt]  DEFAULT ((0)) FOR [Re_bezahlt]
GO
