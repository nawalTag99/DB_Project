DROP TABLE IF EXISTS Test CASCADE;
DROP TABLE IF EXISTS Contribute_in CASCADE;
DROP TABLE IF EXISTS Involves CASCADE;
DROP TABLE IF EXISTS Sample_Patient CASCADE;
DROP TABLE IF EXISTS Sample CASCADE;
DROP TABLE IF EXISTS Outbreak_case CASCADE;
DROP TABLE IF EXISTS Ward CASCADE;
DROP TABLE IF EXISTS Person CASCADE;

-- Ward table
CREATE TABLE Ward (
    Name VARCHAR(50) PRIMARY KEY
);


-- Person table 
CREATE TABLE Person (
    Id INTEGER PRIMARY KEY,
    First_name VARCHAR(50) NOT NULL,
    Last_name VARCHAR(50) NOT NULL,
    Phone_number VARCHAR(20),
    Street VARCHAR(100),
    City VARCHAR(50),
    Zip VARCHAR(10),
    DOB DATE NOT NULL,
    Rank VARCHAR(30),
    Department VARCHAR(50),
    Admission_date DATE,
    Discharge_date DATE,
    Ward_name VARCHAR(50),
	FOREIGN KEY (Ward_name) REFERENCES Ward(Name) ON DELETE SET NULL,
    CONSTRAINT chk_discharge CHECK (Discharge_date IS NULL OR Discharge_date >= Admission_date)

);

-- Outbreak_case table
CREATE TABLE Outbreak_case (
    Case_id INTEGER PRIMARY KEY,
    Infection_type VARCHAR(50) NOT NULL,
    Detection_date DATE NOT NULL,
    Detection_time TIME NOT NULL,
    Status VARCHAR(20) NOT NULL,
    Ward_name VARCHAR(50),
    Lead_by_doctor_Id INTEGER NOT NULL,
    FOREIGN KEY (Ward_name) REFERENCES Ward(Name) ON DELETE SET NULL,
    FOREIGN KEY (Lead_by_doctor_Id) REFERENCES Person(Id) ON DELETE RESTRICT
);

-- Sample table 

CREATE TABLE Sample (
    Storage_id INTEGER NOT NULL,
    Case_id INTEGER NOT NULL,
    Description TEXT,
    Classification_tag VARCHAR(50),
    Collected_by_doctor_Id INTEGER,
    -- The fix: Both columns together make the row unique
    PRIMARY KEY (Case_id, Storage_id), 
    FOREIGN KEY (Case_id) REFERENCES Outbreak_case(Case_id) ON DELETE CASCADE,
    FOREIGN KEY (Collected_by_doctor_Id) REFERENCES Person(Id) ON DELETE SET NULL
);

-- Test table 
CREATE TABLE Test (
    Case_id INTEGER NOT NULL,
    Timestamp TIMESTAMP NOT NULL,
    Conducted_by_doctor_Id INTEGER NOT NULL,
    Target_patient_Id INTEGER NOT NULL,
    PRIMARY KEY (Case_id, Timestamp),
    FOREIGN KEY (Case_id) REFERENCES Outbreak_case(Case_id) ON DELETE CASCADE,
    FOREIGN KEY (Conducted_by_doctor_Id) REFERENCES Person(Id) ON DELETE RESTRICT,
    FOREIGN KEY (Target_patient_Id) REFERENCES Person(Id) ON DELETE RESTRICT
);

-- Contribute_in relationship 
CREATE TABLE Contribute_in (
    Doctor_Id INTEGER,
    Case_id INTEGER,
    Started_date DATE NOT NULL,
    Stopped_date DATE,
    PRIMARY KEY (Doctor_Id, Case_id),
    FOREIGN KEY (Doctor_Id) REFERENCES Person(Id) ON DELETE CASCADE,
    FOREIGN KEY (Case_id) REFERENCES Outbreak_case(Case_id) ON DELETE CASCADE,
    CONSTRAINT chk_stopped CHECK (Stopped_date IS NULL OR Stopped_date >= Started_date)
);

-- Involves relationship 
CREATE TABLE Involves (
    Patient_Id INTEGER,
    Case_id INTEGER,
    Source_state VARCHAR(20),
    PRIMARY KEY (Patient_Id, Case_id),
    FOREIGN KEY (Patient_Id) REFERENCES Person(Id) ON DELETE CASCADE,
    FOREIGN KEY (Case_id) REFERENCES Outbreak_case(Case_id) ON DELETE CASCADE
);

-- Involve relationship, table renamed as Sample_Patient
CREATE TABLE Sample_Patient (
    Case_id INTEGER NOT NULL,
    Storage_id INTEGER NOT NULL,
    Patient_Id INTEGER NOT NULL,
    PRIMARY KEY (Case_id, Storage_id, Patient_Id), 
    FOREIGN KEY (Case_id, Storage_id) REFERENCES Sample(Case_id, Storage_id) ON DELETE CASCADE,
    FOREIGN KEY (Patient_Id) REFERENCES Person(Id) ON DELETE CASCADE
);

DROP TABLE IF EXISTS staging_people;
DROP TABLE IF EXISTS staging_cases;
DROP TABLE IF EXISTS staging_samples;
DROP TABLE IF EXISTS staging_tests;
DROP TABLE IF EXISTS staging_works_on;
DROP TABLE IF EXISTS staging_involves;

