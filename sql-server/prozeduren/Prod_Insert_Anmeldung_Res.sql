USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Anmeldung_Res]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Anmeldung_Res]

	@intAnmeldung_Res_ID		int				= NULL,
	@intAnmeldung_ID			int				= NULL,
	@intFZ_ID					int				= NULL,
	@intFZO_ID					int				= NULL,
	@intFZO_Titel				nvarchar(255)	= NULL,
	@intRes_ID					int				= NULL,
	@strRes_Titel				nvarchar(255)	= NULL,
	@intBenutzer_ID			int	= NULL


AS


SET NOCOUNT ON


DECLARE @intXML_Res_ID       int


INSERT INTO XML_Res (	Anmeldung_Res_ID, 
						Anmeldung_ID, 
						FZ_ID, 
						FZO_ID, 
						FZO_Titel, 
						Res_ID, 
						Res_Titel, 
						XML_Res_Anlagedatum, 
						XML_Res_angelegt_durch) 

VALUES (				@intAnmeldung_Res_ID, 
						@intAnmeldung_ID, 
						@intFZ_ID, 
						@intFZO_ID, 
						@intFZO_Titel, 
						@intRes_ID, 
						@strRes_Titel, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID)




SET @intXML_Res_ID = SCOPE_IDENTITY()

SELECT @intXML_Res_ID AS XML_Res_ID


RETURN


GO
