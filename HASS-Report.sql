/* In partnership with HASS for a modern adoption process year long project. 
This report exports adoptions information directly to HASS for their research purposes, 
which they are combining with data from other shelters.    */


SELECT
  k.animal_id,
  k.outcome_type,
  k.outcome_subtype,
  k.intake_type,
  k.intake_subtype,
  k.intake_cond,
  k.location,
  a.sex,
  CAST(k.outcome_date AS DATE) AS outcome_date,
  CAST(k.intake_date AS DATE) AS intake_date,
  CAST(a.dob AS DATE) AS dob,
  
  CASE 
    WHEN a.animal_type in ('DOG', 'CAT', 'BIRD') 
      THEN a.animal_type
    WHEN a.breed_group IN ('RODENT', 'REPTILE', 'MAMMAL', 'INSECT')
      THEN a.primary_breed
    WHEN a.breed_group IN ('FISH', 'RABBIT')
      THEN a.breed_group
    ELSE a.animal_type
  END AS species,
  
  (ISNULL(CAST(p.street_no AS VARCHAR(6)),'') + ' ' + isnull(p.street_dir, '') + ' ' + ISNULL(p.street_name,'') + ' ' + ISNULL(p.street_type,'') + ' ' + ISNULL(p.city,'') + ' ' + ISNULL(p.state,'') ) AS outcomeAddress,
  
  p.zip_code AS outcomeZipCode


FROM
  sysadm.kennel k
    LEFT JOIN sysadm.animal a on a.animal_id = k.animal_id
    LEFT JOIN sysadm.person p ON p.person_id = k.owner_id


WHERE
  k.outcome_date between DATEADD(DAY,1,EOMONTH(GETDATE(),-2)) and EOMONTH(GETDATE(),-1)  --last calendar month
  AND NOT k.location like 'HEND%' -- Henderson animal shelter
  AND NOT k.intake_cond = 'DEAD' -- DOA
  AND NOT k.kennel_stat = 'INFO ONLY' --Remove info only impounds, they never came into TAF
  AND NOT k.intake_type in ('EUTH REQ', 'DISPO REQ') -- owner requested Euth or Disposal
  AND (k.outcome_type not in ('CANCELLED', 'FOSTER') or (k.outcome_type = 'FOSTER' and k.outcome_subtype = 'ADOPT'))






