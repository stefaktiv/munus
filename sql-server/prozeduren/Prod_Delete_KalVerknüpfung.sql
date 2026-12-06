USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_KalVerknüpfung]    Skriptdatum: 03.12.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Delete_KalVerknüpfung] 

		@intKalPers_ID			int

AS  

-- Löst die Verknüpfung einer Person mit einem Kalendereintrag

IF 	ISNULL(@intKalPers_ID, 0) = 0
	RETURN


DELETE 
FROM	dbo.KalVerknüpfung 
WHERE	KalPers_ID = @intKalPers_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen

GO
