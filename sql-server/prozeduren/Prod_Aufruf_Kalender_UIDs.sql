USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Kalender_UIDs]    Skriptdatum: 04.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Kalender_UIDs]

AS

-- Kennungen (Kal_UID) aller Kalendereinträge, die eine haben. Der Outlookimport überspringt
-- damit Termine, die schon im Kalender stehen.

SET NOCOUNT ON

SELECT	DISTINCT Kal_UID
FROM	dbo.Kalender
WHERE	Kal_UID <> N''

RETURN
GO
