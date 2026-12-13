USE [Munus]
GO
/****** Objekt:  Table [dbo].[EmailNL]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[EmailNL](
	[EmailNL_ID] [int] IDENTITY(1,1) NOT NULL,
	[Email_ID] [int] NOT NULL,
	[NL_ID] [int] NOT NULL,
	[EmailNL_inaktuell] [bit] NOT NULL,
	[EmailNL_Hinweistext] [nvarchar](250) NULL,
	[EmailNL_inaktuell_seit] [datetime] NULL,
	[EmailNL_Anlagedatum] [datetime] NULL,
	[EmailNL_angelegt_durch] [int] NULL,
	[EmailNL_Letzte_Änderung] [datetime] NULL,
	[EmailNL_geändert_durch] [int] NULL,
	[EmailNL_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [EmailNL_PK] PRIMARY KEY CLUSTERED 
(
	[EmailNL_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[EmailNL] ADD  CONSTRAINT [DF_EmailNL_EmailNL_inaktuell]  DEFAULT ((0)) FOR [EmailNL_inaktuell]
GO
