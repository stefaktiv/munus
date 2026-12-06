USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Split]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Split]
(
    @String			NVARCHAR(4000),
    @Delimiter		NCHAR(1),
	@intMax_Länge	INT
)

RETURNS TABLE

WITH SCHEMABINDING

AS

RETURN

(

    WITH Split(stpos,endpos)
    
	AS
	
	(	SELECT 0 AS stpos, CHARINDEX(@Delimiter, @String) AS endpos
		
		UNION ALL
		
		SELECT	endpos+1, CHARINDEX(@Delimiter, @String, endpos + 1)
		FROM	Split
		WHERE	endpos > 0
    )


    SELECT	'Id'	= ROW_NUMBER() OVER (ORDER BY (SELECT 1)),
			'Data'	=	(	CASE	WHEN Len(SUBSTRING(@String, stpos, COALESCE(NULLIF(endpos,0), LEN(@String) + 1) - stpos)) < @intMax_Länge
								THEN SUBSTRING(@String, stpos, COALESCE(NULLIF(endpos,0), LEN(@String) + 1) - stpos)
								ELSE NULL
								END
						)
    
	FROM Split

)


GO
