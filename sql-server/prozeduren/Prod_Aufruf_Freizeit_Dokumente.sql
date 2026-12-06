USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Dokumente]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Dokumente] 
           
	@intID				int,
	@intAufrufart		int	= 1

		

AS


DECLARE	@intFZ_ID		int



-- Aufruf der Liste der Dokumente für das Freizeitmenü
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		DS_ID,VER_ID, FZ_ID, FZ_Versand, PersFZ_ID, DS_Verwendungszweck, DS_Zielgruppe, Kat_Klartext AS Zielgruppe,
				DS_Dateiname, DS_Dateiendung, DS_Anlagedatum, dbo.Benutzer_Name(DS_angelegt_durch) AS DS_angelegt_durch
			   
	FROM		dbo.Dokumentenspeicher DS
		   
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	DS_Zielgruppe = Kat_Wert
										AND	Kat_Schlüssel = 4	

	WHERE		FZ_ID = @intID

	END


-- Ruft alle Dokumente auf, die zum Versand anstehen
IF	@intAufrufart = 2
	BEGIN

	SELECT		DS_ID, DS_Dateiname, DS_Dateiendung
			   
	FROM		dbo.Dokumentenspeicher
		   
	WHERE		FZ_ID = @intID 
			AND FZ_Versand <> 0
	END


-- Ruft alle Dokumente auf, die zum Versand anstehen und berücksichtigt die Zielgruppe
IF	@intAufrufart = 3
	
	BEGIN

	DECLARE @bRes_Teilnehmer	bit = NULL
	DECLARE @bRes_Begleitperson	bit = NULL
	DECLARE @bRes_Mitarbeiter	bit = NULL


	-- Zuerst relevante Werte der Freizeitanmeldung feststellen
	SELECT	@intFZ_ID			= FZ_ID,
			@bRes_Teilnehmer	= (	CASE WHEN PersFZ_Status_Person	>= 100	AND PersFZ_Status_Person < 200	THEN 1 ELSE NULL END),
			@bRes_Begleitperson = (	CASE WHEN PersFZ_Status_Person	>= 200	AND PersFZ_Status_Person < 300	THEN 1 ELSE NULL END),
			@bRes_Mitarbeiter	= (	CASE WHEN PersFZ_Status_Person	>= 300	AND PersFZ_Status_Person < 400	THEN 1 ELSE NULL END)
	FROM	dbo.PersFZ PFZ
	WHERE	PersFZ_ID = @intID


	-- Beim Aufruf der relevanten Dokumente mit BIT-Maskierung die Zielgruppe berücksichtigen
	SELECT		DS_ID, DS_Dateiname, DS_Dateiendung
			   
	FROM		dbo.Dokumentenspeicher
		   
	WHERE		FZ_ID = @intFZ_ID
			AND FZ_Versand <> 0
			AND	(DS_Zielgruppe & 1 <> 0 OR @bRes_Teilnehmer IS NULL)
			AND	(DS_Zielgruppe & 2 <> 0 OR @bRes_Begleitperson IS NULL)
			AND	(DS_Zielgruppe & 4 <> 0 OR @bRes_Mitarbeiter IS NULL)

	END



-- Ruft alle Dokumente auf, die zum Upload bestimmt sind
IF	@intAufrufart = 4
	BEGIN

	SELECT		DS_ID, VER_ID, FZ_ID, FZ_Versand, PersFZ_ID, DS_Verwendungszweck,
				DS_Zielgruppe, DS_Dateiname, DS_Dateiendung, DS_Copyright, DS_Copyright_Link, DS_Hashwert
			   
	FROM		dbo.Dokumentenspeicher
		   
	WHERE		FZ_ID = @intID 
			AND DS_Verwendungszweck >= 300
	
	END



RETURN







GO
