USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Admin_Email]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Admin_Email] 
		

AS

DECLARE @Liste	varchar(Max)


SELECT	@Liste = ISNULL(@Liste + '; ','') + Benutzer_Emailadresse

FROM	Benutzer

WHERE	Benutzer_Entwickler = 1


SELECT @Liste AS strBenutzer_Emailadresse



RETURN





GO
