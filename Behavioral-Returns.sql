/* This shows all animals that were returned in the last 30 days for behavioral reasons, 
so we can alert the behavior team and work on interventions to get the animal into a more adoptable condition. 
Made for Andrew F. */

SELECT
  k.impound_no,
  k.animal_id,
  k.intake_type,
  k.intake_subtype,
  k.intake_date,
  k.animal_source,
  k.reason, --short form from a list of pre-defined values
  p.animal_comment --paragraph of text explaining the reason selection
FROM
    Sysadm.kennel k
LEFT JOIN 
    Sysadm.animal_profile p ON k.animal_id = p.animal_id
WHERE
    k.animal_source = 'shelter'
    AND k.reason IN (
        'AFRAID',
        'BARKS',
        'VOCAL',
        'BEHAVIOR',
        'HYPER',
        'DESTRUC IN',
        'DESTRUC OT',
        'DISOBIDIEN',
        'ESCAPES',
        'WANTS OUT',
        'HOUSE SOIL'
    )
    WHERE intake_date >= DATEADD(day, -30, CAST(GETDATE() AS DATE))
