USE [Munus]
GO
/****** Objekt:  Table [dbo].[NLS_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NLS_XML](
	[NLS_ID] [int] IDENTITY(1,1) NOT NULL,
	[NLS_XML_ID] [int] NULL,
	[NLS_Email_Adresse] [nvarchar](100) NULL,
	[NLS_Datum] [date] NULL,
	[NLS_Zeit] [time](7) NULL,
	[NLS_IP] [nvarchar](20) NULL,
	[NLS_importiert] [bit] NOT NULL,
	[NLS_importiert_am] [datetime] NULL,
	[NLS_importiert_durch] [int] NULL,
	[NLS_bearbeitet] [bit] NOT NULL,
	[NLS_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [NLS_XML_PK] PRIMARY KEY CLUSTERED 
(
	[NLS_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[NLS_XML] ADD  CONSTRAINT [DF_NLS_XML_NLS_importiert]  DEFAULT ((0)) FOR [NLS_importiert]
GO
ALTER TABLE [dbo].[NLS_XML] ADD  CONSTRAINT [DF_NLS_XML_NLS_bearbeitet]  DEFAULT ((0)) FOR [NLS_bearbeitet]
GO
