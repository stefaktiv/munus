USE [Munus]
GO
/****** Objekt:  Table [dbo].[KalVerknüpfung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KalVerknüpfung](
	[KalPers_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[Kal_ID] [int] NULL,
	[KalVer_Status] [int] NULL,
	[KalVer_inaktuell] [bit] NOT NULL,
	[KalVer_inaktuell_seit] [datetime] NULL,
	[KalVer_Anlagedatum] [datetime] NULL,
	[KalVer_angelegt_durch] [int] NULL,
	[KalVer_Letzte_Änderung] [datetime] NULL,
	[KalVer_geändert_durch] [int] NULL,
	[KalVer_TS] [timestamp] NOT NULL,
 CONSTRAINT [KalVerknüpfung_FK] PRIMARY KEY CLUSTERED 
(
	[KalPers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_JUR_FK] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_JUR_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_FZ_FK] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_FZ_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_Gemeinden_FK] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_Gemeinden_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_VER_FK] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_VER_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_Kal_FK] FOREIGN KEY([Kal_ID])
REFERENCES [dbo].[Kalender] ([Kal_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_Kal_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_Org_FK] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_Org_FK]
GO
ALTER TABLE [dbo].[KalVerknüpfung]  WITH CHECK ADD  CONSTRAINT [KalVerknüpfung_Personen_FK] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[KalVerknüpfung] CHECK CONSTRAINT [KalVerknüpfung_Personen_FK]
GO
