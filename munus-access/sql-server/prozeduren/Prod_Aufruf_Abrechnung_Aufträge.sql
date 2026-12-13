USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Abrechnung_Aufträge]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Abrechnung_Aufträge] 
           
@bErledigte		bit		= 0
		

AS


SELECT	Auf_ID, VER_ID, Auf_Titel, Auf_erledigt
FROM	Zentraldateien.dbo.Aufträge



RETURN





GO
