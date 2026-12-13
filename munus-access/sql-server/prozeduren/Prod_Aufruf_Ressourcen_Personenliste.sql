USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Ressourcen_Personenliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Ressourcen_Personenliste] 
           

@intID						int				= 0,
@intAufrufart				int				= 1
		

AS


SET NOCOUNT ON


DECLARE @intFZO_ID					int
DECLARE @bRes_nur_männlich			bit
DECLARE	@bRes_nur_weiblich			bit
DECLARE @strFilter_Geschlecht		nvarchar(10)	= NULL
DECLARE	@intRes_Zielgruppe			int				= NULL
DECLARE	@intFilter_Zielgruppe		int				= NULL
DECLARE	@intFilter_Zielgruppe_TNBP	bit				= NULL
DECLARE	@intFilter_SP_Teilnehmer	int				= NULL
DECLARE	@intFilter_SP_Begleitperson	int				= NULL
DECLARE	@intFilter_SP_Mitarbeiter	int				= NULL




-- Aufruf einer einzelnen Ressource anhand der übergebenen ID
IF	@intAufrufart = 1

	BEGIN		

	-- Werte übernehmen
	SELECT	@intFZO_ID			= FZO_ID,
			@bRes_nur_männlich	= Res_nur_männlich,
			@bRes_nur_weiblich	= Res_nur_weiblich,
			@intRes_Zielgruppe	= Res_Zielgruppe
	FROM	Ressourcen 
	WHERE	Res_ID = @intID

	IF	@bRes_nur_männlich = 1
		SET @strFilter_Geschlecht = 10

	IF	@bRes_nur_weiblich = 1
		SET @strFilter_Geschlecht = 20


	--BIT-Maskierung berücksichtigen
	IF	@intRes_Zielgruppe <> 0
		BEGIN

		IF	@intRes_Zielgruppe & 1 = 0
			SET	@intFilter_SP_Teilnehmer = 0

		IF	@intRes_Zielgruppe & 2 = 0
			SET	@intFilter_SP_Begleitperson = 0

		IF	@intRes_Zielgruppe & 4 = 0
			SET	@intFilter_SP_Mitarbeiter = 0

		END


	SELECT	*

	FROM	(

				SELECT		PFZ.PersFZ_ID, PFZ.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Adr_PLZ,
							FZO.FZO_ID, F.FZ_ID, PFR.PersFZRes_inaktuell, ISNULL(R.Res_Buchung_Betrag, 0) AS Kosten, PersFZ_Status_Person,
							PersFZ_IST_Teilnehmer AS SP_Teilnehmer, PersFZ_IST_BP AS SP_Begleitperson, PersFZ_IST_Mitarbeiter AS SP_Mitarbeiter,
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN PFR.Res_ID ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN PFR1.Res_ID ELSE	R.Res_ID END END) AS Res_ID,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN R.Res_Titel ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN R1.Res_Titel ELSE	'' END END) AS Res_Titel,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN PFR.PersFZRes_ID ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN PFR1.PersFZRes_ID ELSE	0 END END) AS PersFZRes_ID,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN 1 ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN 2 ELSE	0 END END) AS Status_Gebucht
				
				FROM		dbo.Ressourcen R

							INNER JOIN
							dbo.Freizeitoptionen FZO			ON	R.FZO_ID = FZO.FZO_ID

							INNER JOIN
							dbo.Freizeiten F					ON FZO.FZ_ID = F.FZ_ID

							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell	PFZ		ON F.FZ_ID = PFZ.FZ_ID

							LEFT OUTER JOIN
							dbo.PersFZRes PFR					ON	PFR.PersFZ_ID = PFZ.PersFZ_ID
																AND PFR.Res_ID = @intID

							LEFT OUTER JOIN
							dbo.PersFZRes PFR1					ON PFR1.PersFZ_ID = PFZ.PersFZ_ID
																AND PFR1.Res_ID <> @intID
																AND PFR1.PersFZRes_inaktuell = 0
																AND PFR1.Res_ID IN (	SELECT	Res_ID
																						FROM	dbo.Ressourcen
																						WHERE	FZO_ID = @intFZO_ID)

							LEFT OUTER JOIN
							Ressourcen R1			ON PFR1.Res_ID = R1.Res_ID

							LEFT OUTER JOIN
							Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = PFZ.Pers_ID  

				WHERE		R.Res_ID = @intID
						AND	Pers_Status <> 300

			) AS ZR

	WHERE		(	Pers_Geschlecht = @strFilter_Geschlecht OR @strFilter_Geschlecht IS NULL)
			AND	(	SP_Teilnehmer = @intFilter_SP_Teilnehmer OR @intFilter_SP_Teilnehmer IS NULL)
			AND	(	SP_Begleitperson = @intFilter_SP_Begleitperson OR @intFilter_SP_Begleitperson IS NULL)
			AND	(	SP_Mitarbeiter = @intFilter_SP_Mitarbeiter OR @intFilter_SP_Mitarbeiter IS NULL)

	END



