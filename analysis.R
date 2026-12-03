# ===========================
# DS 6335 FINAL PROJECT
# analysis.R
# ===========================

# Load packages
library(DBI)
library(duckdb)

# Connect to database
con <- dbConnect(
  duckdb(),
  "DS6335_clinic_project.duckdb"
)

# ===========================
# TASK A. 
# ===========================

cat("\n--- TABLE NAMES ---\n")

print(dbListTables(con))

cat("\n--- ROW COUNTS ---\n")

query_a <- "
SELECT 'patients' AS table_name, COUNT(*) AS total_rows
FROM patients
UNION ALL
SELECT 'clinics', COUNT(*) FROM clinics
UNION ALL
SELECT 'appointments', COUNT(*) FROM appointments
"

result_a <- dbGetQuery(con, query_a)
print(result_a)

# ============================
# TASK B. 
# ============================

cat("\n--- APPOINTMENTS BY STATUS ---\n")

query_b <- "
SELECT
    status,
    COUNT(*) AS appointment_count
FROM appointments
GROUP BY status
ORDER BY appointment_count DESC
"

result_b <- dbGetQuery(con, query_b)
print(result_b)

# ==============================
# TASK C.
# ==============================

cat("\n--- MISSED APPOINTMENT RATE BY CLINIC ---\n")

query_c <- "
SELECT c.clinic_name, COUNT(*) AS eligible_appointments,
  SUM(CASE WHEN a.status = 'Missed' THEN 1 ELSE 0 END)
  AS number_missed,
  ROUND(
      SUM(CASE WHEN a.status = 'Missed' THEN 1.0 ELSE 0 END)
      / NULLIF(COUNT(*), 0), 
      3
  ) AS missed_rate
FROM appointments a
INNER JOIN patients p
  ON a.patient_id = p.patient_id
INNER JOIN clinics c
  ON a.clinic_id = c.clinic_id
WHERE a.status IN ('Completed', 'Missed')
GROUP BY c.clinic_name
ORDER BY missed_rate DESC
"

result_c <- dbGetQuery(con, query_c)
print(result_c)

# ===============================
# TASK D.
# ===============================


cat("\n--- PATIENTS WITHOUT APPOINTMENTS ---\n")

query_d <- "
SELECT
    p.patient_id
FROM patients p
LEFT JOIN appointments a
    ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL
ORDER BY p.patient_id
"

result_d <- dbGetQuery(con, query_d)

cat("\nPatients with zero appointment records:\n")
print(result_d)

cat("\nTotal patients without appointments:\n")
print(nrow(result_d))

# Explanation:
# INNER JOIN would not identify them because 
# it removes patients that have no matching appointments.
# LEFT JOIN keeps every patient, even if they have no matching appointments. 

# ==============================
# TASK E.
# ==============================

cat("\n--- CLINICS WITHOUT APPOINTMENTS ---\n")

query_e <- "
SELECT
    c.clinic_id,
    c.clinic_name
FROM clinics c
ANTI JOIN appointments a
    ON c.clinic_id = a.clinic_id
ORDER BY c.clinic_id
"

result_e <- dbGetQuery(con, query_e)
print(result_e)

# Explanation:
# The same result can be obtained by swapping inputs to a RIGHT JOIN that
# retains all clinics, even the ones without appointments.
# The NULL condition identifies the clinics with no matching appointments 

# ==============================
# TASK F.
# ==============================

cat("\n--- GROUP BY AND HAVING - VISIT TYPES ---\n")

