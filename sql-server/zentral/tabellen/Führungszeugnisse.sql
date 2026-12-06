USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Führungszeugnisse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Führungszeugnisse](
	[ZFÜZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[ZFÜZ_Hash_Person] [varbinary](50) NULL,
	[ZFÜZ_Hash_Person_ohne_Vorname] [varbinary](50) NULL,
	[ZFÜZ_Hash_Person_nur_Namen] [varbinary](50) NULL,
	[VER_ID] [int] NOT NULL,
	[Benutzer_ID] [int] NOT NULL,
	[FÜZ_ID] [int] NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[FÜZ_Status] [int] NOT NULL,
	[FÜZ_Ausstellungsdatum] [datetime] NULL,
	[FÜZ_eingesehen_am] [datetime] NULL,
	[FÜZ_eingesehen_durch] [nvarchar](100) NULL,
	[FÜZ_72a_Abs1_SGB_8] [bit] NOT NULL,
	[FÜZ_ohne_Einträge] [bit] NOT NULL,
	[FÜZ_Hinweistext] [nvarchar](255) NULL,
	[FÜZ_Anlagedatum] [datetime] NULL,
	[FÜZ_angelegt_durch] [nvarchar](100) NULL,
	[FÜZ_Letzte_Änderung] [datetime] NULL,
	[FÜZ_geändert_durch] [nvarchar](100) NULL,
	[ZFÜZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Führungszeugnisse] PRIMARY KEY CLUSTERED 
(
	[ZFÜZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_Benutzer_ID]  DEFAULT ((0)) FOR [Benutzer_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_ID]  DEFAULT ((0)) FOR [FÜZ_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_Pers_ID]  DEFAULT ((0)) FOR [Pers_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_Status]  DEFAULT ((0)) FOR [FÜZ_Status]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_72a_Abs1_SGB_8]  DEFAULT ((0)) FOR [FÜZ_72a_Abs1_SGB_8]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_ohne_Einträge]  DEFAULT ((-1)) FOR [FÜZ_ohne_Einträge]
GO
