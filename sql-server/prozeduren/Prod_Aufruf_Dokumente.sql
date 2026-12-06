USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Dokumente]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Dokumente] 
           

@intID						int				= 0,
@intAufrufart				int				= 1		


AS  



-- Aufruf eines einzelnen Dokuments anhand der übergebenen ID
IF	@intAufrufart = 1

	BEGIN
	SELECT	DS_ID, VER_ID, FZ_ID, FZ_Versand, PersFZ_ID, DS_Verwendungszweck,
			DS_Zielgruppe, DS_Dateiname, DS_Dateiendung, DS_Copyright, DS_Copyright_Link, DS_Hashwert,
			DS_Anlagedatum, DS_angelegt_durch, DS_Letzte_Änderung, DS_geändert_durch
	FROM	dbo.Dokumentenspeicher
	WHERE	DS_ID = @intID
	RETURN
	END




RETURN


GO
