USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_XML_Res]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_XML_Res] 
           
	@int_ID			int		= 0,
	@intAufrufart	int		= 1
		

AS



-- Aufruf beim Öffnen des Importmenüs
IF	@intAufrufart = 1
	
	BEGIN

	SELECT	XML_Res_ID, Anmeldung_Res_ID, Anmeldung_ID, FZO_ID, FZO_Titel, Res_ID, Res_Titel
			   
	FROM	XML_Res XR

			INNER JOIN
			[XML]	X	ON XR.Anmeldung_ID = XML_ID
		   
	WHERE	ID = @int_ID

	RETURN

	END



-- Aufruf im Rahmen der Abarbeitung des Datenimports
IF	@intAufrufart = 2
	
	BEGIN

	SELECT	XML_Res_ID, Anmeldung_Res_ID, Anmeldung_ID, XR.FZ_ID, XR.FZO_ID, FZO_Titel, XR.Res_ID, XR.Res_Titel,  
			ISNULL(Res_Buchung, 0) AS Res_Buchung, Res_Buchung_Betrag
			   
	FROM	XML_Res XR

			LEFT OUTER JOIN
			Ressourcen R	ON XR.Res_ID = R.Res_ID
		   
	WHERE	Anmeldung_ID = @int_ID

	RETURN

	END








RETURN





GO
