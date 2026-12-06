USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Finanzen_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Finanzen_Eckdaten] 
           
@intFZ_ID		int,
@intAufrufart	int = 0
		

AS


-- Aktualisiert am 07.10.2019
DECLARE @intFZ_Art AS int


IF	@intAufrufart = 1
	BEGIN
	SET @intFZ_Art = 1000
	END
	Else
	BEGIN
	SET @intFZ_Art = NULL
	END


-- Wenn eine FZ-ID übergeben wurde, Ergebnis für eine Freizeit
IF	@intFZ_ID <> 0
	BEGIN

	SELECT	@intFZ_ID AS FZ_ID, 
			BUK_ID_Einnahmen, CONVERT(NVARCHAR, BUK_E.BUK_Nummer) + ' 00 ' + BUK_E.BUK_Titel AS BUK_Einnahmentext, 
			BUK_ID_Ausgaben, CONVERT(NVARCHAR, BUK_A.BUK_Nummer) + ' 00 ' + BUK_A.BUK_Titel AS BUK_Ausgabentext, 
			ISNULL(TN_Gebühren_Gesamt, 0) AS TN_Gebühren_Gesamt, ISNULL(TN_Gebühren_bezahlt, 0) AS TN_Gebühren_bezahlt, 
			ISNULL(TN_Gebühren_ohne_Zusätze, 0) AS TN_Gebühren_regulär, 
			ISNULL(TN_Gebühren_Rabatte, 0) AS TN_Gebühren_gewährte_Rabatte, 
			ISNULL(Stornogebühren, 0) AS Stornogebühren, ISNULL(Stornogebühren_bezahlt, 0) AS Stornozahlung, 
			(ISNULL(Buchungen_mit_KV, 0) +  (ISNULL(Betrag_pro_TN, 0) * ISNULL(Anzahl_TN, 0)) + (ISNULL(Betrag_pro_BP, 0) * ISNULL(Anzahl_BP, 0)) +
			(ISNULL(Betrag_pro_MA, 0) * ISNULL(Anzahl_MA, 0))) AS Gesamtsumme_Buchungsliste,
			ISNULL(Buchungen_ohne_KV, 0) AS Bereits_bezahlte_Kosten, (ISNULL(TN_Gebühren_Gesamt, 0) + ISNULL(Stornogebühren, 0) + 
			ISNULL(Buchungen_mit_KV, 0) +  (ISNULL(Betrag_pro_TN, 0) * ISNULL(Anzahl_TN, 0)) + (ISNULL(Betrag_pro_BP, 0) * ISNULL(Anzahl_BP, 0)) +
			(ISNULL(Betrag_pro_MA, 0) * ISNULL(Anzahl_MA, 0))
			
			) AS Finanzübersicht

	FROM	dbo.Freizeiten F

			LEFT OUTER JOIN
			dbo.Buchungskategorien BUK_E											ON F.BUK_ID_Einnahmen = BUK_E.BUK_ID

			LEFT OUTER JOIN
			dbo.Buchungskategorien BUK_A											ON F.BUK_ID_Ausgaben = BUK_A.BUK_ID


			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Anzahl_TN ATN						WITH (NOEXPAND)		ON F.FZ_ID = ATN.FZ_ID
			
			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Anzahl_BP ABP						WITH (NOEXPAND)		ON F.FZ_ID = ABP.FZ_ID
			
			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Anzahl_MA AMA						WITH (NOEXPAND)		ON F.FZ_ID = AMA.FZ_ID						
				
			LEFT OUTER JOIN
			dbo.IS_Freizeiten_TN_Gebühren_komplett TNGK			WITH (NOEXPAND)		ON F.FZ_ID = TNGK.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_TN_Gebühren_ohne_Zusätze TNGO		WITH (NOEXPAND)		ON F.FZ_ID = TNGO.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_TN_Gebühren_Rabatte TNGR			WITH (NOEXPAND)		ON F.FZ_ID = TNGR.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_TN_Gebühren_bezahlt TNGB			WITH (NOEXPAND)		ON F.FZ_ID = TNGB.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Stornogebühren SG					WITH (NOEXPAND)		ON F.FZ_ID = SG.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Stornogebühren_bezahlt SGB		WITH (NOEXPAND)		ON F.FZ_ID = SGB.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Buchungen_ohne_KV BoKV			WITH (NOEXPAND)		ON F.FZ_ID = BoKV.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Buchungen_mit_KV BmKV				WITH (NOEXPAND)		ON F.FZ_ID = BmKV.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Buchungen_pro_TN BpTN				WITH (NOEXPAND)		ON F.FZ_ID = BpTN.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Buchungen_pro_BP BpBP				WITH (NOEXPAND)		ON F.FZ_ID = BpBP.FZ_ID

			LEFT OUTER JOIN
			dbo.IS_Freizeiten_Buchungen_pro_MA BpMA				WITH (NOEXPAND)		ON F.FZ_ID = BpMA.FZ_ID


	WHERE	F.FZ_ID=@intFZ_ID

	RETURN
	END






	-- Eckdaten für alle zukünftigen Freizeiten, Events und Schulungen ausgeben
