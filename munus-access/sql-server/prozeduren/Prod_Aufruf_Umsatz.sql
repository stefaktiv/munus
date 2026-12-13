USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Umsatz]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO







CREATE PROCEDURE [dbo].[Prod_Aufruf_Umsatz] 
           
@intUms_ID				int,
@Ums_bearbeitet			bit	= 0,
@intAufrufart			int	= 1
		


AS




-- Direkter Aufruf eines bestimmten Umsatzes zur Bearbeitung
IF	@intAufrufart = 1
	BEGIN
	SELECT		*
	FROM		Umsätze
	WHERE		Ums_ID = @intUms_ID
	RETURN
	END


-- Ruft die Eckdaten zu einem bestimmten Umsatz auf
IF	@intAufrufart = 2
	BEGIN
	SELECT		Ums_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, Ums_Kontonummer_Partner, Ums_BLZ_Partner, Ums_IBAN_Partner,
				Ums_Verwendungszweck, Ums_bearbeitet
	FROM		Umsätze
	WHERE		Ums_ID = @intUms_ID
	RETURN
	END


-- Ruft den noch nicht verbuchten Restbetrag eines Umsatzes auf
IF	@intAufrufart = 3
	BEGIN
	SELECT		1 AS Treffer, (Ums_Betrag - ISNULL(SUM(BU_Betrag), 0)) AS Unverbuchter_Restbetrag
	FROM		Umsätze U
				
				LEFT OUTER JOIN
				Buchungen BU	ON U.Ums_ID = BU.Ums_ID
								AND BU.BUA_ID IN (	SELECT	BUA_ID
													FROM	Buchungsart
													WHERE	BUA_Kostenvoranschlag <> 1)

	WHERE		U.Ums_ID = @intUms_ID

	GROUP BY	Ums_Betrag

	RETURN
	END


-- Ruft die Umsatzinformation auf
IF	@intAufrufart = 4
	BEGIN
	
	SELECT		Ums_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, ISNULL(Ums_Kontonummer_Partner, Kto_Nr) AS Ums_Kontonummer_Partner,
				ISNULL(Ums_BLZ_Partner, Kto_BLZ) AS Ums_BLZ_Partner, ISNULL(Ums_IBAN_Partner, Kto_IBAN) AS Ums_IBAN_Partner,
				Ums_Kto_ID_Partner, Ums_Verwendungszweck, Ums_Anlagedatum, dbo.Benutzer_Name(Ums_angelegt_durch) AS Ums_angelegt_durch,
				Ums_letzte_Änderung, dbo.Benutzer_Name(Ums_geändert_durch) AS Ums_geändert_durch
	
	FROM		(	SELECT		Ums_ID, Ums_Buchungsdatum, Ums_Betrag, Ums_Auftraggeber, ISNULL(Ums_Kto_ID_Partner, 0) AS Ums_Kto_ID_Partner, 
								(CASE WHEN Ums_Kontonummer_Partner = '' THEN NULL ELSE Ums_Kontonummer_Partner END) AS Ums_Kontonummer_Partner, 
								(CASE WHEN Ums_BLZ_Partner = '' THEN NULL ELSE Ums_BLZ_Partner END) AS Ums_BLZ_Partner, 
								(CASE WHEN Ums_IBAN_Partner = '' THEN NULL ELSE Ums_IBAN_Partner END) AS Ums_IBAN_Partner,
								Ums_Verwendungszweck, Ums_Anlagedatum, Ums_angelegt_durch, Ums_letzte_Änderung, Ums_geändert_durch,
								Kto_Inhaber, Kto_Nr, Kto_BLZ, Kto_IBAN

					FROM		Umsätze U
				
								LEFT OUTER JOIN
								Konten K		ON K.Kto_ID = U.Ums_Kto_ID_Partner

					WHERE		Ums_ID = @intUms_ID
				
				) AS ZR
	
	RETURN
	END



RETURN


GO
