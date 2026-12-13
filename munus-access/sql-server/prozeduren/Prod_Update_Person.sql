USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Person]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Person]

    @intPers_ID					int				= 0,
	@intPers_Status				int				= NULL,
    @strPers_Nachname			nvarchar(100)	= NULL,
    @strPers_Geburtsname		nvarchar(100)	= NULL,
    @strPers_Vorname			nvarchar(100)	= NULL,
    @strPers_Vorname_Weitere	nvarchar(100)	= NULL,
	@strPers_Nickname			nvarchar(100)	= NULL,
    @dPers_Geburtsdatum			datetime		= NULL,
    @strPers_Geburtsort			nvarchar(100)	= NULL,
    @intPers_Geburtsland		int				= NULL,
    @intPers_Geschlecht			int				= NULL,
    @intPers_Religion			int				= NULL,
	@strPers_Krankheiten		nvarchar(255)	= NULL,
    @strPers_Profil				int				= NULL,
    @bPers_Freizeitsperre		bit				= NULL,
    @bPers_Zwilling				bit				= NULL,
    @strPers_Hinweistext		nvarchar(500)	= NULL,
    @intBenutzer_ID			int	= NULL,
	@intAufrufart				int				= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL,	-- Hinweis zur Änderung, z. B. automatischer Vorgang
	@bPers_Geburtstag_Kalender	bit			= NULL	-- Geburtstag im Kalender zeigen (NULL: unverändert, auch bei Aufrufart 2)




AS  



IF  @intPers_ID = 0
    RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Personen

	SET		Pers_Status				= COALESCE(@intPers_Status, Pers_Status), 
			Pers_Nachname			= COALESCE(@strPers_Nachname, Pers_Nachname), 
			Pers_Geburtsname		= COALESCE(@strPers_Geburtsname, Pers_Geburtsname), 
			Pers_Vorname			= COALESCE(@strPers_Vorname, Pers_Vorname), 
			Pers_Vorname_Weitere	= COALESCE(@strPers_Vorname_Weitere, Pers_Vorname_Weitere), 
			Pers_Nickname			= COALESCE(@strPers_Nickname, Pers_Nickname), 
			Pers_Geburtsdatum		= COALESCE(@dPers_Geburtsdatum, Pers_Geburtsdatum), 
			Pers_Geburtsort			= COALESCE(@strPers_Geburtsort, Pers_Geburtsort), 
			Pers_Geburtsland		= COALESCE(@intPers_Geburtsland, Pers_Geburtsland), 
			Pers_Geschlecht			= COALESCE(@intPers_Geschlecht, Pers_Geschlecht), 
			Pers_Religion			= COALESCE(@intPers_Religion, Pers_Religion), 
			Pers_Krankheiten		= COALESCE(@strPers_Krankheiten, Pers_Krankheiten), 
			Pers_Profil				= COALESCE(@strPers_Profil, Pers_Profil), 
			Pers_Freizeitsperre		= COALESCE(@bPers_Freizeitsperre, Pers_Freizeitsperre), 
			Pers_Zwilling			= COALESCE(@bPers_Zwilling, Pers_Zwilling), 
			Pers_Geburtstag_Kalender	= COALESCE(@bPers_Geburtstag_Kalender, Pers_Geburtstag_Kalender), 
			Pers_Hinweistext		= COALESCE(@strPers_Hinweistext, Pers_Hinweistext), 
			Pers_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			Pers_geändert_durch		= @intBenutzer_ID,
			Pers_Änderungshinweis = @strÄnderungshinweis 

	WHERE	Pers_ID= @intPers_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Personen

	SET		Pers_Status				= @intPers_Status,
			Pers_Nachname			= @strPers_Nachname,
			Pers_Geburtsname		= @strPers_Geburtsname,
			Pers_Vorname			= @strPers_Vorname,
			Pers_Vorname_Weitere	= @strPers_Vorname_Weitere,
			Pers_Nickname			= @strPers_Nickname,
			Pers_Geburtsdatum		= @dPers_Geburtsdatum,
			Pers_Geburtsort			= @strPers_Geburtsort,
			Pers_Geburtsland		= @intPers_Geburtsland,
			Pers_Geschlecht			= @intPers_Geschlecht,
			Pers_Religion			= @intPers_Religion,
			Pers_Krankheiten		= @strPers_Krankheiten,
			Pers_Profil				= @strPers_Profil,
			Pers_Freizeitsperre		= @bPers_Freizeitsperre,
			Pers_Zwilling			= @bPers_Zwilling,
			Pers_Geburtstag_Kalender	= COALESCE(@bPers_Geburtstag_Kalender, Pers_Geburtstag_Kalender),
			Pers_Hinweistext		= @strPers_Hinweistext,
			Pers_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			Pers_geändert_durch		= @intBenutzer_ID,
			Pers_Änderungshinweis = @strÄnderungshinweis 

	WHERE	Pers_ID= @intPers_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END





RETURN


GO
