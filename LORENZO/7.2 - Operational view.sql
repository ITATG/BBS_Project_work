CREATE OR ALTER VIEW dbo.vw_FTFR_Operational
AS

WITH Repairs AS (

    SELECT DISTINCT
        s.ServiceConfirmationHeader,
        1 AS Has_Repair

    FROM dbo.SCI2 s

    INNER JOIN dbo.SCI_itemcluster c
        ON s.ItemCode = c.ItemCode

    WHERE c.Description = 'Repair'

),

EligibleE0006 AS (

    SELECT DISTINCT
        s.ServiceConfirmationHeader

    FROM dbo.SCI2 s

    INNER JOIN dbo.SCI_itemcluster c
        ON s.ItemCode = c.ItemCode

    INNER JOIN dbo.SCI_E0006Codes r
        ON r.ServiceConfirmationHeaderE0006Codes =
           s.ServiceConfirmationHeader

       AND r.ServiceConfirmationItemE0006Codes =
           s.ServiceConfirmationItem

    WHERE c.Description = 'Repair'

      AND r.ReasonCode IN (
          'Z017', -- I1: Temporary resolution
          'Z011', -- I3: End of working day
          'Z005', -- I4: Missing spare parts
          'Z016', -- I5: Additional colleague required
          'Z009', -- I6: Missing required skills
          'Z031'  -- I8: REMOCON unsuccessful
      )

),

LastEndWork AS (

    SELECT
        ServiceConfirmationHeader,
        EndWork,

        ROW_NUMBER() OVER (
            PARTITION BY ServiceConfirmationHeader
            ORDER BY EndWork DESC
        ) AS rn

    FROM dbo.SCI2

),

Base AS (

    SELECT
        sch.ServiceConfirmationHeader,
        sch.EquipmentCode,
        sch.CreationTimestamp,
        lew.EndWork,
        sch.ServiceTechnicianCode,
        sch.MaterialCode,
        p.MaterialDescription,
        sch.HeaderStatusCode,
        sch.EnergyTypeCode,
        sch.ProductTypeCode,
        sch.ProductType1,
        sch.ProductType2,
        sch.SkillProfileCode,
        sch.EquipmentAge,
        eq.ConstructionYear,
        eq.ManufacturerCode,
        eq.PowerCode,
        eq.WarrantyEndDate,
        eq.StartUpDate,

        ISNULL(r.Has_Repair, 0) AS Has_Repair

    FROM dbo.SCH sch

    LEFT JOIN dbo.EQUIPMENT eq
        ON sch.EquipmentCode = eq.EquipmentCode

    LEFT JOIN dbo.PRODUCT p
        ON sch.MaterialCode = p.MaterialCode

    LEFT JOIN Repairs r
        ON sch.ServiceConfirmationHeader =
           r.ServiceConfirmationHeader

    LEFT JOIN LastEndWork lew
        ON sch.ServiceConfirmationHeader =
           lew.ServiceConfirmationHeader
       AND lew.rn = 1

    LEFT JOIN EligibleE0006 e
        ON sch.ServiceConfirmationHeader =
           e.ServiceConfirmationHeader

    WHERE sch.EquipmentCode IS NOT NULL

      AND (
          sch.HeaderStatusCode = 'E0004'

          OR (
              sch.HeaderStatusCode = 'E0006'
              AND r.Has_Repair = 1
              AND e.ServiceConfirmationHeader IS NOT NULL
          )
      )

),

Deduplicated AS (

    SELECT *

    FROM (

        SELECT
            b.*,

            ROW_NUMBER() OVER (

                PARTITION BY
                    b.EquipmentCode,
                    b.EndWork,
                    b.Has_Repair,
                    b.HeaderStatusCode

                ORDER BY
                    TRY_CONVERT(
                        BIGINT,
                        b.ServiceConfirmationHeader
                    ) DESC

            ) AS RepairRank

        FROM Base b

    ) x

    WHERE
        x.Has_Repair = 0
        OR x.RepairRank = 1

),

RepairHistory AS (

    SELECT
        d.ServiceConfirmationHeader,

        LAG(d.ServiceConfirmationHeader) OVER (

            PARTITION BY d.EquipmentCode

            ORDER BY
                d.EndWork,
                TRY_CONVERT(
                    BIGINT,
                    d.ServiceConfirmationHeader
                )

        ) AS PreviousServiceConfirmationHeader,

        LAG(d.EndWork) OVER (

            PARTITION BY d.EquipmentCode

            ORDER BY
                d.EndWork,
                TRY_CONVERT(
                    BIGINT,
                    d.ServiceConfirmationHeader
                )

        ) AS PreviousTimestamp

    FROM Deduplicated d

    WHERE d.Has_Repair = 1

)

SELECT

    d.ServiceConfirmationHeader,
    d.EquipmentCode,
    d.CreationTimestamp,
    d.EndWork,
    d.ServiceTechnicianCode,
    d.MaterialCode,
    d.MaterialDescription,
    d.HeaderStatusCode,
    d.EnergyTypeCode,
    d.ProductTypeCode,
    d.ProductType1,
    d.ProductType2,
    d.SkillProfileCode,
    d.EquipmentAge,
    d.ConstructionYear,
    d.ManufacturerCode,
    d.PowerCode,
    d.WarrantyEndDate,
    d.StartUpDate,
    d.Has_Repair,

    rh.PreviousServiceConfirmationHeader,
    rh.PreviousTimestamp,

    CASE

        WHEN d.Has_Repair = 1
         AND rh.PreviousTimestamp IS NOT NULL

        THEN DATEDIFF(
            DAY,
            rh.PreviousTimestamp,
            d.EndWork
        )

    END AS DaysSincePrevious,

    CASE

        -- Non-repair interventions
        WHEN d.Has_Repair = 0
        THEN NULL

        -- Incomplete repairs contribute to history only
        WHEN d.HeaderStatusCode = 'E0006'
        THEN NULL

        -- First known repair
        WHEN rh.PreviousTimestamp IS NULL
        THEN 'FTF'

        -- Previous repair older than 30 days
        WHEN DATEDIFF(
            DAY,
            rh.PreviousTimestamp,
            d.EndWork
        ) > 30
        THEN 'FTF'

        -- Previous repair within 30 days
        ELSE 'No FTF'

    END AS FTF

FROM Deduplicated d

LEFT JOIN RepairHistory rh
    ON d.ServiceConfirmationHeader =
       rh.ServiceConfirmationHeader;

GO