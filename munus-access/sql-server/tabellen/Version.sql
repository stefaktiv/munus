USE [Munus]
GO
/****** Objekt:  Table [dbo].[Version]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Version](
	[Version_ID] [int] IDENTITY(1,1) NOT NULL,
	[Version_Nr] [int] NULL,
	[Version_Datum] [datetime] NULL,
	[Version_Zusatz] [nvarchar](4000) NULL,
	[Version_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Version_PK] PRIMARY KEY CLUSTERED 
(
	[Version_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
