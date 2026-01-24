/* This is for generally determining the adoptions stats since 2020, and includes prices paid. */

SELECT
    k.animal_id,
    a.animal_name,
    k.impound_no,
    k.kennel_no,
    r.receipt_date,
    k.outcome_date,
    k.outcome_type,
    k.outcome_subtype,
    k.owner_id,
    k.intake_date,
    k.receipt_no,

    CASE 
      WHEN a.animal_type in ('DOG', 'CAT', 'BIRD') 
        THEN a.animal_type
      WHEN a.breed_group IN ('RODENT', 'REPTILE', 'MAMMAL', 'INSECT')
        THEN a.primary_breed
      WHEN a.breed_group IN ('FISH', 'RABBIT')
        THEN a.breed_group
      ELSE a.animal_type
    END AS species,

    CASE 
        WHEN DATEDIFF(DAY, a.dob, k.outcome_date) < 31   THEN CAST(DATEDIFF(DAY, a.dob, k.outcome_date) AS VARCHAR(3)) + ' DAY(S)'
        WHEN DATEDIFF(DAY, a.dob, k.outcome_date) < 366 THEN CAST(DATEDIFF(MONTH, a.dob, k.outcome_date) AS VARCHAR(2)) + CASE WHEN DATEDIFF(MONTH, a.dob, k.outcome_date) = 1 THEN ' MONTH' ELSE ' MONTHS' END
        WHEN DATEDIFF(DAY, a.dob, k.outcome_date) > 365 THEN CAST(DATEDIFF(YEAR, a.dob, k.outcome_date) AS VARCHAR(2)) + CASE WHEN DATEDIFF(YEAR, a.dob, k.outcome_date) = 1 THEN ' YEAR' ELSE ' YEARS' END
        ELSE 'NO DOB'
    END AS age_at_outcome,

    li_data.item_codes,
    li_data.adoption_fees,
    li_dsct.discount_applied,
    li_dsct.discount_fee


FROM
  sysadm.kennel k 
  INNER JOIN sysadm.animal a ON a.animal_id = k.animal_id
  LEFT JOIN sysadm.receipt r ON r.receipt_no = k.receipt_no

  OUTER APPLY (
    SELECT 
      STUFF((
        SELECT ', ' + CAST(li.item_code AS VARCHAR(20))
        FROM sysadm.lineitem li
        WHERE 
          li.receipt_no = k.receipt_no 
          AND li.animal_id = k.animal_id 
          AND (li.item_code LIKE 'ADOPT%' OR li.item_code LIKE 'FOSTER%')
          AND li.item_code <> 'ADOPT DONATIONS'
          FOR XML PATH('')), 1, 2, '') AS item_codes,

      STUFF((
        SELECT ', ' + CAST(li.unit_price AS VARCHAR(20))
        FROM sysadm.lineitem li
        WHERE 
          li.receipt_no = k.receipt_no AND li.animal_id = k.animal_id 
          AND (li.item_code LIKE 'ADOPT%' OR li.item_code LIKE 'FOSTER%')
          AND li.item_code <> 'ADOPT DONATIONS'
          FOR XML PATH('')), 1, 2, '') AS adoption_fees
  ) AS li_data
  
  OUTER APPLY (
    SELECT 
      STUFF((
        SELECT ', ' + CAST(li.item_code AS VARCHAR(20))
        FROM sysadm.lineitem li
        WHERE 
          li.receipt_no = k.receipt_no AND li.animal_id = k.animal_id 
          AND li.item_code LIKE '%DSCT%'
          FOR XML PATH('')), 1, 2, '') AS discount_applied,
      STUFF((
        SELECT ', ' + CAST(li.unit_price AS VARCHAR(20))
        FROM sysadm.lineitem li
        WHERE li.receipt_no = k.receipt_no AND li.animal_id = k.animal_id 
          AND li.item_code LIKE '%DSCT%'
          FOR XML PATH('')), 1, 2, '') AS discount_fee
  ) AS li_dsct

  
WHERE
  r.receipt_date >= '2020-01-01'
  AND NOT k.location like 'HEND%' 
  AND NOT k.kennel_stat = 'INFO ONLY' 
  AND ((k.outcome_type = 'ADOPTION' and k.outcome_subtype <> 'FOSTER') OR (k.outcome_type = 'FOSTER' AND k.outcome_subtype = 'ADOPT'))
  AND NOT ( k.outcome_type = 'FOSTER' AND k.outcome_subtype = 'ADOPT' AND k.intake_type = 'FOSTER' AND k.intake_subtype = 'ADOPT' AND k.source_id = k.owner_id ) --this specifically filters out clinic visits and clerical appointments
  AND (k.receipt_no IS NOT NULL OR k.outcome_date IS NOT NULL) 
