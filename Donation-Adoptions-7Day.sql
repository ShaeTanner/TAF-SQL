/* This shows all donations since 2020 for the adoptions department, including only donations related to adoptions. 
Technically it could miss a donation if a cashier incorrectly rings up one receipt up with multiple donation line items,
such as 25 and 25 instead of 50.  */

WITH RawDonations AS (

SELECT
  k.animal_id, 
  k.impound_no,
  r.receipt_date,
  k.outcome_date,
  k.outcome_type,
  k.outcome_subtype,
  r.receipt_no,
  li.item_code,
  li.unit_price AS donation_amount,
  k.outcome_by_id AS outcomed_by,

  CASE 
    WHEN a.animal_type IS NULL THEN 'General/No Animal'
    WHEN a.animal_type in ('DOG', 'CAT', 'BIRD') THEN a.animal_type
    WHEN a.breed_group IN ('RODENT', 'REPTILE', 'MAMMAL', 'INSECT') THEN a.primary_breed
    WHEN a.breed_group IN ('FISH', 'RABBIT') THEN a.breed_group
    ELSE a.animal_type 
  END AS species,
 
  ROW_NUMBER() OVER (
          PARTITION BY r.receipt_no 
          ORDER BY k.animal_id DESC
      ) as RowNum

FROM
    sysadm.kennel k 
    INNER JOIN sysadm.animal a 
        ON a.animal_id = k.animal_id
    INNER JOIN sysadm.receipt r 
        ON r.receipt_no = k.receipt_no
    INNER JOIN sysadm.lineitem li 
        ON li.receipt_no = r.receipt_no 

WHERE
  NOT k.location LIKE 'HEND%' 
  AND NOT k.kennel_stat = 'INFO ONLY' 
  AND ((k.outcome_type = 'ADOPTION' AND k.outcome_subtype <> 'FOSTER') OR (k.outcome_type = 'FOSTER' AND k.outcome_subtype = 'ADOPT'))
  AND NOT ( k.outcome_type = 'FOSTER' AND k.outcome_subtype = 'ADOPT' AND k.intake_type = 'FOSTER' AND k.intake_subtype = 'ADOPT' AND k.source_id = k.owner_id ) --this specifically filters out clinic visits and clerical appointments 
  AND (k.receipt_no IS NOT NULL OR k.outcome_date IS NOT NULL)
  AND li.item_code IN ('ADOPT DONATIONS', 'DONATION@SALE')
  AND CAST(r.receipt_date AS DATE) >= DATEADD(day, -7, CAST(GETDATE() AS DATE))
 
  AND NOT EXISTS (
        SELECT 1 
        FROM sysadm.receipt r_void 
        WHERE r_void.receipt_no = STUFF(k.receipt_no, 1, 1, 'J'))



)
SELECT * FROM RawDonations 
WHERE RowNum = 1
ORDER BY receipt_date DESC;
