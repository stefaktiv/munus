USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeitoption]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeitoption] 
           

	@intFZO_ID			int				= 0,
	@intAufrufart		int				= 1


AS


-- Fehler abfangen
IF	@intFZO_ID = 0
	RETURN


-- Gibt die Daten einer bestimmten Freizeitoption zurück
IF	@intAufrufart = 1
	
	BEGIN

	SELECT	*
	
	FROM	Freizeitoptionen

	WHERE	FZO_ID = @intFZO_ID


	END



-- Gibt die Anzahl der Anmeldungen zurück, bei denen eine Auswahlmöglichkeit der Freizeitoption gesetzt wurde
IF	@intAufrufart = 2
	
	BEGIN

	SELECT	Count(*) AS Anzahl
	
	FROM	PersFZRes PFR

			INNER JOIN
			Ressourcen R	ON PFR.Res_ID = R.Res_ID

			WHERE	FZO_ID = @intFZO_ID


	RETURN

	END





RETURN




GO
