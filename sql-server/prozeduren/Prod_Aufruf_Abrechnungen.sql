USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Abrechnungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Abrechnungen] 
           
@intVER_ID			int		= 0,
@bSchreibrecht		bit		= 0
		

AS


IF	@intVER_ID = 0
	RETURN



IF	@bSchreibrecht = 0
	
	BEGIN
	SELECT	Abr_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Kostenvoranschlag, Abr_Ehrenamtspauschale,
			Abr_Übungsleiterpauschale, G.VER_ID, VER_Name, Au.Auf_ID, Auf_Titel
	
	FROM	Zentraldateien.dbo.Abrechnungen A
	
			LEFT OUTER JOIN
			Zentraldateien.dbo.Verbände G ON A.VER_ID = G.VER_ID
		
			LEFT OUTER JOIN
			Zentraldateien.dbo.Aufträge Au ON A.Auf_ID = Au.Auf_ID
	
	WHERE	A.VER_ID = @intVER_ID
	
	RETURN
	END


	
	ELSE

	BEGIN

	SELECT	Abr_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Kostenvoranschlag, Abr_Ehrenamtspauschale,
			Abr_Übungsleiterpauschale, G.VER_ID, VER_Name, Au.Auf_ID, Auf_Titel

	FROM	Zentraldateien.dbo.Abrechnungen A

			LEFT OUTER JOIN
			Zentraldateien.dbo.Verbände G ON A.VER_ID = G.VER_ID

			LEFT OUTER JOIN
			Zentraldateien.dbo.Aufträge Au ON A.Auf_ID = Au.Auf_ID

	RETURN
	END



RETURN







GO
