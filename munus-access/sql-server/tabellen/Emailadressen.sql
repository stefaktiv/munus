USE [Munus]
GO
/****** Objekt:  Table [dbo].[Emailadressen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Emailadressen](
	[Email_ID] [int] IDENTITY(1,1) NOT NULL,
	[Email_Adresse] [nvarchar](255) NULL,
	[Email_Dienstlich] [bit] NOT NULL,
	[Email_Privat] [bit] NOT NULL,
	[Email_VER] [bit] NOT NULL,
	[Email_Aktuell] [bit] NOT NULL,
	[Email_Newslettersperre] [bit] NOT NULL,
	[Email_Sperre_Mitarbeiteraktualisierung] [bit] NOT NULL,
	[Email_Sperre_Geburtstagsmails] [bit] NOT NULL,
	[Email_Hinweistext] [nvarchar](255) NULL,
	[Email_Anlagedatum] [datetime] NULL,
	[Email_angelegt_durch] [int] NULL,
	[Email_Letzte_Änderung] [datetime] NULL,
	[Email_geändert_durch] [int] NULL,
	[Email_Timestamp] [timestamp] NOT NULL,
	[Email_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [Emailadressen_PK] PRIMARY KEY CLUSTERED 
(
	[Email_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Emailadresse] ON [dbo].[Emailadressen]
(
	[Email_Adresse] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Newslettersperre]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Newslettersperre] ON [dbo].[Emailadressen]
(
	[Email_Newslettersperre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_DienstlichOnEmailadressen_old]  DEFAULT ((0)) FOR [Email_Dienstlich]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_PrivatOnEmailadressen_old]  DEFAULT ((1)) FOR [Email_Privat]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_VEROnEmailadressen_old]  DEFAULT ((0)) FOR [Email_VER]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_AktuellOnEmailadressen_old]  DEFAULT ((1)) FOR [Email_Aktuell]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_NewslettersperreOnEmailadressen_old]  DEFAULT ((0)) FOR [Email_Newslettersperre]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_Sperre_MitarbeiteraktualisierungOnEmailadressen_old]  DEFAULT ((0)) FOR [Email_Sperre_Mitarbeiteraktualisierung]
GO
ALTER TABLE [dbo].[Emailadressen] ADD  CONSTRAINT [DF_Emailadressen_Email_Sperre_GeburtstagsmailsOnEmailadressen_old]  DEFAULT ((0)) FOR [Email_Sperre_Geburtstagsmails]
GO
