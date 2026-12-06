USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Rechnung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Rechnung] 
           
		@intVER_ID						int					= 0,
		@dRe_Datum						datetime			= NULL,
		@strRe_Nummer					nvarchar(10)		= NULL,
		@bRe_abgeschickt				bit					= 0,
		@bRe_bezahlt					bit					= 0,
		@strRe_Zusatztext				nvarchar(MAX)		= NULL,
		@intBenutzer_ID				int		= NULL


AS




-- Name des Benutzers für die Zentraldatei (dort weiterhin als Text gespeichert)
DECLARE	@strBenutzername	nvarchar(100)	= dbo.Benutzer_Name(@intBenutzer_ID)
SET NOCOUNT ON


DECLARE @intRe_ID int


-- Erst einmal die Abrechnung anlegen
INSERT INTO [Zentraldateien].[dbo].Rechnungen
					
			(	VER_ID,
				Re_Datum,
				Re_Nummer,
				Re_abgeschickt,
				Re_bezahlt,
				Re_Zusatztext,
				Re_Anlagedatum,
				Re_angelegt_durch,
				Re_Letzte_Änderung,
				Re_geändert_durch)

     VALUES

			(	@intVER_ID,
				@dRe_Datum,
				@strRe_Nummer,
				@bRe_abgeschickt,
				@bRe_bezahlt,
				@strRe_Zusatztext,
				CONVERT(DATE, GETDATE()), 
				@strBenutzername, 
				CONVERT(DATE, GETDATE()), 
				@strBenutzername)
				
				
				

-- Jetzt die ID holen
SET @intRe_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intRe_ID AS Re_ID



RETURN @intRe_ID





GO
