USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Version]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Version] 
           
AS


SELECT	*
			   
FROM	[Version]
		   
WHERE	Version_ID = (	SELECT	MAX(Version_ID)
						FROM	Version)


RETURN





GO
