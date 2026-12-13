USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Teilnehmer_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Teilnehmer_Eckdaten] 
           
@intFZ_ID		int
		

AS


SET NOCOUNT ON


SELECT	@intFZ_ID AS FZ_ID, (ISNULL(Anzahl_TN, 0) + ISNULL(Anzahl_BP, 0)) AS AnzahlInsgesamtTNuBP, (ISNULL(Anzahl_TN_M, 0) + 
		ISNULL(Anzahl_BP_M, 0)) AS AnzahlMännerTNuBP, (ISNULL(Anzahl_TN_W, 0) + ISNULL(Anzahl_BP_W, 0)) AS AnzahlFrauenTNuBP,
		ISNULL(Anzahl_TN, 0) AS AnzahlTNInsgesamt, ISNULL(Anzahl_TN_M, 0) AS AnzahlTNMänner, ISNULL(Anzahl_TN_W, 0) AS AnzahlTNFrauen,
		ISNULL(Anzahl_BP, 0) AS AnzahlBPInsgesamt, ISNULL(Anzahl_TN_M, 0) AS AnzahlBPMänner, ISNULL(Anzahl_TN_W, 0) AS AnzahlBPFrauen,
		ISNULL(Anzahl_TN_BP_ANW, 0) AS AnzahlAnwesende, ISNULL(Anzahl_TN_BP_ANW_M, 0) AS AnzahlAnwesendeMänner, 
		ISNULL(Anzahl_TN_BP_ANW_W, 0) AS AnzahlAnwesendeFrauen, ISNULL(Anzahl_TN_BP_WL, 0) AS AnzahlvonPersFZ_Warteliste

FROM	dbo.Freizeiten F

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN				TN			ON F.FZ_ID = TN.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_M			TN_M		ON F.FZ_ID = TN_M.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_W			TN_W		ON F.FZ_ID = TN_W.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_BP				BP			ON F.FZ_ID = BP.FZ_ID

		LEFT OUTER JOIN	
		dbo.IS_Freizeiten_Anzahl_BP_M			BP_M		ON F.FZ_ID = BP_M.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_BP_W			BP_W		ON F.FZ_ID = BP_W.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_BP_WL		TN_BP_WL	ON F.FZ_ID = TN_BP_WL.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_BP_ANW		TN_BP_ANW	ON F.FZ_ID = TN_BP_ANW.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_BP_ANW_M	TN_BP_ANW_M	ON F.FZ_ID = TN_BP_ANW_M.FZ_ID

		LEFT OUTER JOIN
		dbo.IS_Freizeiten_Anzahl_TN_BP_ANW_W	TN_BP_ANW_W	ON F.FZ_ID = TN_BP_ANW_W.FZ_ID

WHERE	F.FZ_ID = @intFZ_ID



RETURN





GO
