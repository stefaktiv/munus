USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Konten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Konten] 
           

	@intID				int = 0,
	@intAufrufart		int = 1,
	@dBeginn			date = NULL,
	@dEnde				date = NULL
		

AS



-- Aufruf der Barkonten / Barkasse
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		K.Kto_ID, Kto_Nr, Kto_aktuell, ISNULL(Ums_Kontostand_laufend, 0) AS Ums_Kontostand_laufend, Ums_Kontostand_Datum
			   
	FROM		Konten K

				LEFT OUTER JOIN
				Umsätze Ums ON		Ums.Kto_ID = K.Kto_ID
								AND	Ums_ID = (SELECT MAX(Ums_ID) FROM Umsätze WHERE Kto_ID = K.Kto_ID)
		   
	WHERE		Kto_Barkonto = 1

	END



-- Aufruf der Konten für das Onlinebanking und die Barkassen des jeweiligen Verbands
IF	@intAufrufart = 2
	
	BEGIN

	SELECT		K.Kto_ID, Kto_Nr, Kto_Barkonto, Kto_Onlinebanking
			   
	FROM		Konten K

				LEFT OUTER JOIN
				PersKto PK		ON	K.Kto_ID = PK.Kto_ID
				
				LEFT OUTER JOIN
				Verbände G	ON	G.VER_ID = PK.VER_ID	
		   
	WHERE		Kto_aktuell = 1
	
			AND	((G.VER_ID= @intID AND Kto_Onlinebanking = 1)
				OR
				Kto_Barkonto = 1
				)

	END



-- Aufruf der Konten für das Onlinebanking und die Barkassen des jeweiligen Verbands -- Startsaldo
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Barkonto, Kto_Onlinebanking
			   
	FROM		Konten K

				LEFT OUTER JOIN
				PersKto PK		ON	K.Kto_ID = PK.Kto_ID
				
				LEFT OUTER JOIN
				Verbände G			ON	G.VER_ID = PK.VER_ID	
		   
	WHERE		Kto_aktuell = 1
			
			AND	K.Kto_ID NOT IN (	SELECT		Kto_ID
									FROM		Umsätze
									WHERE		Ums_Buchungsdatum >= @dBeginn
											AND	Ums_Buchungsdatum <= @dEnde)
	
			AND	((G.VER_ID= @intID AND Kto_Onlinebanking = 1)
				OR
				Kto_Barkonto = 1
				)

	END


-- QS-Menü Aufruf der Konten für das Onlinebanking und die Barkassen des jeweiligen Verbands, bei denen im letzten oder laufenden Jahr kein Saldo vorhanden ist
IF	@intAufrufart = 99
	
	BEGIN

	SELECT		K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Barkonto, Kto_Onlinebanking, YEAR(CURRENT_TIMESTAMP) - 1 AS Jahr
			   
	FROM		Konten K

				LEFT OUTER JOIN
				PersKto PK		ON	K.Kto_ID = PK.Kto_ID
				
				LEFT OUTER JOIN
				Verbände G			ON	G.VER_ID = PK.VER_ID	
		   
	WHERE		Kto_aktuell = 1
			
			AND	K.Kto_ID NOT IN (	SELECT		Kto_ID
									FROM		Umsätze
									WHERE		Ums_Buchungsdatum >= (	SELECT DATEADD(YEAR, -1, DATEFROMPARTS(YEAR(CURRENT_TIMESTAMP), 1, 1)) )
											AND	Ums_Buchungsdatum <= (	SELECT DATEADD(DAY, -1, DATEFROMPARTS(YEAR(CURRENT_TIMESTAMP), 1, 1)) )
								)
	
			AND	(
				(G.VER_ID= @intID AND Kto_Onlinebanking = 1)
				OR
				Kto_Barkonto = 1
				)
    
	UNION

	SELECT		K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Barkonto, Kto_Onlinebanking, YEAR(CURRENT_TIMESTAMP) AS Jahr
			   
	FROM		Konten K

				LEFT OUTER JOIN
				PersKto PK		ON	K.Kto_ID = PK.Kto_ID
				
				LEFT OUTER JOIN
				Verbände G			ON	G.VER_ID = PK.VER_ID	
		   
	WHERE		Kto_aktuell = 1
			
			AND	K.Kto_ID NOT IN (	SELECT		Kto_ID
									FROM		Umsätze
									WHERE		Ums_Buchungsdatum >= (	SELECT DATEFROMPARTS(YEAR(CURRENT_TIMESTAMP), 1, 1))
											AND	Ums_Buchungsdatum <= (	SELECT DATEADD(DAY, -1, DATEADD(YEAR, 1, DATEFROMPARTS(YEAR(CURRENT_TIMESTAMP), 1, 1))))
								)
	
			AND	(
				(G.VER_ID= @intID AND Kto_Onlinebanking = 1)
				OR
				Kto_Barkonto = 1
				)

	END	









RETURN






GO
