USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldungen] 
           

@intAufrufart		int		= 1,
@intID				int		
		


AS  




-- Die Pers-IDs aller Freizeitteilnehmer ausgeben
IF	@intAufrufart = 1
	BEGIN
	SELECT		Pers_ID
	FROM		dbo.IS_Anmeldungen_Aktuell	WITH(NOEXPAND)
	WHERE		PersFZ_IST_Teilnehmer = 1
			AND	FZ_ID = @intID
	RETURN
	END


-- Die Pers-IDs aller Freizeitmitarbeiter ausgeben
IF	@intAufrufart = 2
	BEGIN
	SELECT		Pers_ID
	FROM		dbo.IS_Anmeldungen_Aktuell	WITH(NOEXPAND)
	WHERE		PersFZ_IST_Mitarbeiter = 1
			AND	FZ_ID = @intID
	RETURN
	END




GO
