USE [Munus]
GO
/****** Objekt:  Table [dbo].[KalAusnahme]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KalAusnahme](
	[KalAus_ID] [int] IDENTITY(1,1) NOT NULL,
	[Kal_ID] [int] NOT NULL,
	[KalAus_Datum] [date] NOT NULL,
	[KalAus_Ersatz_Kal_ID] [int] NULL,
	[KalAus_Anlagedatum] [datetime] NULL,
	[KalAus_angelegt_durch] [int] NULL,
 CONSTRAINT [PK_KalAusnahme] PRIMARY KEY CLUSTERED 
(
	[KalAus_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_KalAusnahme_Termin]    Skriptdatum: 04.12.2026 ******/
CREATE UNIQUE NONCLUSTERED INDEX [IX_KalAusnahme_Termin] ON [dbo].[KalAusnahme]
(
	[Kal_ID] ASC,
	[KalAus_Datum] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[KalAusnahme]  WITH CHECK ADD  CONSTRAINT [FK_KalAusnahme_Kalender] FOREIGN KEY([Kal_ID])
REFERENCES [dbo].[Kalender] ([Kal_ID])
GO
ALTER TABLE [dbo].[KalAusnahme] CHECK CONSTRAINT [FK_KalAusnahme_Kalender]
GO
