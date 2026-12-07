CREATE OR ALTER VIEW dbo.vw_FTFR_Alternative
AS

WITH Repairs AS (
    SELECT DISTINCT
        s.ServiceConfirmationHeader,
        1 AS Has_Repair
    FROM SCI2 s
    INNER JOIN SCI_ItemCluster c
        ON s.ItemCode = c.ItemCode
    WHERE c.Description = 'Repair'
),

LastEndWork AS (
    SELECT
        ServiceConfirmationHeader,
        EndWork,
        ROW_NUMBER() OVER (
            PARTITION BY ServiceConfirmationHeader
            ORDER BY EndWork DESC
        ) AS rn
    FROM SCI2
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
    FROM SCH sch

    LEFT JOIN EQUIPMENT eq
        ON sch.EquipmentCode = eq.EquipmentCode

    LEFT JOIN PRODUCT p
        ON sch.MaterialCode = p.MaterialCode

    LEFT JOIN Repairs r
        ON sch.ServiceConfirmationHeader = r.ServiceConfirmationHeader

    LEFT JOIN LastEndWork lew
        ON sch.ServiceConfirmationHeader = lew.ServiceConfirmationHeader
       AND lew.rn = 1

    WHERE sch.EquipmentCode IS NOT NULL
      AND sch.HeaderStatusCode IN ('E0004', 'E0006')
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
                    TRY_CONVERT(BIGINT, b.ServiceConfirmationHeader) DESC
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
                TRY_CONVERT(BIGINT, d.ServiceConfirmationHeader)
        ) AS PreviousServiceConfirmationHeader,

        LAG(d.EndWork) OVER (
            PARTITION BY d.EquipmentCode
            ORDER BY
                d.EndWork,
                TRY_CONVERT(BIGINT, d.ServiceConfirmationHeader)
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
        -- Gli interventi non Repair non hanno classificazione FTF
        WHEN d.Has_Repair = 0 THEN NULL

        -- Gli interventi incompleti servono solo per lo storico
        WHEN d.HeaderStatusCode = 'E0006' THEN NULL

        -- Prima riparazione conosciuta
        WHEN rh.PreviousTimestamp IS NULL THEN 'FTF'

        -- Riparazione precedente oltre 30 giorni
        WHEN DATEDIFF(
            DAY,
            rh.PreviousTimestamp,
            d.EndWork
        ) > 30 THEN 'FTF'

        -- Riparazione precedente entro 30 giorni
        ELSE 'No FTF'
    END AS FTF

FROM Deduplicated d

LEFT JOIN RepairHistory rh
    ON d.ServiceConfirmationHeader = rh.ServiceConfirmationHeader;

GO