IF @intAufrufart = 0


	BEGIN

	SELECT	SUM(TN_Gebühren_Gesamt) AS TN_Gebühren_Gesamt, SUM(TN_Gebühren_bezahlt) AS TN_Gebühren_bezahlt, 
			SUM(Stornogebühren) AS Stornogebühren, SUM(Stornozahlung) AS Stornozahlung, SUM(TN_Gebühren_regulär) AS TN_Gebühren_regulär,
			SUM(TN_Gebühren_gewährte_Rabatte) AS TN_Gebühren_gewährte_Rabatte, SUM(Allgemeine_Buchungen) AS Allgemeine_Buchungen,
			SUM(Bereits_bezahlte_Kosten) AS Bereits_bezahlte_Kosten, SUM(Gesamtsumme_Buchungsliste) AS Gesamtsumme_Buchungsliste,
			SUM(Finanzübersicht) AS Finanzübersicht, 
			'Bezahlte Teilnehmerbeiträge & Stornozahlungen:' AS Bezahlt_Bezeichnungstext,
			'Bereits getätigte Ausgaben:' AS GS_Bezeichnungstext,
			'Eingegangene Beträge abzgl. Ausgaben:' AS FÜ_Bezeichnungstext

	FROM	(	SELECT	FZ_ID, Anzahl_MA, Anzahl_TN, Anzahl_BP, TN_Gebühren_Gesamt, TN_Gebühren_bezahlt, Stornogebühren,
						Stornozahlung, TN_Gebühren_regulär, TN_Gebühren_gewährte_Rabatte, 
						Allgemeine_Buchungen, Bereits_bezahlte_Kosten, Buchung_pro_TN, Buchung_pro_MA, Buchung_pro_BP,
						(Allgemeine_Buchungen + Buchung_pro_TN + Buchung_pro_MA + Buchung_pro_BP) AS Gesamtsumme_Buchungsliste,
						(TN_Gebühren_bezahlt + Stornozahlung + Allgemeine_Buchungen + Buchung_pro_TN + Buchung_pro_MA + Buchung_pro_BP) AS Finanzübersicht

				FROM	(	SELECT	HR.FZ_ID, Anzahl_MA, Anzahl_TN, Anzahl_BP, ISNULL(TN_Gebühren_Gesamt, 0) AS TN_Gebühren_Gesamt,
									ISNULL(TN_Gebühren_bezahlt, 0) AS TN_Gebühren_bezahlt, ISNULL(Stornogebühren, 0) AS Stornogebühren,
									ISNULL(Stornozahlung, 0) AS Stornozahlung, ISNULL(TN_Gebühren_regulär, 0) AS TN_Gebühren_regulär,
									ISNULL(TN_Gebühren_gewährte_Rabatte, 0) AS TN_Gebühren_gewährte_Rabatte,
									ISNULL(Allgemeine_Buchungen, 0) AS Allgemeine_Buchungen,
									ISNULL(Bereits_bezahlte_Kosten, 0) AS Bereits_bezahlte_Kosten, 
									ISNULL(Buchung_pro_TN * Anzahl_TN, 0) AS Buchung_pro_TN,
									ISNULL(Buchung_pro_MA * Anzahl_MA, 0) AS Buchung_pro_MA,
									ISNULL(Buchung_pro_BP * Anzahl_BP, 0) AS Buchung_pro_BP


							FROM	(	SELECT		FZ_ID

										FROM		dbo.Freizeiten

										WHERE		FZ_Beginn > GETDATE()
												AND	(FZ_Art = @intFZ_Art OR @intFZ_Art IS NULL)

										GROUP BY	FZ_ID
			
									) AS HR

			
									LEFT OUTER JOIN
									(		SELECT		F.FZ_ID, Count(PFMA.PersFZ_ID) AS Anzahl_MA

											FROM		dbo.Freizeiten F

														-- Mitarbeiterzahl
														LEFT OUTER JOIN
														dbo.PersFZ PFMA		ON	F.FZ_ID = PFMA.FZ_ID
																		AND	PFMA.PersFZ_Status_Person >= 300
																		AND PFMA.PersFZ_Absage = 0
																		AND PFMA.PersFZ_Stornierung = 0
																		AND PFMA.PersFZ_Warteliste = 0
								
											WHERE		FZ_Beginn > GETDATE()
												
											GROUP BY	F.FZ_ID

									) AS ZR1	ON HR.FZ_ID = ZR1.FZ_ID


									LEFT OUTER JOIN
									(		SELECT		F.FZ_ID, Count(PFTN.PersFZ_ID) AS Anzahl_TN

											FROM		dbo.Freizeiten F

														-- Teilnehmerzahl
														LEFT OUTER JOIN
														dbo.PersFZ PFTN		ON	F.FZ_ID = PFTN.FZ_ID
																		AND	PFTN.PersFZ_Status_Person < 200
																		AND PFTN.PersFZ_Absage = 0
																		AND PFTN.PersFZ_Stornierung = 0
																		AND PFTN.PersFZ_Warteliste = 0
										
											WHERE		FZ_Beginn > GETDATE()

											GROUP BY	F.FZ_ID

									) AS ZR2	ON HR.FZ_ID = ZR2.FZ_ID


									LEFT OUTER JOIN
									(		SELECT		F.FZ_ID, Count(PFBP.PersFZ_ID) AS Anzahl_BP

											FROM		dbo.Freizeiten F

														-- Anzahl Begleitpersonen
														LEFT OUTER JOIN
														dbo.PersFZ PFBP		ON	F.FZ_ID = PFBP.FZ_ID
																		AND	PFBP.PersFZ_Status_Person BETWEEN 200 AND 299
																		AND PFBP.PersFZ_Absage = 0
																		AND PFBP.PersFZ_Stornierung = 0
																		AND PFBP.PersFZ_Warteliste = 0
																			
								
											WHERE		FZ_Beginn > GETDATE()

											GROUP BY	F.FZ_ID

									) AS ZR3	ON HR.FZ_ID = ZR3.FZ_ID


									-- Berechnet die gesamten TN-Gebühren für die Freizeit
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Gesamt
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

										WHERE			BUA.BUA_ID IN (51, 52, 54, 55, 151, 152, 153, 154, 155)

										GROUP BY F.FZ_ID
			
									) AS TNG	ON HR.FZ_ID = TNG.FZ_ID


									-- Berechnet die bereits bezahlten TN-Gebühren für die Freizeit
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS TN_Gebühren_bezahlt
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

										WHERE			BUA.BUA_ID IN (11, 111)

										GROUP BY F.FZ_ID
			
									) AS TNGB	ON HR.FZ_ID = TNGB.FZ_ID


									-- Berechnet die gesamten Stornogebühren für die Freizeit
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS Stornogebühren
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

										WHERE			BUA.BUA_ID = 53

										GROUP BY F.FZ_ID
			
									) AS SG	ON HR.FZ_ID = SG.FZ_ID


									-- Berechnet die bereits bezahlten Stornogebühren für die Freizeit
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS Stornozahlung
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

										WHERE			BUA.BUA_ID IN (13, 113)

										GROUP BY F.FZ_ID
			
									) AS SGZ	ON HR.FZ_ID = SGZ.FZ_ID


									-- Berechnet die eigentlich fällige TN-Gebühren ohne Rabatte
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS TN_Gebühren_regulär
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

										WHERE			BUA.BUA_ID = 51

										GROUP BY F.FZ_ID
			
									) AS TNGR	ON HR.FZ_ID = TNGR.FZ_ID


									-- Berechnet die gewährten Rabatte
									LEFT OUTER JOIN
									(	SELECT			F.FZ_ID, SUM(BU_Betrag) AS TN_Gebühren_gewährte_Rabatte
				   
										FROM			dbo.Buchungen BU
						
														INNER JOIN
														dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
															
														INNER JOIN
														dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID
															
										WHERE			BUA.BUA_ID > 150

										GROUP BY F.FZ_ID
			
									) AS RA	ON HR.FZ_ID = RA.FZ_ID


									-- Allgemeine Freizeitbuchungen ohne Anmeldung
									LEFT OUTER JOIN
									(	SELECT	FZ_ID, SUM(BU_Betrag) AS Allgemeine_Buchungen

										FROM	dbo.Buchungen BU
					
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
										
										WHERE			BUA.BUA_PersFZ = 0
												AND		BUA.BUA_pro_PersFZ=0

										GROUP BY FZ_ID
						
									) AS AB	ON HR.FZ_ID = AB.FZ_ID


									-- Bereits bezahlte Einzelkosten der Freizeiten
									LEFT OUTER JOIN
									(	SELECT	FZ_ID, SUM(BU_Betrag) AS Bereits_bezahlte_Kosten

										FROM	dbo.Buchungen BU
					
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID
													
										WHERE			BUA_PersFZ = 0
												AND		BUA_pro_PersFZ=0
												AND		BUA_Kostenvoranschlag =0

										GROUP BY FZ_ID
						
									) AS BbK	ON HR.FZ_ID = BbK.FZ_ID


									-- Buchungen pro Teilnehmer
									LEFT OUTER JOIN
									(	SELECT	FZ_ID, SUM(BU_Betrag) AS Buchung_pro_TN

										FROM	dbo.Buchungen BU
					
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

										WHERE			BUA.BUA_PersFZ = 0
												AND		BUA.BUA_ID IN (31, 131)

										GROUP BY FZ_ID
						
									) AS BpT	ON HR.FZ_ID = BpT.FZ_ID


									-- Buchungen pro Mitarbeiter
									LEFT OUTER JOIN
									(	SELECT	FZ_ID, SUM(BU_Betrag) AS Buchung_pro_MA

										FROM	dbo.Buchungen BU
					
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

										WHERE			BUA.BUA_PersFZ = 0
												AND		BUA.BUA_ID IN (32, 132)

										GROUP BY FZ_ID
						
									) AS BpM	ON HR.FZ_ID = BpM.FZ_ID


									-- Buchungen pro Begleitperson
									LEFT OUTER JOIN
									(	SELECT	FZ_ID, SUM(BU_Betrag) AS Buchung_pro_BP

										FROM	dbo.Buchungen BU
					
												INNER JOIN
												dbo.Buchungsart BUA ON BUA.BUA_ID = BU.BUA_ID

										WHERE			BUA.BUA_PersFZ = 0
												AND		BUA.BUA_ID IN (33, 133)

										GROUP BY FZ_ID
						
									) AS BpB	ON HR.FZ_ID = BpB.FZ_ID


						) AS HR1

			) AS HR2


	RETURN
	END








RETURN







GO
