USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Anrede]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Anrede] (@intID int, @intID_Art int)

RETURNS NVARCHAR(50)


AS

BEGIN

DECLARE @strAnrede		nvarchar(50)
DECLARE @strGeschlecht	nvarchar(20)


-- Es wurde eine Pers_ID übergeben
IF	@intID_Art = 1
	
	BEGIN
	
	IF	((SELECT Pers_Geschlecht FROM Personen WHERE Pers_ID = @intID) = 10)
		BEGIN
		SET @strAnrede = 'Lieber'
		RETURN @strAnrede
		END

	IF	((SELECT Pers_Geschlecht FROM Personen WHERE Pers_ID = @intID) = 20)
		BEGIN
		SET @strAnrede = 'Liebe'
		RETURN @strAnrede
		END

	IF	@strAnrede = '' OR @strAnrede IS NULL
		BEGIN
		SET @strAnrede = 'Liebe/r'
		RETURN @strAnrede
		END

	END


-- Es wurde eine PersFZ_ID übergeben
IF	@intID_Art = 2
	
	BEGIN
	
	IF	((SELECT Pers_Geschlecht FROM Personen P INNER JOIN PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID) = 10)
		BEGIN
		SET @strAnrede = 'Lieber'
		RETURN @strAnrede
		END

	IF	((SELECT Pers_Geschlecht FROM Personen P INNER JOIN PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID) = 20)
		BEGIN
		SET @strAnrede = 'Liebe'
		RETURN @strAnrede
		END

	IF	@strAnrede = '' OR @strAnrede IS NULL
		BEGIN
		SET @strAnrede = 'Liebe/r'
		RETURN @strAnrede
		END

	END



-- Es wurde eine PersFZ_ID übergeben, aber gemeint ist der Gruppenleiter
IF	@intID_Art = 3
	
	BEGIN
	
	SET @strGeschlecht = (	SELECT 	GL.Pers_Geschlecht			
							FROM	PersFZ PFZ
									INNER JOIN 
									Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID
									INNER JOIN
									Personen P		ON P.Pers_ID = PFZ.Pers_ID
									LEFT OUTER JOIN
									PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
									LEFT OUTER JOIN
									Ressourcen R	ON R.Res_ID = PFR.Res_ID
													
									LEFT OUTER JOIN
									Personen GL		ON GL.Pers_ID = R.Pers_ID
									
									WHERE	PFZ.PersFZ_ID = @intID
											AND R.Res_Kategorie = 100
							)


	IF	@strGeschlecht = 10
		BEGIN
		SET @strAnrede = 'Lieber'
		RETURN @strAnrede
		END

	IF	@strGeschlecht = 20
		BEGIN
		SET @strAnrede = 'Liebe'
		RETURN @strAnrede
		END

	IF	@strAnrede = '' OR @strAnrede IS NULL
		BEGIN
		SET @strAnrede = 'Liebe/r'
		RETURN @strAnrede
		END

	END


-- Es wurde eine Res_ID übergeben, um das Geschlecht des Gruppenleiters herauszufinden
IF	@intID_Art = 4
	
	BEGIN
	
	SET @strGeschlecht = (	SELECT 	GL.Pers_Geschlecht			
							FROM	Ressourcen R	

									LEFT OUTER JOIN
									Personen GL		ON GL.Pers_ID = R.Pers_ID
									
									WHERE	R.Res_ID = @intID)


	IF	@strGeschlecht = 10
		BEGIN
		SET @strAnrede = 'Lieber'
		RETURN @strAnrede
		END

	IF	@strGeschlecht = 20
		BEGIN
		SET @strAnrede = 'Liebe'
		RETURN @strAnrede
		END

	IF	@strAnrede = '' OR @strAnrede IS NULL
		BEGIN
		SET @strAnrede = 'Liebe/r'
		RETURN @strAnrede
		END

	END







RETURN @strAnrede


END
GO
