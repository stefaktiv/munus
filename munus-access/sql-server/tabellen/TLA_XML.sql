USE [Munus]
GO
/****** Objekt:  Table [dbo].[TLA_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TLA_XML](
	[TLA_ID] [int] IDENTITY(1,1) NOT NULL,
	[TLA_XML_ID] [int] NOT NULL,
	[FZ_ID] [int] NOT NULL,
	[Pers_ID] [int] NULL,
	[Email_ID] [int] NULL,
	[FZ_online_MA_ZC] [nvarchar](20) NULL,
	[TLA_Listenart] [nvarchar](2) NULL,
	[TLA_Datum] [date] NULL,
	[TLA_Zeit] [time](7) NULL,
	[TLA_IP] [nvarchar](20) NULL,
	[TLA_importiert] [bit] NOT NULL,
	[TLA_importiert_am] [datetime] NULL,
	[TLA_importiert_durch] [int] NULL,
	[TLA_bearbeitet] [bit] NOT NULL,
	[TLA_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [TLA_XML_PK] PRIMARY KEY CLUSTERED 
(
	[TLA_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[TLA_XML] ADD  CONSTRAINT [DF_TLA_XML_TLA_importiert]  DEFAULT ((0)) FOR [TLA_importiert]
GO
ALTER TABLE [dbo].[TLA_XML] ADD  CONSTRAINT [DF_TLA_XML_TLA_bearbeitet]  DEFAULT ((0)) FOR [TLA_bearbeitet]
GO
