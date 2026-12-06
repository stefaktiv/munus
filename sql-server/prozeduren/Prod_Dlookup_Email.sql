USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup_Email]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Dlookup_Email] 

@intPers_ID		int

AS

DECLARE @strEmail_Adresse	nvarchar(250)



SET	@strEmail_Adresse =

	(	SELECT			Email_Adresse

		FROM			Personen P
			
						LEFT OUTER JOIN
						Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

		WHERE			P.Pers_ID = @intPers_ID
	)
					

IF	@strEmail_Adresse IS NULL
	BEGIN
	SET @strEmail_Adresse = 0
	END



SELECT @strEmail_Adresse AS Email_Adresse



RETURN






GO