-- Staging table for people.csv
CREATE TEMP TABLE staging_people (
    id INTEGER,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    phone_number TEXT,
    street VARCHAR(100),
    city VARCHAR(50),
    zip TEXT,
    role INTEGER,
    department VARCHAR(50),
    rank VARCHAR(30),
    date_of_birth TEXT,
    ward VARCHAR(50),
    admission_date TEXT,
    discharge_date TEXT
);

-- Staging table for cases.csv
CREATE TEMP TABLE staging_cases (
    id INTEGER,
    infection_type VARCHAR(50),
    detection_datetime TEXT,
    status VARCHAR(20),
    ward VARCHAR(50),
    lead_doctor_id INTEGER
);

-- Staging table for samples.csv
CREATE TEMP TABLE staging_samples (
    case_id INTEGER,
    storage_id INTEGER,
    description TEXT,
    tag VARCHAR(50),
    collected_by_doctor_id INTEGER
);

-- Staging table for tests.csv
CREATE TEMP TABLE staging_tests (
    case_id INTEGER,
    doctor_id INTEGER,
    patient_id INTEGER,
    ts TEXT
);

-- Staging table for works_on.csv
CREATE TEMP TABLE staging_works_on (
    doctor_id INTEGER,
    case_id INTEGER,
    start_date TEXT,
    end_date TEXT
);

-- Staging table for involves.csv
CREATE TEMP TABLE staging_involves (
    case_id INTEGER,
    patient_id INTEGER,
    source_status VARCHAR(20)
);
-- Staging table for sample_patient.csv
DROP TABLE IF EXISTS staging_sample_patient;
CREATE TEMP TABLE staging_sample_patient (
    case_id INTEGER,
    storage_id INTEGER,
    patient_id INTEGER
);
-- Loading data into staging tables 
COPY staging_people FROM 'C:/temp_data/people.csv' WITH (FORMAT csv, HEADER true);
COPY staging_cases FROM 'C:/temp_data/cases.csv' WITH (FORMAT csv, HEADER true);
COPY staging_samples FROM 'C:/temp_data/samples.csv' WITH (FORMAT csv, HEADER true);
COPY staging_tests FROM 'C:/temp_data/tests.csv' WITH (FORMAT csv, HEADER true);
COPY staging_works_on FROM 'C:/temp_data/works_on.csv' WITH (FORMAT csv, HEADER true);
COPY staging_involves FROM 'C:/temp_data/involves.csv' WITH (FORMAT csv, HEADER true);
COPY staging_sample_patient FROM 'C:/temp_data/sample_patient.csv' WITH (FORMAT csv, HEADER true); 



INSERT INTO Ward (Name)
SELECT DISTINCT ward 
FROM staging_people 
WHERE ward IS NOT NULL AND ward <> ''
UNION
SELECT DISTINCT ward 
FROM staging_cases 
WHERE ward IS NOT NULL AND ward <> ''
ON CONFLICT (Name) DO NOTHING; 

INSERT INTO Person (Id, First_name, Last_name, Phone_number, Street, City, Zip, DOB, Rank, Department, Admission_date, Discharge_date, Ward_name)
SELECT 
    id, 
    first_name, 
    last_name, 
    phone_number, 
    street, 
    city, 
    zip,
    
    COALESCE(NULLIF(date_of_birth, '')::DATE, '1900-01-01'), 
    rank, 
    department, 
    NULLIF(admission_date, '')::DATE, 
    NULLIF(discharge_date, '')::DATE, 
    ward
FROM staging_people;

INSERT INTO Outbreak_case (Case_id, Infection_type, Detection_date, Detection_time, Status, Ward_name, Lead_by_doctor_Id)
SELECT 
    id, 
    infection_type, 
    NULLIF(detection_datetime, '')::DATE, 
    NULLIF(detection_datetime, '')::TIME, 
    status, 
    NULLIF(ward, ''), 
    lead_doctor_id
FROM staging_cases;

-- Populate Contribute_in from works_on.csv
INSERT INTO Contribute_in (Doctor_Id, Case_id, Started_date, Stopped_date)
SELECT 
    doctor_id, 
    case_id, 
    NULLIF(start_date, '')::DATE, 
    NULLIF(end_date, '')::DATE
FROM staging_works_on;

-- Populate Involves from involves.csv
INSERT INTO Involves (Patient_Id, Case_id, Source_state)
SELECT 
    patient_id, 
    case_id, 
    source_status
FROM staging_involves;



-- Populate Sample table from samples.csv
INSERT INTO Sample (Storage_id, Case_id, Description, Classification_tag, Collected_by_doctor_Id)
SELECT 
    storage_id, 
    case_id, 
    description, 
    tag, 
    collected_by_doctor_id
FROM staging_samples;

-- Populate Sample_Patient 
INSERT INTO Sample_Patient (Case_id, Storage_id, Patient_Id)
SELECT case_id, storage_id, patient_id
FROM staging_sample_patient
ON CONFLICT DO NOTHING;

-- Populate Test table from tests.csv
INSERT INTO Test (Case_id, Timestamp, Conducted_by_doctor_Id, Target_patient_Id)
SELECT 
    case_id, 
    NULLIF(ts, '')::TIMESTAMP, 
    doctor_id, 
    patient_id
FROM staging_tests;

-- Testng our implementations
SELECT 
    c.Case_id, 
    c.Infection_type, 
    c.Status, 
    w.Name AS Ward_Name, 
    p.First_name || ' ' || p.Last_name AS Lead_Doctor
FROM Outbreak_case c
JOIN Ward w ON c.Ward_name = w.Name
JOIN Person p ON c.Lead_by_doctor_Id = p.Id
LIMIT 10;
