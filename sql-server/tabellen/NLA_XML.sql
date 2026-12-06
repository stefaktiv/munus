USE [Munus]
GO
/****** Objekt:  Table [dbo].[NLA_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NLA_XML](
	[NLA_ID] [int] IDENTITY(1,1) NOT NULL,
	[NLA_ID_online] [int] NOT NULL,
	[NL_ID] [int] NOT NULL,
	[VER_ID] [int] NOT NULL,
	[Email_ID] [int] NULL,
	[Email_Adresse] [nvarchar](150) NULL,
	[NLA_ZC] [nvarchar](10) NULL,
	[NLA_Datum] [date] NULL,
	[NLA_Zeit] [time](7) NULL,
	[NLA_IP_Nr] [nvarchar](20) NULL,
	[NLA_Browser] [nvarchar](250) NULL,
	[NLA_abgearbeitet] [bit] NOT NULL,
	[NLA_Anlagedatum] [datetime] NULL,
	[NLA_angelegt_durch] [int] NULL,
	[NLA_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [NLA_XML_PK] PRIMARY KEY CLUSTERED 
(
	[NLA_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[NLA_XML] ADD  CONSTRAINT [DF_Newsletterabos_NLA_abgearbeitet]  DEFAULT ((0)) FOR [NLA_abgearbeitet]
GO
