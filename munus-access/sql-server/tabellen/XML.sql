USE [Munus]
GO
/****** Objekt:  Table [dbo].[XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[XML](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Adr_ID] [int] NULL,
	[Email_ID] [int] NULL,
	[Tel_ID] [int] NULL,
	[Handy_ID] [int] NULL,
	[Fax_ID] [int] NULL,
	[PersFZ_ID] [int] NULL,
	[FÜZ_erforderlich] [bit] NOT NULL,
	[XML_ID] [int] NULL,
	[XML_Freizeit] [int] NULL,
	[XML_FZ_ID] [int] NULL,
	[XML_Status_Person] [int] NULL,
	[XML_Nachname] [nvarchar](100) NULL,
	[XML_Vorname] [nvarchar](100) NULL,
	[XML_Geburtstag] [datetime] NULL,
	[XML_Geschlecht] [int] NULL,
	[XML_Straße] [nvarchar](150) NULL,
	[XML_Nr_von] [int] NULL,
	[XML_Nr_bis] [int] NULL,
	[XML_Buchstabe] [nvarchar](3) NULL,
	[XML_Zusatz] [nvarchar](100) NULL,
	[XML_PLZ] [nvarchar](10) NULL,
	[XML_Ort] [nvarchar](150) NULL,
	[XML_Emailadresse] [nvarchar](150) NULL,
	[XML_Tel_Landesvorwahl] [nvarchar](5) NULL,
	[XML_Tel_Vorwahl] [nvarchar](10) NULL,
	[XML_Telefon] [nvarchar](40) NULL,
	[XML_Handy_Landesvorwahl] [nvarchar](5) NULL,
	[XML_Handy_Vorwahl] [nvarchar](10) NULL,
	[XML_Handy] [nvarchar](40) NULL,
	[XML_Fax_Landesvorwahl] [nvarchar](5) NULL,
	[XML_Fax_Vorwahl] [nvarchar](10) NULL,
	[XML_Fax] [nvarchar](40) NULL,
	[XML_Anzahl_FZO] [int] NOT NULL,
	[XML_Gruppe_ID] [int] NULL,
	[XML_Gruppe] [nvarchar](100) NULL,
	[XML_Gruppenleiter] [bit] NOT NULL,
	[XML_Gruppenleiter_Code] [nvarchar](20) NULL,
	[XML_Gruppenleiter_ID] [bigint] NOT NULL,
	[XML_Geschwisterrabatt] [bit] NOT NULL,
	[XML_Optionsfeld_1] [nvarchar](255) NULL,
	[XML_Optionsfeld_1_Beschr] [nvarchar](100) NULL,
	[XML_Optionsfeld_2] [nvarchar](255) NULL,
	[XML_Optionsfeld_2_Beschr] [nvarchar](100) NULL,
	[XML_Optionsfeld_3] [nvarchar](255) NULL,
	[XML_Optionsfeld_3_Beschr] [nvarchar](100) NULL,
	[XML_Bildrechte] [bit] NOT NULL,
	[XML_Anmeldedatum] [datetime] NULL,
	[XML_Anmeldezeit] [nvarchar](10) NULL,
	[XML_IP] [nvarchar](20) NULL,
	[XML_Browser] [nvarchar](150) NULL,
	[XML_Beruf] [nvarchar](100) NULL,
	[XML_Konfession] [int] NULL,
	[XML_Hinweis] [nvarchar](255) NULL,
	[XML_Aufmerksam] [int] NULL,
	[XML_Quellinfo] [nvarchar](255) NULL,
	[XML_Pers_ID] [int] NULL,
	[XML_Importiert] [bit] NOT NULL,
	[XML_Anlagedatum] [datetime] NULL,
	[XML_angelegt_durch] [int] NULL,
	[XML_Letzte_Änderung] [datetime] NULL,
	[XML_geändert_durch] [int] NULL,
	[XML_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [XML_PK] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_FZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_FZ_ID] ON [dbo].[XML]
(
	[XML_FZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_XML_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_XML_ID] ON [dbo].[XML]
(
	[XML_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_FÜZ_erforderlich]  DEFAULT ((0)) FOR [FÜZ_erforderlich]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Anzahl_FZO]  DEFAULT ((0)) FOR [XML_Anzahl_FZO]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Gruppenleiter]  DEFAULT ((0)) FOR [XML_Gruppenleiter]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Gruppenleiter_ID]  DEFAULT ((0)) FOR [XML_Gruppenleiter_ID]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Geschwisterrabatt]  DEFAULT ((0)) FOR [XML_Geschwisterrabatt]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Bildrechte]  DEFAULT ((0)) FOR [XML_Bildrechte]
GO
ALTER TABLE [dbo].[XML] ADD  CONSTRAINT [DF_XML_XML_Importiert]  DEFAULT ((0)) FOR [XML_Importiert]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Adressen] FOREIGN KEY([Adr_ID])
REFERENCES [dbo].[Adressen] ([Adr_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Adressen]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Emailadressen] FOREIGN KEY([Email_ID])
REFERENCES [dbo].[Emailadressen] ([Email_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Emailadressen]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_PersFZ] FOREIGN KEY([PersFZ_ID])
REFERENCES [dbo].[PersFZ] ([PersFZ_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_PersFZ]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Personen]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Rufnummern] FOREIGN KEY([Tel_ID])
REFERENCES [dbo].[Rufnummern] ([Tel_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Rufnummern]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Rufnummern1] FOREIGN KEY([Handy_ID])
REFERENCES [dbo].[Rufnummern] ([Tel_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Rufnummern1]
GO
ALTER TABLE [dbo].[XML]  WITH CHECK ADD  CONSTRAINT [FK_XML_Rufnummern2] FOREIGN KEY([Fax_ID])
REFERENCES [dbo].[Rufnummern] ([Tel_ID])
GO
ALTER TABLE [dbo].[XML] CHECK CONSTRAINT [FK_XML_Rufnummern2]
GO
