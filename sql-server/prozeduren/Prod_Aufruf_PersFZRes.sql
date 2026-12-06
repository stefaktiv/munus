USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersFZRes]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_PersFZRes] 
           

	@intPersFZ_ID			int				= NULL,
	@intFZ_ID				int				= NULL,
	@intPers_ID				int				= NULL,
	@strKategorie			nvarchar(15)	= NULL,
	@intFZO_ID				int				= NULL
		

AS


SET NOCOUNT ON


SELECT			PersFZRes_ID, PersFZ_ID, R.Res_ID, FZO_ID, FZ_ID, Pers_ID, XML_ID, Res_Kategorie, Res_Titel, 
				Pers_Nachname, R.Pers_Vorname, R.Pers_Geburtsdatum, Email_Adresse

FROM			PersFZRes PFR 

				INNER JOIN
         
			(	SELECT			Res_ID, FZO_ID, FZ_ID, P.Pers_ID, XML_ID, Res_Kategorie, Res_Titel, 
								Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Email_Adresse
			
				FROM			Ressourcen R 
						
								LEFT OUTER JOIN
								Personen P ON R.Pers_ID = P.Pers_ID 
						
								LEFT OUTER JOIN
								Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				WHERE			Res_aktuell <> 0 
						AND		(Res_Kategorie = @strKategorie OR @strKategorie IS NULL)
						AND		(R.Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
					
			) R ON PFR.Res_ID = R.Res_ID


WHERE				(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
			AND		(PersFZ_ID = @intPersFZ_ID OR @intPersFZ_ID IS NULL)
			AND		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND		(Res_Kategorie = @strKategorie OR @strKategorie IS NULL)
			AND		(FZO_ID = @intFZO_ID OR @intFZO_ID IS NULL)


RETURN



GO