-- Aufruf einer vorgefilterten Ressource anhand der übergebenen ID
IF	@intAufrufart = 2

	BEGIN		

	-- Werte übernehmen
	SELECT	@intFZO_ID			= FZO_ID,
			@bRes_nur_männlich	= Res_nur_männlich,
			@bRes_nur_weiblich	= Res_nur_weiblich,
			@intRes_Zielgruppe	= Res_Zielgruppe
	FROM	Ressourcen 
	WHERE	Res_ID = @intID

	IF	@bRes_nur_männlich = 1
		SET @strFilter_Geschlecht = 10

	IF	@bRes_nur_weiblich = 1
		SET @strFilter_Geschlecht = 20


	--BIT-Maskierung berücksichtigen
	IF	@intRes_Zielgruppe <> 0
		BEGIN

		IF	@intRes_Zielgruppe & 1 = 0
			SET	@intFilter_SP_Teilnehmer = 0

		IF	@intRes_Zielgruppe & 2 = 0
			SET	@intFilter_SP_Begleitperson = 0

		IF	@intRes_Zielgruppe & 4 = 0
			SET	@intFilter_SP_Mitarbeiter = 0

		END
		
	

	SELECT	*

	FROM	(	SELECT		PFZ.PersFZ_ID, PFZ.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Adr_PLZ,
							FZO.FZO_ID, F.FZ_ID, PFR.PersFZRes_inaktuell, ISNULL(R.Res_Buchung_Betrag, 0) AS Kosten, PersFZ_Status_Person,
							PersFZ_IST_Teilnehmer AS SP_Teilnehmer, PersFZ_IST_BP AS SP_Begleitperson, PersFZ_IST_Mitarbeiter AS SP_Mitarbeiter,
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN PFR.Res_ID ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN PFR1.Res_ID ELSE	R.Res_ID END END) AS Res_ID,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN R.Res_Titel ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN R1.Res_Titel ELSE	'' END END) AS Res_Titel,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN PFR.PersFZRes_ID ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN PFR1.PersFZRes_ID ELSE	0 END END) AS PersFZRes_ID,				
							(	CASE WHEN PFR.PersFZRes_ID > 0						THEN 1 ELSE	
								CASE WHEN PFR1.PersFZRes_ID > 0						THEN 2 ELSE	0 END END) AS Status_Gebucht
				
				FROM		dbo.Ressourcen R

							INNER JOIN
							dbo.Freizeitoptionen FZO			ON	R.FZO_ID = FZO.FZO_ID
								
							INNER JOIN
							dbo.Freizeiten F					ON FZO.FZ_ID = F.FZ_ID

							INNER JOIN
							dbo.IS_Anmeldungen_Aktuell	PFZ		ON F.FZ_ID = PFZ.FZ_ID
								
							LEFT OUTER JOIN
							dbo.PersFZRes PFR					ON PFR.PersFZ_ID = PFZ.PersFZ_ID
																AND PFR.Res_ID = @intID
														
							LEFT OUTER JOIN
							dbo.PersFZRes PFR1					ON PFR1.PersFZ_ID = PFZ.PersFZ_ID
																AND PFR1.Res_ID <> @intID
																AND PFR1.PersFZRes_inaktuell = 0
																AND PFR1.Res_ID IN (	SELECT	Res_ID
																						FROM	dbo.Ressourcen
																						WHERE	FZO_ID = @intFZO_ID)

							LEFT OUTER JOIN
							dbo.Ressourcen R1					ON PFR1.Res_ID = R1.Res_ID
								
							LEFT OUTER JOIN
							dbo.Akt_Adresse(0, NULL) PA			ON PA.Pers_ID = PFZ.Pers_ID  


				WHERE		R.Res_ID = @intID
						AND	Pers_Status <> 300

			) AS ZR
	
	WHERE		(	Pers_Geschlecht = @strFilter_Geschlecht OR @strFilter_Geschlecht IS NULL)
			AND	(	SP_Teilnehmer = @intFilter_SP_Teilnehmer OR @intFilter_SP_Teilnehmer IS NULL)
			AND	(	SP_Begleitperson = @intFilter_SP_Begleitperson OR @intFilter_SP_Begleitperson IS NULL)
			AND	(	SP_Mitarbeiter = @intFilter_SP_Mitarbeiter OR @intFilter_SP_Mitarbeiter IS NULL)

	END







RETURN



GO
