USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeindemitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeindemitarbeiter] 
           
@intPersGmd_ID		int
		

AS


SET NOCOUNT ON

SELECT	*
FROM	PersGmd
WHERE	PersGmd_ID = @intPersGmd_ID


RETURN







GO
