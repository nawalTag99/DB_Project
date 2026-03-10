-- Query 1
SELECT
    oc.case_id,
    COUNT(DISTINCT i.patient_id) AS num_involved_patients,
    COUNT(DISTINCT c.doctor_id)  AS num_contributing_doctors,
    COUNT(DISTINCT (t.case_id, t."timestamp")) AS num_tests
FROM outbreak_case oc LEFT JOIN involves i ON i.case_id = oc.case_id
LEFT JOIN contribute_in c ON c.case_id = oc.case_id
LEFT JOIN test t ON t.case_id = oc.case_id
GROUP BY oc.case_id;


-- Query 2
SELECT 
	outbreak_case.ward_name 
FROM outbreak_case 
GROUP by outbreak_case.ward_name
HAVING COUNT(outbreak_case.case_id) > 2;



-- Query 3 
--make it simpler use only involve and patient id
SELECT patient.person_id	
FROM patient JOIN involves ON involves.patient_id = patient.person_id JOIN outbreak_case ON outbreak_case.case_id = involves.case_id
WHERE outbreak_case.detection_datetime BETWEEN '2024-04-01' AND '2024-06-30 23:59:59'
GROUP BY patient.person_id
HAVING COUNT(DISTINCT outbreak_case.case_id ) >= 3 
AND EXISTS( SELECT 1   
            FROM Involves i JOIN outbreak_case oc ON oc.case_id = i.case_id 
            WHERE i.patient_id = patient.person_id AND i.source_state = 'active' 
            AND oc.detection_datetime BETWEEN '2024-04-01 00:00:00' AND '2024-06-30 23:59:59')


-- Query 4
SELECT DISTINCT
    p.first_name,
    p.last_name
FROM contribute_in c1
JOIN contribute_in c2
    ON c1.case_id = c2.case_id
JOIN person p
    ON p.id = c2.doctor_id
WHERE c1.doctor_id IN (
    SELECT doctor_id
    FROM contribute_in
    GROUP BY doctor_id
    HAVING COUNT(DISTINCT case_id) = (
        SELECT MAX(cnt)
        FROM (
            SELECT COUNT(DISTINCT case_id) AS cnt
            FROM contribute_in
            GROUP BY doctor_id
        ) AS t
    )
)
AND c2.doctor_id <> c1.doctor_id
ORDER BY p.last_name, p.first_name;

-- Query 5
SELECT P.first_name, P.last_name
FROM Doctor D
JOIN Person P ON D.person_id = P.id
WHERE D.case_counter <= (
    SELECT PERCENTILE_DISC(0.10) WITHIN GROUP (ORDER BY case_counter)
    FROM Doctor
)
ORDER BY  P.last_name, P.first_name;



-- Query 6
SELECT oc.case_id, oc.infection_type, oc.ward_name, oc.detection_datetime, p.first_name || ' ' || p.last_name AS lead_doctor_name
FROM outbreak_case oc JOIN doctor d ON d.person_id = oc.lead_by_doctor_id JOIN Person p ON d.person_id = p.id
WHERE oc.status = 'active'

-- Query 7
SELECT outbreak_case.infection_type ,
	COUNT(outbreak_case.case_id) AS num_of_cases,
	COUNT(CASE WHEN status = 'active' THEN 1 END) AS num_active_cases
FROM outbreak_case
GROUP BY outbreak_case.infection_type

-- Query 8
SELECT
    sample.case_id,
    COUNT(*) AS num_samples
FROM Sample
GROUP BY sample.case_id
ORDER BY num_samples DESC
LIMIT 3;

-- Query 9
SELECT patient_id
FROM involves
WHERE source_state = 'active'
GROUP BY patient_id
HAVING COUNT(DISTINCT case_id) > 2 

-- Query 10
SELECT test.conducted_by_doctor_id,
	COUNT(test.conducted_by_doctor_id) AS total_tests,
	(   SELECT ts
        FROM test t
        WHERE t.conducted_by_doctor_id = test.conducted_by_doctor_id
        ORDER BY ts DESC
        LIMIT 1
    ) AS most_recent_test
FROM test
GROUP BY test.conducted_by_doctor_id
HAVING COUNT(test.conducted_by_doctor_id) > 8;





