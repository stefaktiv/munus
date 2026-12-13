USE [Munus]
GO
/****** Objekt:  Table [dbo].[Frontendspeicher]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Frontendspeicher](
	[FE_ID] [int] IDENTITY(1,1) NOT NULL,
	[FE_Typ] [int] NOT NULL,
	[FE_Version_Nr] [int] NULL,
	[FE_Version_Datum] [datetime] NULL,
	[FE_Dateiname] [nvarchar](50) NULL,
	[FE_Dateiendung] [nvarchar](10) NULL,
	[FE_Version_angelegt_durch] [nvarchar](64) NULL,
	[FE_GUID] [uniqueidentifier] NULL,
	[FE_Frontenddatei] [varbinary](max) NULL,
	[FE_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Frontendspeicher] PRIMARY KEY CLUSTERED 
(
	[FE_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Frontendspeicher] ADD  CONSTRAINT [DF_Frontendspeicher_FE_Typ]  DEFAULT ((0)) FOR [FE_Typ]
GO
ALTER TABLE [dbo].[Frontendspeicher] ADD  CONSTRAINT [DF_Frontendspeicher_FE_GUID]  DEFAULT (newid()) FOR [FE_GUID]
GO
