# Hospital Outbreak Database System

A relational database system designed to manage **hospital infection outbreak cases**, including patients, doctors, laboratory tests, samples, and their relationships.

This project demonstrates the full database design process:
- EER modeling
- Relational schema design
- SQL implementation
- Data loading
- Analytical queries

---

# Project Structure

```
.
├── sql/
│   ├── db_creation.sql    # Database schema creation and data loading
│   └── queries.sql        # Analytical SQL queries
├── EER_design.pdf         # EER diagram and design explanation
├── relational_scheme.pdf  # Relational schema representation
```

---

# System Overview

The database models the workflow of **infection outbreak investigations inside a hospital**.

It tracks:

- Doctors investigating outbreak cases
- Patients involved in infections
- Medical tests performed on patients
- Laboratory samples collected
- Hospital wards where outbreaks occur

The system enables monitoring outbreak spread and analyzing investigation activities.

---

# Database Design

## EER Model

The system was first modeled using an **Enhanced Entity-Relationship (EER) model**.

Main entities include:

- **Person** (superclass)
- **Doctor** (subclass of Person)
- **Patient** (subclass of Person)
- **Outbreak Case**
- **Ward**
- **Test**
- **Sample**

### Key Relationships

- Doctor **leads** outbreak cases
- Doctors **contribute to investigations**
- Patients are **involved in cases**
- Doctors **conduct tests**
- Doctors **collect samples**
- Cases **occur in hospital wards**

### Design Characteristics

- **Total disjoint specialization** between Doctor and Patient
- **Weak entities** for Test and Sample
- **Composite attributes** such as Address (Street, City, ZIP)
- **Derived attributes** such as case counters

---

# Relational Schema

The EER model is transformed into the following relational tables:

| Table | Description |
|------|-------------|
| Person | Stores personal information |
| Ward | Represents hospital wards |
| Outbreak_case | Infection outbreak events |
| Sample | Laboratory samples collected |
| Test | Tests conducted for cases |
| Contribute_in | Doctors contributing to cases |
| Involves | Patients involved in cases |
| Sample_Patient | Links samples to patients |

The schema enforces **primary keys, foreign keys, and integrity constraints**.

---

# Database Implementation

The system is implemented in **PostgreSQL** using SQL scripts.

Key implementation features:

- Table creation
- Referential integrity via foreign keys
- Constraints for data validation
- Cascading updates and deletes


# Data Loading

To import CSV datasets, the system uses **staging tables**.

Staging tables allow preprocessing and cleaning before inserting data into the final relational schema.

Example staging tables:

- staging_people
- staging_cases
- staging_samples
- staging_tests
- staging_works_on
- staging_involves

# Queries

The project includes multiple analytical queries.

# Learning Outcomes

This project demonstrates:

- Designing an **EER model**
- Converting EER to **relational schema**
- Implementing a **normalized relational database**
- Writing **complex SQL analytical queries**
- Managing **data loading pipelines**

---

# Authors
 Nawal Salama,
 Rutendo Courtney Makoni
