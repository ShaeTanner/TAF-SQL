/* This shows all donations since 2020 for all of TAF, including donations not related to adoptions.
Technically it could miss a donation if a cashier incorrectly rings up one receipt up with multiple donation line items,
such as 25 and 25 instead of 50.  */

WITH RawDonations AS (

SELECT
  k.animal_id, 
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
    sysadm.lineitem li
    INNER JOIN sysadm.receipt r 
        ON r.receipt_no = li.receipt_no
    LEFT JOIN sysadm.kennel k 
        ON k.receipt_no = r.receipt_no
    LEFT JOIN sysadm.animal a 
        ON a.animal_id = k.animal_id

WHERE
  r.receipt_date >= '2020-01-01'
  AND (k.location IS NULL OR k.location NOT LIKE 'HEND%')
  AND li.item_code IN ('ADOPT DONATIONS', 'DONATION@SALE')
 
  AND NOT EXISTS (
        SELECT 1 
        FROM sysadm.receipt r_void 
        WHERE r_void.receipt_no = STUFF(r.receipt_no, 1, 1, 'J'))


)
SELECT * FROM RawDonations 
WHERE RowNum = 1
ORDER BY receipt_date DESC;
