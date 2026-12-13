USE [Munus]
GO
/****** Objekt:  Table [dbo].[Emailversand]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Emailversand](
	[Versand_ID] [int] IDENTITY(1,1) NOT NULL,
	[Email_ID] [int] NOT NULL,
	[Versand_Datum] [datetime] NULL,
	[Versand_Uhrzeit] [time](7) NULL,
	[Versand_Betreff] [nvarchar](250) NULL,
	[Versand_Newsletterart] [int] NOT NULL,
	[Versand_durch] [int] NULL,
	[Versand_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Emailversand_PK] PRIMARY KEY CLUSTERED 
(
	[Versand_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Emailversand] ADD  CONSTRAINT [DF_Emailversand_Email_ID]  DEFAULT ((0)) FOR [Email_ID]
GO
ALTER TABLE [dbo].[Emailversand] ADD  CONSTRAINT [DF_Emailversand_Versand_Newsletterart]  DEFAULT ((0)) FOR [Versand_Newsletterart]
GO
