USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Person]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Person] 
           
		@strPers_Nachname			nvarchar(50)		= NULL,
		@strPers_Geburtsname		nvarchar(50)		= NULL,
		@strPers_Vorname			nvarchar(50)		= NULL,
		@strPers_Vorname_Weitere	nvarchar(50)		= NULL,
		@dPers_Geburtsdatum			date				= NULL,
		@strPers_Geburtsort 		nvarchar(50)		= NULL,
        @intPers_Geburtsland		int					= NULL,
		@intPers_Geschlecht			int					= NULL,
		@intPers_Religion			int					= NULL,
		@strPers_Profil				nvarchar(50)		= NULL,
        @intBenutzer_ID			int		= NULL,
		@bRückgabeID				bit					= 1


AS


SET NOCOUNT ON


DECLARE	@intPers_ID		int



INSERT INTO Personen (	Pers_Nachname, 
						Pers_Geburtsname, 
						Pers_Vorname, 
						Pers_Vorname_Weitere, 
						Pers_Geburtsdatum,
						Pers_Geburtsort, 
						Pers_Geburtsland, 
						Pers_Geschlecht, 
						Pers_Religion, 
						Pers_Profil, 
						Pers_Anlagedatum, 
						Pers_angelegt_durch, 
						Pers_Letzte_Änderung, 
						Pers_geändert_durch, Pers_Änderungshinweis)

VALUES (				@strPers_Nachname, 
						@strPers_Geburtsname, 
						@strPers_Vorname, 
						@strPers_Vorname_Weitere, 
						@dPers_Geburtsdatum, 
						@strPers_Geburtsort, 
						@intPers_Geburtsland, 
						@intPers_Geschlecht, 
						@intPers_Religion, 
						@strPers_Profil, 
						CONVERT(DATE, GETDATE()),
						@intBenutzer_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID, NULL)


SET  @intPers_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intPers_ID
	END

	ELSE

	BEGIN
	SELECT @intPers_ID AS Pers_ID
	END



RETURN @intPers_ID





GO
