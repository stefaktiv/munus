USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Akt_Konto_Anmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE FUNCTION [dbo].[Akt_Konto_Anmeldung]
	(	
	@intDE_ID						int		= 0,
	@intFZ_ID						int		= 0,
	@intPersFZ_ID					int		= 0
	)

RETURNS TABLE 

WITH SCHEMABINDING 

AS  
RETURN 

(

SELECT TOP(1)	@intPersFZ_ID AS PersFZ_ID, DE_ID, FZ_ID, Kto_IBAN, Kto_Bank, Kto_Inhaber

FROM	(	SELECT		DE.DE_ID, 0 AS FZ_ID, PK.PersKto_ID, PK.Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ, Kto_Inhaber
			   
			FROM		dbo.Datenbankeinstellungen DE
			
						INNER JOIN
						(SELECT PersKto_ID, Kto_ID, DE_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PK	ON	PK.DE_ID = DE.DE_ID 

						INNER JOIN
						(	SELECT		Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ, Kto_Inhaber
							FROM		dbo.Konten 
							WHERE		Kto_aktuell = 1

						)	AS E ON E.Kto_ID = PK.Kto_ID

			WHERE		(DE.DE_ID = @intDE_ID OR @intDE_ID=0)
		
						AND
		
						((PK.PersKto_TS IS NULL) OR
						(PK.PersKto_ID =	(	SELECT TOP 1	PersKto_ID
												FROM		(SELECT PersKto_ID, DE_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto3		
												WHERE		DE_ID = DE.DE_ID
														AND PersKto_TS = (		SELECT		MAX(PersKto_TS) AS Expr1
																				FROM		(SELECT PersKto_ID, DE_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto2
																				WHERE		DE_ID = DE.DE_ID))))


		UNION


		SELECT		0 AS DE_ID, F.FZ_ID, PK.PersKto_ID, PK.Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ, Kto_Inhaber
			   
		FROM		dbo.Freizeiten F
			
					INNER JOIN
					(SELECT PersKto_ID, Kto_ID, FZ_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PK	ON	PK.FZ_ID = F.FZ_ID 

					INNER JOIN
					(	SELECT		Kto_ID, Kto_Nr, Kto_IBAN, Kto_BIC, Kto_Bank, Kto_Bank_Ort, Kto_BLZ, Kto_Inhaber
						FROM		dbo.Konten 
						WHERE		Kto_aktuell = 1

					)	AS K ON K.Kto_ID = PK.Kto_ID

		WHERE		(F.FZ_ID = @intFZ_ID OR @intFZ_ID=0)
		
					AND
		
					((PK.PersKto_TS IS NULL) OR
					(PK.PersKto_ID =	(	SELECT TOP 1	PersKto_ID
											FROM		(SELECT PersKto_ID, FZ_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto3		
											WHERE		FZ_ID = F.FZ_ID
													AND PersKto_TS = (		SELECT		MAX(PersKto_TS) AS Expr1
																			FROM		(SELECT PersKto_ID, FZ_ID, PersKto_TS FROM dbo.PersKto WHERE PersKto_inaktuell = 0) AS PersKto2
																			WHERE		FZ_ID = F.FZ_ID))))

		) AS ZR


ORDER BY FZ_ID DESC


)
GO