query_f <- "
SELECT
    visit_type,
    COUNT(*) AS group_size,
    SUM(CASE WHEN status = 'Missed' THEN 1 ELSE 0 END)
        AS number_missed,
    ROUND(
        SUM(CASE WHEN status = 'Missed' THEN 1.0 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        3
    ) AS missed_rate
FROM appointments
WHERE status IN ('Completed', 'Missed')
GROUP BY visit_type
HAVING COUNT(*) >= 100
ORDER BY missed_rate DESC
"

result_f <- dbGetQuery(con, query_f)
print(result_f)

# ==============================
# TASK G.
# ==============================

cat("\n--- FULL OUTER JOIN ---\n")

query_g <- "
SELECT
    c.clinic_id,
    c.clinic_name,
    a.appointment_id
FROM clinics c
FULL OUTER JOIN appointments a
    ON c.clinic_id = a.clinic_id
"

result_g <- dbGetQuery(con, query_g)

cat("\nTotal rows in FULL OUTER JOIN:\n")
print(nrow(result_g))

cat("\nClinics without appointments:\n")

query_g_unmatched <- "
SELECT
    c.clinic_id,
    c.clinic_name
FROM clinics c
FULL OUTER JOIN appointments a
    ON c.clinic_id = a.clinic_id
WHERE a.appointment_id IS NULL
ORDER BY c.clinic_id
"

result_g_unmatched <- dbGetQuery(con, query_g_unmatched)
print(result_g_unmatched)

# Explanation:
# FULL JOIN retains unmatched clinics because 
# it retains all rows from both tables, including unmatched records.

# ==============================
# TASK H.
# ==============================

cat("\n--- CROSS JOIN ---\n")

query_h <- "
SELECT
    c.clinic_id,
    c.clinic_name,
    v.visit_type
FROM clinics c
CROSS JOIN (
    SELECT DISTINCT visit_type
    FROM appointments
) v
ORDER BY c.clinic_id, v.visit_type
"

result_h <- dbGetQuery(con, query_h)
print(result_h)

cat("\nExpected number of rows: 6 clinics x 3 visit types = 18\n")
cat("Actual number of rows:", nrow(result_h), "\n")

# ==========================================
# JOIN CARDINALITY VALIDATION
# ==========================================

cat("\n--- JOIN CARDINALITY VALIDATION ---\n")

query_validation <- "
SELECT
    COUNT(*) AS eligible_appointments,
    COUNT(DISTINCT a.appointment_id) AS distinct_appointment_ids,
    COUNT(DISTINCT p.patient_id) AS matched_patients,
    COUNT(DISTINCT c.clinic_id) AS matched_clinics
FROM appointments a
INNER JOIN patients p
    ON a.patient_id = p.patient_id
INNER JOIN clinics c
    ON a.clinic_id = c.clinic_id
WHERE a.status IN ('Completed', 'Missed')
"

result_validation <- dbGetQuery(con, query_validation)
print(result_validation)

# ==========================================
# SECTION C
# ==========================================

cat("\n--- CREATE ACTION_LOG ---\n")

dbExecute(con, "
DROP TABLE IF EXISTS action_log
")

dbExecute(con, "
CREATE TABLE IF NOT EXISTS action_log (
    log_id INTEGER,
    note VARCHAR DEFAULT 'Pending',
    priority INTEGER DEFAULT 1
)
")

# INSERT: Two initial rows
cat("\n--- INSERT RECORDS ---\n")

dbExecute(con, "
INSERT INTO action_log (log_id, note, priority)
VALUES
    (1, 'Review missed appointments', 2),
    (2, 'Contact clinic director', 3)
")

# INSERT: One row using both defaults
dbExecute(con, "
INSERT INTO action_log (log_id)
VALUES (3)
")

# Save INSERT snapshot
action_log_after_insert <- dbReadTable(con, "action_log")
print(action_log_after_insert)


# UPDATE
cat("\n--- UPDATE RECORD ---\n")

dbExecute(con, "
UPDATE action_log
SET note = 'Analysis completed',
    priority = 1
WHERE log_id = 1
")

# Save UPDATE snapshot
action_log_after_update <- dbReadTable(con, "action_log")
print(action_log_after_update)


# DELETE
cat("\n--- DELETE RECORD ---\n")

dbExecute(con, "
DELETE FROM action_log
WHERE log_id = 2
")

# Save DELETE snapshot
action_log_after_delete <- dbReadTable(con, "action_log")
print(action_log_after_delete)


# ALTER TABLE: ADD COLUMN
cat("\n--- ADD COLUMN ---\n")

dbExecute(con, "
ALTER TABLE action_log
ADD COLUMN category VARCHAR
")

print(dbReadTable(con, "action_log"))


# ALTER TABLE: RENAME COLUMN
cat("\n--- RENAME COLUMN ---\n")

dbExecute(con, "
ALTER TABLE action_log
RENAME COLUMN category TO task_category
")

print(dbReadTable(con, "action_log"))


# ALTER TABLE: DROP COLUMN
cat("\n--- DROP COLUMN ---\n")

dbExecute(con, "
ALTER TABLE action_log
DROP COLUMN task_category
")

print(dbReadTable(con, "action_log"))


# DROP TABLE
cat("\n--- DROP ACTION_LOG TABLE ---\n")

dbExecute(con, "
DROP TABLE IF EXISTS action_log
")

cat("\n--- VERIFY TABLE DELETION ---\n")

print(dbListTables(con))

if (!"action_log" %in% dbListTables(con)) {
  cat("\nSUCCESS: action_log table was successfully dropped.\n")
} else {
  cat("\nERROR: action_log table still exists.\n")
}


# ==========================================
# SAVE RESULTS FOR R MARKDOWN
# ==========================================

sql_results <- list(
  result_a = result_a,
  result_b = result_b,
  result_c = result_c,
  result_d = result_d,
  result_e = result_e,
  result_f = result_f,
  result_g = result_g,
  result_g_unmatched = result_g_unmatched,
  result_h = result_h,
  result_validation = result_validation,
  
  action_log_after_insert = action_log_after_insert,
  action_log_after_update = action_log_after_update,
  action_log_after_delete = action_log_after_delete
)

# Close connection
dbDisconnect(con, shutdown = TRUE)

cat("\nSQL analysis completed successfully.\n")





