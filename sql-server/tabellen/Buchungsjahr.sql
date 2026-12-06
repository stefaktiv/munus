USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungsjahr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungsjahr](
	[BUJ_ID] [int] IDENTITY(1,1) NOT NULL,
	[BUJ_Buchungsjahr] [int] NOT NULL,
	[BUJ_Status] [bit] NOT NULL,
	[BUJ_Letzte_Änderung] [datetime] NULL,
	[BUJ_geändert_durch] [int] NULL,
	[BUJ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Buchungsjahr] PRIMARY KEY CLUSTERED 
(
	[BUJ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungsjahr] ADD  CONSTRAINT [DF_Buchungsjahr_BUJ_Buchungsjahr]  DEFAULT ((0)) FOR [BUJ_Buchungsjahr]
GO
ALTER TABLE [dbo].[Buchungsjahr] ADD  CONSTRAINT [DF_Buchungsjahr_BUJ_Status]  DEFAULT ((0)) FOR [BUJ_Status]
GO
