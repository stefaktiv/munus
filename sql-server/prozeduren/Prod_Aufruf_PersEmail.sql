USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_PersEmail] 
           
@intID						int,
@bPersEmail_inaktuell		bit		= NULL,
@intVerknüpfung				int
		


AS  



-- Es handelt sich um eine Personenverknüpfung
If	@intVerknüpfung = 1

	BEGIN

	SELECT		PE.PersEmail_ID, PE.Pers_ID, PE.PersEmail_inaktuell, 
				E.Email_ID, E.Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				(CASE WHEN E.Email_ID = AE.Email_ID THEN 1 ELSE 0 END) AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(@intID, NULL, NULL, NULL) AE	ON	PE.PersEmail_ID = AE.PersEmail_ID
		   
	WHERE		PE.Pers_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)

	RETURN

	END



-- Es handelt sich um eine Gemeindeverknüpfung
If	@intVerknüpfung = 2

	BEGIN

	SELECT		PersEmail_ID, Gmd_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		Gmd_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)

	RETURN

	END


-- Es handelt sich um eine Verbands-Verknüpfung
If	@intVerknüpfung = 3

	BEGIN

	SELECT		PersEmail_ID, VER_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		VER_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)

	RETURN

	END



-- Es handelt sich um eine Jugendring-Verknüpfung
If	@intVerknüpfung = 4

	BEGIN

	SELECT		PersEmail_ID, JUR_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		JUR_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)
    
	RETURN

	END



-- Es handelt sich um eine Organisations-Verknüpfung
If	@intVerknüpfung = 5

	BEGIN

	SELECT		PersEmail_ID, JUR_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		Org_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)
    
	RETURN

	END



-- Es handelt sich um eine Freizeit-Verknüpfung
If	@intVerknüpfung = 6

	BEGIN

	SELECT		PersEmail_ID, JUR_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		FZ_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)
    
	RETURN

	END



-- Es handelt sich um eine Verknüpfung zu den Datenbankeinstellungen
If	@intVerknüpfung = 7

	BEGIN

	SELECT		PersEmail_ID, JUR_ID, PersEmail_inaktuell, 
				E.Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Emailadressen E
	
				INNER JOIN
				dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
		   
	WHERE		DE_ID = @intID
			AND	(PersEmail_inaktuell=@bPersEmail_inaktuell OR @bPersEmail_inaktuell IS NULL)
    
	RETURN

	END



RETURN





GO
