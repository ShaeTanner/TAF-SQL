/* Who has adopted the most animals over the past 5 years. Used to identify potential hoarding or abuse of adoption system.  */

SELECT TOP 50
    k.owner_id,
    p.first_name,
    p.last_name,
    COUNT(DISTINCT k.animal_id) AS Total_Animals,
    COUNT(DISTINCT CASE WHEN a.animal_type = 'DOG' THEN k.animal_id END) AS Dogs,
    COUNT(DISTINCT CASE WHEN a.animal_type = 'CAT' THEN k.animal_id END) AS Cats,
    COUNT(DISTINCT CASE WHEN a.animal_type = 'BIRD' THEN k.animal_id END) AS Birds,
    COUNT(DISTINCT CASE WHEN a.breed_group = 'RABBIT' THEN k.animal_id END) AS Rabbits,
    COUNT(DISTINCT CASE WHEN a.breed_group = 'FISH' THEN k.animal_id END) AS Fish,
    COUNT(DISTINCT CASE WHEN a.breed_group = 'REPTILE' THEN k.animal_id END) AS Reptile
FROM
    sysadm.kennel k 
    INNER JOIN sysadm.animal a 
        ON a.animal_id = k.animal_id
    INNER JOIN sysadm.person p
        ON p.person_id= k.owner_id
WHERE
    outcome_date >= DATEADD(year, -5, GETDATE()) -- previous 5 years window of time
    AND (outcome_type = 'ADOPTION' OR (outcome_type = 'FOSTER' AND outcome_subtype = 'ADOPT')) --Any type of adoption or FTAs
    AND (a.animal_type in ('DOG', 'CAT', 'BIRD') OR a.breed_group in ('RABBIT', 'FISH', 'REPTILE')) -- The specific types of allowed animals)
    AND k.owner_id NOT IN ('P0615563', 'P1254706') -- exclude specific people we know and approve of
    AND p.first_name NOT LIKE '%rescue%' -- exclude rescue groups
    AND p.last_name NOT LIKE '%rescue%' -- exclude rescue groups
GROUP BY 
    k.owner_id,
    p.first_name,
    p.last_name
HAVING COUNT(DISTINCT k.animal_id) >= 5
ORDER BY 
    Total_Animals DESC
