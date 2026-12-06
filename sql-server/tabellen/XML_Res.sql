USE [Munus]
GO
/****** Objekt:  Table [dbo].[XML_Res]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[XML_Res](
	[XML_Res_ID] [int] IDENTITY(1,1) NOT NULL,
	[Anmeldung_Res_ID] [int] NOT NULL,
	[Anmeldung_ID] [int] NOT NULL,
	[FZ_ID] [int] NOT NULL,
	[FZO_ID] [int] NOT NULL,
	[FZO_Titel] [nvarchar](255) NULL,
	[Res_ID] [int] NOT NULL,
	[Res_Titel] [nvarchar](255) NULL,
	[XML_Res_Anlagedatum] [datetime] NULL,
	[XML_Res_angelegt_durch] [int] NULL,
	[XML_Res_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [XML_Res_PK] PRIMARY KEY CLUSTERED 
(
	[XML_Res_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[XML_Res] ADD  CONSTRAINT [DF_Anmeldung_Res_ID]  DEFAULT ((0)) FOR [Anmeldung_Res_ID]
GO
ALTER TABLE [dbo].[XML_Res] ADD  CONSTRAINT [DF_Anmeldung_ID]  DEFAULT ((0)) FOR [Anmeldung_ID]
GO
ALTER TABLE [dbo].[XML_Res] ADD  CONSTRAINT [DF_FZ_ID]  DEFAULT ((0)) FOR [FZ_ID]
GO
ALTER TABLE [dbo].[XML_Res] ADD  CONSTRAINT [DF_XML_Res_FZO_ID]  DEFAULT ((0)) FOR [FZO_ID]
GO
ALTER TABLE [dbo].[XML_Res] ADD  CONSTRAINT [DF_Res_ID]  DEFAULT ((0)) FOR [Res_ID]
GO
