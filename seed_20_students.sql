-- =====================================================================
-- WMSU Student Registration: 20 sample people (seed data)
--   * Every person has a student portal account.
--     Username = first name in lowercase, no spaces   (Go Ming Su -> goming)
--     Password = that username + 123                  (goming123)
--     Email    = that username + @gmail.com           (goming@gmail.com)
--   * 4 have only an account (not registered yet); 16 have an application:
--     2 Draft, 3 Submitted, 3 Under Review, 2 Requires Correction,
--     1 Rejected, 5 Approved (enrolled, listed under Students).
--   * Also adds guardians, previous schools, documents, status history,
--     notifications and audit-log lines, dated 15 Nov - 13 Dec 2026.
--
-- Run it ONCE, as a file (not pasted: as a file, any error stops it and nothing is saved).
--   From WSL, in this folder (asks for the dbadmin password in db_config.php):
--     mysql -h <Kali IP> -u dbadmin -p student_registration < seed_20_students.sql
--   Or on the Kali VM itself, after copying the file there:
--     sudo mysql student_registration < seed_20_students.sql
-- Then, for the sample files behind "View" / "Download", in WSL in this folder:
--     sed 's/\r$//' seed_20_students_files.sh | bash
-- It stops with "Duplicate entry" if one of these usernames or emails is
-- already taken (for example, if it was already run). Undo it with
-- seed_20_students_remove.sql.
-- Needs schema.sql and migrations/002 applied first.
-- =====================================================================

USE student_registration;
SET NAMES utf8mb4;
START TRANSACTION;

-- The staff member shown as reviewer: the first active admin or registrar.
SET @staff = (SELECT id FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1 ORDER BY id LIMIT 1);

-- Student numbers continue the app's own YYYY-NNNNN sequence.
INSERT IGNORE INTO student_number_seq (year, last_no) VALUES (2026, 0);
SET @seq = GREATEST(
    (SELECT last_no FROM student_number_seq WHERE year = 2026),
    COALESCE((SELECT MAX(CAST(SUBSTRING(student_no, 6) AS UNSIGNED)) FROM students WHERE student_no REGEXP '^2026-[0-9]{5}$'), 0)
);


--  1. Niethan Gula  (Approved)  login: niethan / niethan123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('niethan', 'Niethan Gula', 'niethan@gmail.com', '$2y$10$o02OkT7c.yMo49hHjAo9IejJkYd54o4PfFIrpfxus6nE9n5rZNdwm', 'student', 1, '2026-11-15 08:00:00', '2026-11-15 08:00:00');
SET @u_niethan = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_niethan, 'Created student portal account ''niethan''', '2026-11-15 08:00:00');
SET @seq = @seq + 1;
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (CONCAT('2026-', LPAD(@seq, 5, '0')), 'Niethan Gula', 'niethan@gmail.com', 'BS Computer Science', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 1, 'Active', 'Main - Baliwasan', '2026-2027', '1st Semester', '2026-11-22 11:00:00');
SET @s_niethan = LAST_INSERT_ID();
UPDATE users SET student_id = @s_niethan WHERE id = @u_niethan;
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-29A217', @u_niethan, 'New', NULL, 'Niethan Gula', '2006-03-14', 'Male', '09214808011', 'niethan@gmail.com', 'Tetuan, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 1, '2026-11-16 10:00:00', 'Approved', 'All documents verified. Welcome to WMSU!', 'Checked against PSA records.', '2026-11-16 10:00:00', @staff, '2026-11-22 11:00:00', NULL, NULL, @s_niethan, '2026-11-22 11:00:00', '1d5253501663ae65', '2026-11-15 09:30:00', '2026-11-22 11:00:00');
SET @a_niethan = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_niethan, 'Rosalinda Gula', 'Mother', '09404639592', 'Tetuan, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_niethan, 'Zamboanga City High School', 'Grade 12', 'STEM', '2026', 86.91);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_niethan, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_niethan, 'form138_niethan.pdf', 'c384bb16a5b250ab88c7972b888cd5f3.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 10:00:00', '2026-11-15 09:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_niethan.pdf for application #', @a_niethan), '2026-11-15 09:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_niethan.pdf'' for WMSU-2026-29A217', '2026-11-19 10:00:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_niethan, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_niethan, 'psa_birth_certificate_niethan.pdf', 'ed7199c558ece898bcd3ab8d55760577.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 11:00:00', '2026-11-15 09:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_niethan.pdf for application #', @a_niethan), '2026-11-15 09:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_niethan.pdf'' for WMSU-2026-29A217', '2026-11-19 11:00:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_niethan, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_niethan, 'good_moral_niethan.pdf', '6f7665dfa886e1f0d330f24bbb42eaaf.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 12:00:00', '2026-11-15 09:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_niethan.pdf for application #', @a_niethan), '2026-11-15 09:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_niethan.pdf'' for WMSU-2026-29A217', '2026-11-19 12:00:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_niethan, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_niethan, '2x2_photo_niethan.png', 'c15dc57374bd290b22424858db15e826.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-19 13:00:00', '2026-11-15 09:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_niethan.png for application #', @a_niethan), '2026-11-15 09:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_niethan.png'' for WMSU-2026-29A217', '2026-11-19 13:00:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_niethan, NULL, 'Submitted', @u_niethan, 'Application submitted by student.', '2026-11-16 10:00:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_niethan, @a_niethan, 'Application Submitted', 'Your registration application (WMSU-2026-29A217) has been submitted for review.', 1, '2026-11-16 10:00:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_niethan, 'New Application Submitted', 'Niethan Gula submitted application WMSU-2026-29A217 (New).', 1, '2026-11-16 10:00:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_niethan, 'SUBMIT_APPLICATION', 'application', @a_niethan, 'Submitted WMSU-2026-29A217', '2026-11-16 10:00:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_niethan, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-18 09:00:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_niethan, @a_niethan, 'Application Under Review', 'Your application (WMSU-2026-29A217) is now Under Review.', 1, '2026-11-18 09:00:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_niethan, 'Updated WMSU-2026-29A217 from Submitted to Under Review', '2026-11-18 09:00:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_niethan, 'Under Review', 'Approved', @staff, 'All documents verified. Welcome to WMSU!', '2026-11-22 11:00:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_niethan, @a_niethan, 'Application Approved', 'Your application (WMSU-2026-29A217) is now Approved. Open Application Tracking to view full registrar remarks.', 0, '2026-11-22 11:00:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'APPROVE_APPLICATION', 'application', @a_niethan, 'Updated WMSU-2026-29A217 from Under Review to Approved', '2026-11-22 11:00:00');

--  2. Pao Garcing  (Approved)  login: pao / pao123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('pao', 'Pao Garcing', 'pao@gmail.com', '$2y$10$0tFCH93lJu.kbXAKLizkc.N9PSutkd7PpS.l/zTSM7kXXGU.wCWIi', 'student', 1, '2026-11-15 09:07:00', '2026-11-15 09:07:00');
SET @u_pao = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_pao, 'Created student portal account ''pao''', '2026-11-15 09:07:00');
SET @seq = @seq + 1;
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (CONCAT('2026-', LPAD(@seq, 5, '0')), 'Pao Garcing', 'pao@gmail.com', 'BS Information Technology', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 1, 'Active', 'Main - Baliwasan', '2026-2027', '1st Semester', '2026-11-22 11:13:00');
SET @s_pao = LAST_INSERT_ID();
UPDATE users SET student_id = @s_pao WHERE id = @u_pao;
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-3DBFAF', @u_pao, 'New', NULL, 'Pao Garcing', '2006-07-02', 'Male', '09300143985', 'pao@gmail.com', 'Putik, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 1, '2026-11-16 10:11:00', 'Approved', 'All documents verified. Welcome to WMSU!', 'Checked against PSA records.', '2026-11-16 10:11:00', @staff, '2026-11-22 11:13:00', NULL, NULL, @s_pao, '2026-11-22 11:13:00', '94de828ee4b73a26', '2026-11-15 10:30:00', '2026-11-22 11:13:00');
SET @a_pao = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_pao, 'Eduardo Garcing', 'Father', '09613414917', 'Putik, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_pao, 'Ateneo de Zamboanga University SHS', 'Grade 12', 'STEM', '2026', 93.12);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_pao, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_pao, 'form138_pao.pdf', '8b896137ab20cf874e7b051201860906.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 10:13:00', '2026-11-15 10:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_pao.pdf for application #', @a_pao), '2026-11-15 10:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_pao.pdf'' for WMSU-2026-3DBFAF', '2026-11-19 10:13:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_pao, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_pao, 'psa_birth_certificate_pao.pdf', '907be9034ebf232fc476e1cf56a53fc5.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 11:13:00', '2026-11-15 10:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_pao.pdf for application #', @a_pao), '2026-11-15 10:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_pao.pdf'' for WMSU-2026-3DBFAF', '2026-11-19 11:13:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_pao, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_pao, 'good_moral_pao.pdf', 'ec0be8f213157150dec20ed6a92399c5.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-19 12:13:00', '2026-11-15 10:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_pao.pdf for application #', @a_pao), '2026-11-15 10:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_pao.pdf'' for WMSU-2026-3DBFAF', '2026-11-19 12:13:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_pao, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_pao, '2x2_photo_pao.png', '89f7077216f2bce4be73b919eab507b4.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-19 13:13:00', '2026-11-15 10:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_pao.png for application #', @a_pao), '2026-11-15 10:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_pao.png'' for WMSU-2026-3DBFAF', '2026-11-19 13:13:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_pao, NULL, 'Submitted', @u_pao, 'Application submitted by student.', '2026-11-16 10:11:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_pao, @a_pao, 'Application Submitted', 'Your registration application (WMSU-2026-3DBFAF) has been submitted for review.', 1, '2026-11-16 10:11:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_pao, 'New Application Submitted', 'Pao Garcing submitted application WMSU-2026-3DBFAF (New).', 1, '2026-11-16 10:11:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_pao, 'SUBMIT_APPLICATION', 'application', @a_pao, 'Submitted WMSU-2026-3DBFAF', '2026-11-16 10:11:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_pao, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-18 09:13:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_pao, @a_pao, 'Application Under Review', 'Your application (WMSU-2026-3DBFAF) is now Under Review.', 1, '2026-11-18 09:13:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_pao, 'Updated WMSU-2026-3DBFAF from Submitted to Under Review', '2026-11-18 09:13:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_pao, 'Under Review', 'Approved', @staff, 'All documents verified. Welcome to WMSU!', '2026-11-22 11:13:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_pao, @a_pao, 'Application Approved', 'Your application (WMSU-2026-3DBFAF) is now Approved. Open Application Tracking to view full registrar remarks.', 0, '2026-11-22 11:13:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'APPROVE_APPLICATION', 'application', @a_pao, 'Updated WMSU-2026-3DBFAF from Under Review to Approved', '2026-11-22 11:13:00');

--  3. Aljon Reyna  (Under Review)  login: aljon / aljon123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('aljon', 'Aljon Reyna', 'aljon@gmail.com', '$2y$10$R.J5pe72NG1EI0lrMGiO9OTAIB7uzLIRDH51uejv.TFPvfL4YjlM6', 'student', 1, '2026-11-16 10:14:00', '2026-11-16 10:14:00');
SET @u_aljon = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_aljon, 'Created student portal account ''aljon''', '2026-11-16 10:14:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-5DB083', @u_aljon, 'New', NULL, 'Aljon Reyna', '2006-11-23', 'Male', '09529129171', 'aljon@gmail.com', 'Guiwan, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCE' LIMIT 1), 1, '2026-11-17 10:22:00', 'Under Review', NULL, NULL, '2026-11-17 10:22:00', @staff, '2026-11-19 09:26:00', @staff, '2026-11-19 09:26:00', NULL, NULL, NULL, '2026-11-16 11:30:00', '2026-11-19 09:26:00');
SET @a_aljon = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_aljon, 'Marites Reyna', 'Mother', '09651694528', 'Guiwan, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_aljon, 'Zamboanga National High School West', 'Grade 12', 'STEM', '2026', 86.53);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_aljon, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_aljon, 'form138_aljon.pdf', '70d12c9d4e54f325da3ecf1b69fc3a46.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-20 10:26:00', '2026-11-16 11:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_aljon.pdf for application #', @a_aljon), '2026-11-16 11:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_aljon.pdf'' for WMSU-2026-5DB083', '2026-11-20 10:26:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_aljon, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_aljon, 'psa_birth_certificate_aljon.pdf', '852095b266bafa60d1658ea7fa867062.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-20 11:26:00', '2026-11-16 11:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_aljon.pdf for application #', @a_aljon), '2026-11-16 11:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_aljon.pdf'' for WMSU-2026-5DB083', '2026-11-20 11:26:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_aljon, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_aljon, 'good_moral_aljon.pdf', 'd2b058095308ee2f5a17b4a9b0b2d57e.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-20 12:26:00', '2026-11-16 11:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_aljon.pdf for application #', @a_aljon), '2026-11-16 11:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_aljon.pdf'' for WMSU-2026-5DB083', '2026-11-20 12:26:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_aljon, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_aljon, '2x2_photo_aljon.png', 'e536d5e80863e6557c0d8276e8dab1d4.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-16 11:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_aljon.png for application #', @a_aljon), '2026-11-16 11:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_aljon, NULL, 'Submitted', @u_aljon, 'Application submitted by student.', '2026-11-17 10:22:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_aljon, @a_aljon, 'Application Submitted', 'Your registration application (WMSU-2026-5DB083) has been submitted for review.', 1, '2026-11-17 10:22:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_aljon, 'New Application Submitted', 'Aljon Reyna submitted application WMSU-2026-5DB083 (New).', 1, '2026-11-17 10:22:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_aljon, 'SUBMIT_APPLICATION', 'application', @a_aljon, 'Submitted WMSU-2026-5DB083', '2026-11-17 10:22:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_aljon, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-19 09:26:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_aljon, @a_aljon, 'Application Under Review', 'Your application (WMSU-2026-5DB083) is now Under Review.', 0, '2026-11-19 09:26:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'CLAIM_APPLICATION', 'application', @a_aljon, 'Claimed WMSU-2026-5DB083', '2026-11-19 09:26:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_aljon, 'Updated WMSU-2026-5DB083 from Submitted to Under Review', '2026-11-19 09:26:00');

--  4. Al Salian  (Submitted)  login: al / al123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('al', 'Al Salian', 'al@gmail.com', '$2y$10$mUTbMgvTx.ppfAFjWngnyO/THSZlzA9jbIEQ1dB9B0KCZA3fRboTu', 'student', 1, '2026-11-16 11:21:00', '2026-11-16 11:21:00');
SET @u_al = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_al, 'Created student portal account ''al''', '2026-11-16 11:21:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-F8FFD6', @u_al, 'New', NULL, 'Al Salian', '2007-01-09', 'Male', '09621703695', 'al@gmail.com', 'San Ramon, Zamboanga City', '2026-2027', '1st Semester', 'San Ramon', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 1, '2026-11-17 10:33:00', 'Submitted', NULL, NULL, '2026-11-17 10:33:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-16 12:30:00', '2026-11-17 10:33:00');
SET @a_al = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_al, 'Abdulla Salian', 'Father', '09911157350', 'San Ramon, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_al, 'Don Pablo Lorenzo Memorial High School', 'Grade 12', 'STEM', '2026', 92.61);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_al, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_al, 'form138_al.pdf', 'ab5a9c330cc22666f2d2c96e5a2256fb.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-16 12:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_al.pdf for application #', @a_al), '2026-11-16 12:35:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_al, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_al, 'psa_birth_certificate_al.pdf', 'baf9044958cc4ea97db15e1790871d8f.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-16 12:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_al.pdf for application #', @a_al), '2026-11-16 12:38:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_al, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_al, 'good_moral_al.pdf', '62a70a81837c33fa2795c4e2c2247384.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-16 12:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_al.pdf for application #', @a_al), '2026-11-16 12:41:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_al, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_al, '2x2_photo_al.png', 'e7f80b2dcc5ca477babc3d9b9a06269b.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-16 12:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_al.png for application #', @a_al), '2026-11-16 12:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_al, NULL, 'Submitted', @u_al, 'Application submitted by student.', '2026-11-17 10:33:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_al, @a_al, 'Application Submitted', 'Your registration application (WMSU-2026-F8FFD6) has been submitted for review.', 0, '2026-11-17 10:33:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_al, 'New Application Submitted', 'Al Salian submitted application WMSU-2026-F8FFD6 (New).', 0, '2026-11-17 10:33:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_al, 'SUBMIT_APPLICATION', 'application', @a_al, 'Submitted WMSU-2026-F8FFD6', '2026-11-17 10:33:00');

--  5. Sheikh Casiraya  (Requires Correction)  login: sheikh / sheikh123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('sheikh', 'Sheikh Casiraya', 'sheikh@gmail.com', '$2y$10$6I/1sH8FhxO/dOCtVtUpu.P/W.RUaCNOYq3mj5n.GJqYB.4WGkAt2', 'student', 1, '2026-11-17 12:28:00', '2026-11-17 12:28:00');
SET @u_sheikh = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_sheikh, 'Created student portal account ''sheikh''', '2026-11-17 12:28:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-6E2BF7', @u_sheikh, 'New', NULL, 'Sheikh Casiraya', '2006-05-30', 'Male', '09847341184', 'sheikh@gmail.com', 'Sta. Maria, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSN' LIMIT 1), 1, '2026-11-18 10:44:00', 'Requires Correction', 'Your Good Moral certificate is not signed. Please upload a signed copy.', 'Follow up by phone if no reply in 5 days.', '2026-11-18 10:44:00', @staff, '2026-11-22 14:52:00', NULL, NULL, NULL, NULL, NULL, '2026-11-17 13:30:00', '2026-11-22 14:52:00');
SET @a_sheikh = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_sheikh, 'Nurhaida Casiraya', 'Mother', '09516542388', 'Sta. Maria, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_sheikh, 'Southern City Colleges SHS', 'Grade 12', 'STEM', '2026', 91.83);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_sheikh, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_sheikh, 'form138_sheikh.pdf', '8bccd731699851acbdf25d942171d6ce.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-21 10:52:00', '2026-11-17 13:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_sheikh.pdf for application #', @a_sheikh), '2026-11-17 13:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_sheikh.pdf'' for WMSU-2026-6E2BF7', '2026-11-21 10:52:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_sheikh, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_sheikh, 'psa_birth_certificate_sheikh.pdf', 'ec10412fa2e4389d77a1ee4e1c45d519.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-21 11:52:00', '2026-11-17 13:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_sheikh.pdf for application #', @a_sheikh), '2026-11-17 13:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_sheikh.pdf'' for WMSU-2026-6E2BF7', '2026-11-21 11:52:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_sheikh, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_sheikh, 'good_moral_sheikh.pdf', '216d84b5e677e0c296dd5aad9d95e46b.pdf', 'application/pdf', 648, 'Rejected', 'Not signed / incomplete. Please upload a clear, complete copy.', @staff, '2026-11-21 12:52:00', '2026-11-17 13:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_sheikh.pdf for application #', @a_sheikh), '2026-11-17 13:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REJECT_DOCUMENT', 'document', @d, 'Rejected document ''good_moral_sheikh.pdf'' for WMSU-2026-6E2BF7', '2026-11-21 12:52:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_sheikh, @a_sheikh, 'Document Requires Replacement', 'Document ''good_moral_sheikh.pdf'' was rejected. Check Requirements for remarks.', 0, '2026-11-21 12:52:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_sheikh, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_sheikh, '2x2_photo_sheikh.png', 'a900e742fce0c55c4039f93c29f2fac3.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-21 13:52:00', '2026-11-17 13:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_sheikh.png for application #', @a_sheikh), '2026-11-17 13:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_sheikh.png'' for WMSU-2026-6E2BF7', '2026-11-21 13:52:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_sheikh, NULL, 'Submitted', @u_sheikh, 'Application submitted by student.', '2026-11-18 10:44:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_sheikh, @a_sheikh, 'Application Submitted', 'Your registration application (WMSU-2026-6E2BF7) has been submitted for review.', 1, '2026-11-18 10:44:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_sheikh, 'New Application Submitted', 'Sheikh Casiraya submitted application WMSU-2026-6E2BF7 (New).', 1, '2026-11-18 10:44:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_sheikh, 'SUBMIT_APPLICATION', 'application', @a_sheikh, 'Submitted WMSU-2026-6E2BF7', '2026-11-18 10:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_sheikh, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-20 09:52:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_sheikh, @a_sheikh, 'Application Under Review', 'Your application (WMSU-2026-6E2BF7) is now Under Review.', 1, '2026-11-20 09:52:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_sheikh, 'Updated WMSU-2026-6E2BF7 from Submitted to Under Review', '2026-11-20 09:52:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_sheikh, 'Under Review', 'Requires Correction', @staff, 'Your Good Moral certificate is not signed. Please upload a signed copy.', '2026-11-22 14:52:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_sheikh, @a_sheikh, 'Application Requires Correction', 'Your application (WMSU-2026-6E2BF7) is now Requires Correction. Open Application Tracking to view full registrar remarks.', 0, '2026-11-22 14:52:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_sheikh, 'Updated WMSU-2026-6E2BF7 from Under Review to Requires Correction', '2026-11-22 14:52:00');

--  6. Kevin Bautista  (Draft)  login: kevin / kevin123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('kevin', 'Kevin Bautista', 'kevin@gmail.com', '$2y$10$iGxgEOeGvhXFnaaNedy/xOrgPqppw3ppJ4hTLJgxx/iPw3K.8I2AO', 'student', 1, '2026-11-18 13:35:00', '2026-11-18 13:35:00');
SET @u_kevin = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kevin, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_kevin, 'Created student portal account ''kevin''', '2026-11-18 13:35:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-854B77', @u_kevin, 'New', NULL, 'Kevin Bautista', '2007-04-18', 'Male', '09262133778', 'kevin@gmail.com', 'Tumaga, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 1, '2026-11-18 14:30:00', 'Draft', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-18 14:30:00', '2026-11-18 14:30:00');
SET @a_kevin = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_kevin, 'Ramon Bautista', 'Father', '09689937816', 'Tumaga, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_kevin, 'Pilar College SHS', 'Grade 12', 'STEM', '2026', 88.28);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kevin, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_kevin, 'form138_kevin.pdf', 'd91fcf8f59e939abdbfa43924fb1620d.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-18 14:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kevin, 'SAVE_APPLICATION_DRAFT', 'application', @a_kevin, 'Saved draft WMSU-2026-854B77', '2026-11-18 14:30:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kevin, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_kevin.pdf for application #', @a_kevin), '2026-11-18 14:35:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kevin, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_kevin, 'psa_birth_certificate_kevin.pdf', 'faef22ec4803ca59d58bb79ca05d0ec3.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-18 14:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kevin, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_kevin.pdf for application #', @a_kevin), '2026-11-18 14:38:00');

--  7. Go Ming Su  (Approved)  login: goming / goming123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('goming', 'Go Ming Su', 'goming@gmail.com', '$2y$10$M3oljiNp/1a4XczqDehg8ehw.4gfmaC645XZen/7gmOhqnObCXeFm', 'student', 1, '2026-11-18 14:42:00', '2026-11-18 14:42:00');
SET @u_goming = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_goming, 'Created student portal account ''goming''', '2026-11-18 14:42:00');
SET @seq = @seq + 1;
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (CONCAT('2026-', LPAD(@seq, 5, '0')), 'Go Ming Su', 'goming@gmail.com', 'BS Computer Science', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 1, 'Active', 'Main - Baliwasan', '2026-2027', '1st Semester', '2026-11-25 11:18:00');
SET @s_goming = LAST_INSERT_ID();
UPDATE users SET student_id = @s_goming WHERE id = @u_goming;
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-1B0C9C', @u_goming, 'New', NULL, 'Go Ming Su', '2006-09-12', 'Male', '09043718377', 'goming@gmail.com', 'Sta. Barbara, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 1, '2026-11-19 10:06:00', 'Approved', 'All documents verified. Welcome to WMSU!', 'Checked against PSA records.', '2026-11-19 10:06:00', @staff, '2026-11-25 11:18:00', NULL, NULL, @s_goming, '2026-11-25 11:18:00', '9d17828faa7a2b75', '2026-11-18 15:30:00', '2026-11-25 11:18:00');
SET @a_goming = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_goming, 'Lily Su', 'Mother', '09590159289', 'Sta. Barbara, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_goming, 'Zamboanga Chong Hua High School', 'Grade 12', 'STEM', '2026', 91.29);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_goming, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_goming, 'form138_goming.pdf', '3517aa9ad29213be169695e761e5eb5c.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-22 10:18:00', '2026-11-18 15:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_goming.pdf for application #', @a_goming), '2026-11-18 15:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_goming.pdf'' for WMSU-2026-1B0C9C', '2026-11-22 10:18:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_goming, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_goming, 'psa_birth_certificate_goming.pdf', 'f28b89e1fa1a506b54e0013fe0bb27c0.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-22 11:18:00', '2026-11-18 15:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_goming.pdf for application #', @a_goming), '2026-11-18 15:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_goming.pdf'' for WMSU-2026-1B0C9C', '2026-11-22 11:18:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_goming, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_goming, 'good_moral_goming.pdf', '2186da8fed5d177a04a7c632e9a1a8ce.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-22 12:18:00', '2026-11-18 15:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_goming.pdf for application #', @a_goming), '2026-11-18 15:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_goming.pdf'' for WMSU-2026-1B0C9C', '2026-11-22 12:18:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_goming, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_goming, '2x2_photo_goming.png', '2b46734cbfa15108d6960a63eb05a6d7.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-22 13:18:00', '2026-11-18 15:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_goming.png for application #', @a_goming), '2026-11-18 15:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_goming.png'' for WMSU-2026-1B0C9C', '2026-11-22 13:18:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_goming, NULL, 'Submitted', @u_goming, 'Application submitted by student.', '2026-11-19 10:06:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_goming, @a_goming, 'Application Submitted', 'Your registration application (WMSU-2026-1B0C9C) has been submitted for review.', 1, '2026-11-19 10:06:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_goming, 'New Application Submitted', 'Go Ming Su submitted application WMSU-2026-1B0C9C (New).', 1, '2026-11-19 10:06:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_goming, 'SUBMIT_APPLICATION', 'application', @a_goming, 'Submitted WMSU-2026-1B0C9C', '2026-11-19 10:06:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_goming, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-21 09:18:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_goming, @a_goming, 'Application Under Review', 'Your application (WMSU-2026-1B0C9C) is now Under Review.', 1, '2026-11-21 09:18:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_goming, 'Updated WMSU-2026-1B0C9C from Submitted to Under Review', '2026-11-21 09:18:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_goming, 'Under Review', 'Approved', @staff, 'All documents verified. Welcome to WMSU!', '2026-11-25 11:18:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_goming, @a_goming, 'Application Approved', 'Your application (WMSU-2026-1B0C9C) is now Approved. Open Application Tracking to view full registrar remarks.', 0, '2026-11-25 11:18:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'APPROVE_APPLICATION', 'application', @a_goming, 'Updated WMSU-2026-1B0C9C from Under Review to Approved', '2026-11-25 11:18:00');

--  8. Floralyn Chao  (account only, not registered)  login: floralyn / floralyn123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('floralyn', 'Floralyn Chao', 'floralyn@gmail.com', '$2y$10$vv5oF7mNSvEpHHEzW76CxudX884HbKE7P07Lpj19oY9XygAEaTlYO', 'student', 1, '2026-11-19 15:49:00', '2026-11-19 15:49:00');
SET @u_floralyn = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_floralyn, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_floralyn, 'Created student portal account ''floralyn''', '2026-11-19 15:49:00');

--  9. Kate Samson  (Submitted)  login: kate / kate123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('kate', 'Kate Samson', 'kate@gmail.com', '$2y$10$CNE2H2bKoXTnhd9xpUl18untsE.vlBcqSfpHdfQrU2D2lPSRLZr5S', 'student', 1, '2026-11-20 16:56:00', '2026-11-20 16:56:00');
SET @u_kate = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_kate, 'Created student portal account ''kate''', '2026-11-20 16:56:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-F3CB62', @u_kate, 'New', NULL, 'Kate Samson', '2007-02-27', 'Female', '09676416772', 'kate@gmail.com', 'Pasonanca, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSED' LIMIT 1), 1, '2026-11-21 10:28:00', 'Submitted', NULL, NULL, '2026-11-21 10:28:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-20 09:30:00', '2026-11-21 10:28:00');
SET @a_kate = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_kate, 'Gloria Samson', 'Mother', '09492189088', 'Pasonanca, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_kate, 'Zamboanga City High School', 'Grade 12', 'HUMSS', '2026', 91.55);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kate, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_kate, 'form138_kate.pdf', '5e4194facd088a20a01bd7358e508df0.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-20 09:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_kate.pdf for application #', @a_kate), '2026-11-20 09:35:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kate, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_kate, 'psa_birth_certificate_kate.pdf', 'd5b60150f10bc04cad47877717e0eb83.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-20 09:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_kate.pdf for application #', @a_kate), '2026-11-20 09:38:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kate, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_kate, 'good_moral_kate.pdf', '7f939a741d263529ac44f0c5ffdf99c4.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-20 09:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_kate.pdf for application #', @a_kate), '2026-11-20 09:41:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kate, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_kate, '2x2_photo_kate.png', '9608dada2db60827ce9d0cdaa4519ea8.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-20 09:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_kate.png for application #', @a_kate), '2026-11-20 09:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_kate, NULL, 'Submitted', @u_kate, 'Application submitted by student.', '2026-11-21 10:28:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_kate, @a_kate, 'Application Submitted', 'Your registration application (WMSU-2026-F3CB62) has been submitted for review.', 0, '2026-11-21 10:28:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_kate, 'New Application Submitted', 'Kate Samson submitted application WMSU-2026-F3CB62 (New).', 0, '2026-11-21 10:28:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kate, 'SUBMIT_APPLICATION', 'application', @a_kate, 'Submitted WMSU-2026-F3CB62', '2026-11-21 10:28:00');

-- 10. Jericho Dimaculangan  (Approved)  login: jericho / jericho123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('jericho', 'Jericho Dimaculangan', 'jericho@gmail.com', '$2y$10$Q8s50AEEezCEVs7zJmXMuO5lFROe4adYjj9q8.JflqqAEHU.S4fjC', 'student', 1, '2026-11-21 08:03:00', '2026-11-21 08:03:00');
SET @u_jericho = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jericho, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_jericho, 'Created student portal account ''jericho''', '2026-11-21 08:03:00');
SET @seq = @seq + 1;
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (CONCAT('2026-', LPAD(@seq, 5, '0')), 'Jericho Dimaculangan', 'jericho@gmail.com', 'BS Information Technology', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 2, 'Active', 'Main - Baliwasan', '2026-2027', '1st Semester', '2026-11-28 11:57:00');
SET @s_jericho = LAST_INSERT_ID();
UPDATE users SET student_id = @s_jericho WHERE id = @u_jericho;
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-0517EF', @u_jericho, 'Transferee', NULL, 'Jericho Dimaculangan', '2005-08-05', 'Male', '09359211786', 'jericho@gmail.com', 'Calarian, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 2, '2026-11-22 10:39:00', 'Approved', 'All documents verified. Welcome to WMSU!', 'Checked against PSA records.', '2026-11-22 10:39:00', @staff, '2026-11-28 11:57:00', NULL, NULL, @s_jericho, '2026-11-28 11:57:00', '6605db72c1b6f295', '2026-11-21 10:30:00', '2026-11-28 11:57:00');
SET @a_jericho = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_jericho, 'Fernando Dimaculangan', 'Father', '09944088418', 'Calarian, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_jericho, 'Universidad de Zamboanga', '1st Year', 'BS Information Technology', NULL, 1.76);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_jericho, (SELECT id FROM registration_requirements WHERE code = 'TOR' LIMIT 1), @u_jericho, 'transcript_of_records_jericho.pdf', '69707e838fa4e8af7ac895cf58c427ba.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-25 10:57:00', '2026-11-21 10:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jericho, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded transcript_of_records_jericho.pdf for application #', @a_jericho), '2026-11-21 10:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''transcript_of_records_jericho.pdf'' for WMSU-2026-0517EF', '2026-11-25 10:57:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_jericho, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_jericho, 'psa_birth_certificate_jericho.pdf', 'a3bf560220c5aee25ec896940c152dee.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-25 11:57:00', '2026-11-21 10:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jericho, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_jericho.pdf for application #', @a_jericho), '2026-11-21 10:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_jericho.pdf'' for WMSU-2026-0517EF', '2026-11-25 11:57:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_jericho, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_jericho, '2x2_photo_jericho.png', '5a4a31a020a0157659e5498ee960daad.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-25 12:57:00', '2026-11-21 10:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jericho, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_jericho.png for application #', @a_jericho), '2026-11-21 10:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_jericho.png'' for WMSU-2026-0517EF', '2026-11-25 12:57:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_jericho, NULL, 'Submitted', @u_jericho, 'Application submitted by student.', '2026-11-22 10:39:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_jericho, @a_jericho, 'Application Submitted', 'Your registration application (WMSU-2026-0517EF) has been submitted for review.', 1, '2026-11-22 10:39:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_jericho, 'New Application Submitted', 'Jericho Dimaculangan submitted application WMSU-2026-0517EF (Transferee).', 1, '2026-11-22 10:39:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jericho, 'SUBMIT_APPLICATION', 'application', @a_jericho, 'Submitted WMSU-2026-0517EF', '2026-11-22 10:39:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_jericho, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-24 09:57:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_jericho, @a_jericho, 'Application Under Review', 'Your application (WMSU-2026-0517EF) is now Under Review.', 1, '2026-11-24 09:57:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_jericho, 'Updated WMSU-2026-0517EF from Submitted to Under Review', '2026-11-24 09:57:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_jericho, 'Under Review', 'Approved', @staff, 'All documents verified. Welcome to WMSU!', '2026-11-28 11:57:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_jericho, @a_jericho, 'Application Approved', 'Your application (WMSU-2026-0517EF) is now Approved. Open Application Tracking to view full registrar remarks.', 0, '2026-11-28 11:57:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'APPROVE_APPLICATION', 'application', @a_jericho, 'Updated WMSU-2026-0517EF from Under Review to Approved', '2026-11-28 11:57:00');

-- 11. Maricel Villanueva  (Under Review)  login: maricel / maricel123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('maricel', 'Maricel Villanueva', 'maricel@gmail.com', '$2y$10$FhYYSWhCotu.NCR5Gg8cdO2XegLme5mDv5Masn7gEWX.S/cjNb2yy', 'student', 1, '2026-11-22 09:10:00', '2026-11-22 09:10:00');
SET @u_maricel = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_maricel, 'Created student portal account ''maricel''', '2026-11-22 09:10:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-CCF626', @u_maricel, 'New', NULL, 'Maricel Villanueva', '2006-12-01', 'Female', '09557673115', 'maricel@gmail.com', 'San Jose Gusu, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSN' LIMIT 1), 1, '2026-11-23 10:50:00', 'Under Review', NULL, NULL, '2026-11-23 10:50:00', @staff, '2026-11-25 09:10:00', @staff, '2026-11-25 09:10:00', NULL, NULL, NULL, '2026-11-22 11:30:00', '2026-11-25 09:10:00');
SET @a_maricel = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_maricel, 'Teresita Villanueva', 'Mother', '09728907248', 'San Jose Gusu, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_maricel, 'Ateneo de Zamboanga University SHS', 'Grade 12', 'STEM', '2026', 88.69);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_maricel, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_maricel, 'form138_maricel.pdf', '0df3c9dd8eac99810b234742ef088f87.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-26 10:10:00', '2026-11-22 11:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_maricel.pdf for application #', @a_maricel), '2026-11-22 11:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_maricel.pdf'' for WMSU-2026-CCF626', '2026-11-26 10:10:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_maricel, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_maricel, 'psa_birth_certificate_maricel.pdf', '6cd7d6f4615b3dd0c8f107083b86fd08.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-26 11:10:00', '2026-11-22 11:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_maricel.pdf for application #', @a_maricel), '2026-11-22 11:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_maricel.pdf'' for WMSU-2026-CCF626', '2026-11-26 11:10:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_maricel, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_maricel, 'good_moral_maricel.pdf', 'bd2f34085fed04f0defb839f089a5bb7.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-26 12:10:00', '2026-11-22 11:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_maricel.pdf for application #', @a_maricel), '2026-11-22 11:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_maricel.pdf'' for WMSU-2026-CCF626', '2026-11-26 12:10:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_maricel, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_maricel, '2x2_photo_maricel.png', 'ab172718d390d5b851d11ad61591be8f.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-22 11:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_maricel.png for application #', @a_maricel), '2026-11-22 11:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_maricel, NULL, 'Submitted', @u_maricel, 'Application submitted by student.', '2026-11-23 10:50:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_maricel, @a_maricel, 'Application Submitted', 'Your registration application (WMSU-2026-CCF626) has been submitted for review.', 1, '2026-11-23 10:50:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_maricel, 'New Application Submitted', 'Maricel Villanueva submitted application WMSU-2026-CCF626 (New).', 1, '2026-11-23 10:50:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_maricel, 'SUBMIT_APPLICATION', 'application', @a_maricel, 'Submitted WMSU-2026-CCF626', '2026-11-23 10:50:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_maricel, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-25 09:10:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_maricel, @a_maricel, 'Application Under Review', 'Your application (WMSU-2026-CCF626) is now Under Review.', 0, '2026-11-25 09:10:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'CLAIM_APPLICATION', 'application', @a_maricel, 'Claimed WMSU-2026-CCF626', '2026-11-25 09:10:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_maricel, 'Updated WMSU-2026-CCF626 from Submitted to Under Review', '2026-11-25 09:10:00');

-- 12. Rhea Mae Panganiban  (Rejected)  login: rheamae / rheamae123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('rheamae', 'Rhea Mae Panganiban', 'rheamae@gmail.com', '$2y$10$1bqDzFPxpkbpC1HOBF2eR.XKXH0Gorpg015jOz0uniBSBEFfKh62K', 'student', 1, '2026-11-22 10:17:00', '2026-11-22 10:17:00');
SET @u_rheamae = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_rheamae, 'Created student portal account ''rheamae''', '2026-11-22 10:17:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-6FBD20', @u_rheamae, 'New', NULL, 'Rhea Mae Panganiban', '2007-06-21', 'Female', '09284392245', 'rheamae@gmail.com', 'Curuan, Zamboanga City', '2026-2027', '1st Semester', 'Curuan', (SELECT id FROM courses WHERE code = 'BSED' LIMIT 1), 1, '2026-11-23 10:01:00', 'Rejected', 'The PSA birth certificate name does not match the application. Please apply again with matching records.', NULL, '2026-11-23 10:01:00', @staff, '2026-11-28 15:23:00', NULL, NULL, NULL, NULL, NULL, '2026-11-22 12:30:00', '2026-11-28 15:23:00');
SET @a_rheamae = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_rheamae, 'Rogelio Panganiban', 'Father', '09904110675', 'Curuan, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_rheamae, 'Curuan National High School', 'Grade 12', 'HUMSS', '2026', 91.98);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rheamae, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_rheamae, 'form138_rheamae.pdf', '0ab8375fe12b37f13ed044360021c427.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-26 10:23:00', '2026-11-22 12:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_rheamae.pdf for application #', @a_rheamae), '2026-11-22 12:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_rheamae.pdf'' for WMSU-2026-6FBD20', '2026-11-26 10:23:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rheamae, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_rheamae, 'psa_birth_certificate_rheamae.pdf', '78ddf4305b43284dff06433448423e09.pdf', 'application/pdf', 648, 'Rejected', 'Name on the certificate does not match the application.', @staff, '2026-11-26 11:23:00', '2026-11-22 12:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_rheamae.pdf for application #', @a_rheamae), '2026-11-22 12:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REJECT_DOCUMENT', 'document', @d, 'Rejected document ''psa_birth_certificate_rheamae.pdf'' for WMSU-2026-6FBD20', '2026-11-26 11:23:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rheamae, @a_rheamae, 'Document Requires Replacement', 'Document ''psa_birth_certificate_rheamae.pdf'' was rejected. Check Requirements for remarks.', 0, '2026-11-26 11:23:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rheamae, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_rheamae, 'good_moral_rheamae.pdf', 'ad4a544795492fc58bad214f44377a38.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-26 12:23:00', '2026-11-22 12:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_rheamae.pdf for application #', @a_rheamae), '2026-11-22 12:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_rheamae.pdf'' for WMSU-2026-6FBD20', '2026-11-26 12:23:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rheamae, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_rheamae, '2x2_photo_rheamae.png', 'd02f55bb9e64c0f6a8f3cc91b07aa98c.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-26 13:23:00', '2026-11-22 12:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_rheamae.png for application #', @a_rheamae), '2026-11-22 12:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_rheamae.png'' for WMSU-2026-6FBD20', '2026-11-26 13:23:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_rheamae, NULL, 'Submitted', @u_rheamae, 'Application submitted by student.', '2026-11-23 10:01:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rheamae, @a_rheamae, 'Application Submitted', 'Your registration application (WMSU-2026-6FBD20) has been submitted for review.', 1, '2026-11-23 10:01:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_rheamae, 'New Application Submitted', 'Rhea Mae Panganiban submitted application WMSU-2026-6FBD20 (New).', 1, '2026-11-23 10:01:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rheamae, 'SUBMIT_APPLICATION', 'application', @a_rheamae, 'Submitted WMSU-2026-6FBD20', '2026-11-23 10:01:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_rheamae, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-25 09:23:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rheamae, @a_rheamae, 'Application Under Review', 'Your application (WMSU-2026-6FBD20) is now Under Review.', 1, '2026-11-25 09:23:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_rheamae, 'Updated WMSU-2026-6FBD20 from Submitted to Under Review', '2026-11-25 09:23:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_rheamae, 'Under Review', 'Rejected', @staff, 'The PSA birth certificate name does not match the application. Please apply again with matching records.', '2026-11-28 15:23:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rheamae, @a_rheamae, 'Application Rejected', 'Your application (WMSU-2026-6FBD20) is now Rejected. Open Application Tracking to view full registrar remarks.', 0, '2026-11-28 15:23:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_rheamae, 'Updated WMSU-2026-6FBD20 from Under Review to Rejected', '2026-11-28 15:23:00');

-- 13. Joshua Macaraeg  (account only, not registered)  login: joshua / joshua123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('joshua', 'Joshua Macaraeg', 'joshua@gmail.com', '$2y$10$V0999M3C5mLcOjyqDnS2e.sFJAnwdMGbb69KY5GklOkV/Q9smfQe.', 'student', 1, '2026-11-23 11:24:00', '2026-11-23 11:24:00');
SET @u_joshua = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_joshua, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_joshua, 'Created student portal account ''joshua''', '2026-11-23 11:24:00');

-- 14. Angelica Dela Cruz  (Approved)  login: angelica / angelica123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('angelica', 'Angelica Dela Cruz', 'angelica@gmail.com', '$2y$10$F14Ru3EVik5zDat4lLVj1udz8XaGMx.vewMd347c.NNInwRVs8fcG', 'student', 1, '2026-11-24 12:31:00', '2026-11-24 12:31:00');
SET @u_angelica = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_angelica, 'Created student portal account ''angelica''', '2026-11-24 12:31:00');
SET @seq = @seq + 1;
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (CONCAT('2026-', LPAD(@seq, 5, '0')), 'Angelica Dela Cruz', 'angelica@gmail.com', 'BS Nursing', (SELECT id FROM courses WHERE code = 'BSN' LIMIT 1), 1, 'Active', 'Main - Baliwasan', '2026-2027', '1st Semester', '2026-12-01 11:49:00');
SET @s_angelica = LAST_INSERT_ID();
UPDATE users SET student_id = @s_angelica WHERE id = @u_angelica;
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-75C34F', @u_angelica, 'New', NULL, 'Angelica Dela Cruz', '2006-10-08', 'Female', '09574810131', 'angelica@gmail.com', 'Divisoria, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSN' LIMIT 1), 1, '2026-11-25 10:23:00', 'Approved', 'All documents verified. Welcome to WMSU!', 'Checked against PSA records.', '2026-11-25 10:23:00', @staff, '2026-12-01 11:49:00', NULL, NULL, @s_angelica, '2026-12-01 11:49:00', 'f0291ac16a2eed79', '2026-11-24 14:30:00', '2026-12-01 11:49:00');
SET @a_angelica = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_angelica, 'Lorna Dela Cruz', 'Mother', '09949625698', 'Divisoria, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_angelica, 'Zamboanga City High School', 'Grade 12', 'STEM', '2026', 93.2);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_angelica, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_angelica, 'form138_angelica.pdf', '8dad47fc9a0560e3227790a72b49275a.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-28 10:49:00', '2026-11-24 14:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_angelica.pdf for application #', @a_angelica), '2026-11-24 14:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''form138_angelica.pdf'' for WMSU-2026-75C34F', '2026-11-28 10:49:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_angelica, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_angelica, 'psa_birth_certificate_angelica.pdf', 'a78a44e92e58790dec408a557fd1e234.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-28 11:49:00', '2026-11-24 14:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_angelica.pdf for application #', @a_angelica), '2026-11-24 14:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_angelica.pdf'' for WMSU-2026-75C34F', '2026-11-28 11:49:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_angelica, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_angelica, 'good_moral_angelica.pdf', 'dfc5442132f3d9c5fc3544fe5111e145.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-28 12:49:00', '2026-11-24 14:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_angelica.pdf for application #', @a_angelica), '2026-11-24 14:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''good_moral_angelica.pdf'' for WMSU-2026-75C34F', '2026-11-28 12:49:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_angelica, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_angelica, '2x2_photo_angelica.png', '042288377d3e1b3a4a0af458d702bef1.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-28 13:49:00', '2026-11-24 14:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_angelica.png for application #', @a_angelica), '2026-11-24 14:44:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_angelica.png'' for WMSU-2026-75C34F', '2026-11-28 13:49:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_angelica, NULL, 'Submitted', @u_angelica, 'Application submitted by student.', '2026-11-25 10:23:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_angelica, @a_angelica, 'Application Submitted', 'Your registration application (WMSU-2026-75C34F) has been submitted for review.', 1, '2026-11-25 10:23:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_angelica, 'New Application Submitted', 'Angelica Dela Cruz submitted application WMSU-2026-75C34F (New).', 1, '2026-11-25 10:23:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_angelica, 'SUBMIT_APPLICATION', 'application', @a_angelica, 'Submitted WMSU-2026-75C34F', '2026-11-25 10:23:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_angelica, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-27 09:49:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_angelica, @a_angelica, 'Application Under Review', 'Your application (WMSU-2026-75C34F) is now Under Review.', 1, '2026-11-27 09:49:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_angelica, 'Updated WMSU-2026-75C34F from Submitted to Under Review', '2026-11-27 09:49:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_angelica, 'Under Review', 'Approved', @staff, 'All documents verified. Welcome to WMSU!', '2026-12-01 11:49:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_angelica, @a_angelica, 'Application Approved', 'Your application (WMSU-2026-75C34F) is now Approved. Open Application Tracking to view full registrar remarks.', 0, '2026-12-01 11:49:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'APPROVE_APPLICATION', 'application', @a_angelica, 'Updated WMSU-2026-75C34F from Under Review to Approved', '2026-12-01 11:49:00');

-- 15. Kristine Tolentino  (Submitted)  login: kristine / kristine123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('kristine', 'Kristine Tolentino', 'kristine@gmail.com', '$2y$10$qul.oirnx4lwsMh1v2i7J.c9KFM4de4yRabHzZK7BTZBImvvtxOV6', 'student', 1, '2026-11-25 13:38:00', '2026-11-25 13:38:00');
SET @u_kristine = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_kristine, 'Created student portal account ''kristine''', '2026-11-25 13:38:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-1820F3', @u_kristine, 'New', NULL, 'Kristine Tolentino', '2007-03-03', 'Female', '09933541732', 'kristine@gmail.com', 'Talon-Talon, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCE' LIMIT 1), 1, '2026-11-26 10:34:00', 'Submitted', NULL, NULL, '2026-11-26 10:34:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-25 15:30:00', '2026-11-26 10:34:00');
SET @a_kristine = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_kristine, 'Arnel Tolentino', 'Father', '09564428211', 'Talon-Talon, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_kristine, 'Southern City Colleges SHS', 'Grade 12', 'STEM', '2026', 87.41);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kristine, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_kristine, 'form138_kristine.pdf', '69b11dd794c649a32cb944b542c71d54.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-25 15:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_kristine.pdf for application #', @a_kristine), '2026-11-25 15:35:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kristine, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_kristine, 'psa_birth_certificate_kristine.pdf', 'c43814fc8f814398c423ca2850e86b9d.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-25 15:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_kristine.pdf for application #', @a_kristine), '2026-11-25 15:38:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kristine, (SELECT id FROM registration_requirements WHERE code = 'GOOD_MORAL' LIMIT 1), @u_kristine, 'good_moral_kristine.pdf', '887c66e282ee5862b36b2ef536812868.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-25 15:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded good_moral_kristine.pdf for application #', @a_kristine), '2026-11-25 15:41:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_kristine, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_kristine, '2x2_photo_kristine.png', 'b47f561441a82eac4283c9f439e26afe.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-25 15:44:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_kristine.png for application #', @a_kristine), '2026-11-25 15:44:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_kristine, NULL, 'Submitted', @u_kristine, 'Application submitted by student.', '2026-11-26 10:34:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_kristine, @a_kristine, 'Application Submitted', 'Your registration application (WMSU-2026-1820F3) has been submitted for review.', 0, '2026-11-26 10:34:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_kristine, 'New Application Submitted', 'Kristine Tolentino submitted application WMSU-2026-1820F3 (New).', 0, '2026-11-26 10:34:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_kristine, 'SUBMIT_APPLICATION', 'application', @a_kristine, 'Submitted WMSU-2026-1820F3', '2026-11-26 10:34:00');

-- 16. Mark Anthony Salazar  (Requires Correction)  login: markanthony / markanthony123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('markanthony', 'Mark Anthony Salazar', 'markanthony@gmail.com', '$2y$10$gNp.AyXIyKdz8uSNd9ZhHOFLcPmcE4bm74yQxFQfRf8MTf0ZoTmAe', 'student', 1, '2026-11-26 14:45:00', '2026-11-26 14:45:00');
SET @u_markanthony = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_markanthony, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_markanthony, 'Created student portal account ''markanthony''', '2026-11-26 14:45:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-D06537', @u_markanthony, 'Transferee', NULL, 'Mark Anthony Salazar', '2005-12-17', 'Male', '09483268361', 'markanthony@gmail.com', 'Mercedes, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSCS' LIMIT 1), 2, '2026-11-27 10:45:00', 'Requires Correction', 'Your Transcript of Records is missing the last page. Please upload the full copy.', 'Follow up by phone if no reply in 5 days.', '2026-11-27 10:45:00', @staff, '2026-12-01 14:15:00', NULL, NULL, NULL, NULL, NULL, '2026-11-26 16:30:00', '2026-12-01 14:15:00');
SET @a_markanthony = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_markanthony, 'Cynthia Salazar', 'Mother', '09849042671', 'Mercedes, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_markanthony, 'Zamboanga State College of Marine Sciences and Technology', '1st Year', 'BS Computer Science', NULL, 1.74);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_markanthony, (SELECT id FROM registration_requirements WHERE code = 'TOR' LIMIT 1), @u_markanthony, 'transcript_of_records_markanthony.pdf', '7c57e362a398b1c79d91e48d0535dd11.pdf', 'application/pdf', 648, 'Rejected', 'Not signed / incomplete. Please upload a clear, complete copy.', @staff, '2026-11-30 10:15:00', '2026-11-26 16:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_markanthony, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded transcript_of_records_markanthony.pdf for application #', @a_markanthony), '2026-11-26 16:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REJECT_DOCUMENT', 'document', @d, 'Rejected document ''transcript_of_records_markanthony.pdf'' for WMSU-2026-D06537', '2026-11-30 10:15:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_markanthony, @a_markanthony, 'Document Requires Replacement', 'Document ''transcript_of_records_markanthony.pdf'' was rejected. Check Requirements for remarks.', 0, '2026-11-30 10:15:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_markanthony, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_markanthony, 'psa_birth_certificate_markanthony.pdf', '51d2df80174520f027cbdcbfbac01b83.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-11-30 11:15:00', '2026-11-26 16:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_markanthony, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_markanthony.pdf for application #', @a_markanthony), '2026-11-26 16:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_markanthony.pdf'' for WMSU-2026-D06537', '2026-11-30 11:15:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_markanthony, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_markanthony, '2x2_photo_markanthony.png', '9f6009ab8b8209ab5bf84e6341321ef1.png', 'image/png', 460, 'Verified', NULL, @staff, '2026-11-30 12:15:00', '2026-11-26 16:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_markanthony, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_markanthony.png for application #', @a_markanthony), '2026-11-26 16:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''2x2_photo_markanthony.png'' for WMSU-2026-D06537', '2026-11-30 12:15:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_markanthony, NULL, 'Submitted', @u_markanthony, 'Application submitted by student.', '2026-11-27 10:45:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_markanthony, @a_markanthony, 'Application Submitted', 'Your registration application (WMSU-2026-D06537) has been submitted for review.', 1, '2026-11-27 10:45:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_markanthony, 'New Application Submitted', 'Mark Anthony Salazar submitted application WMSU-2026-D06537 (Transferee).', 1, '2026-11-27 10:45:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_markanthony, 'SUBMIT_APPLICATION', 'application', @a_markanthony, 'Submitted WMSU-2026-D06537', '2026-11-27 10:45:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_markanthony, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-11-29 09:15:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_markanthony, @a_markanthony, 'Application Under Review', 'Your application (WMSU-2026-D06537) is now Under Review.', 1, '2026-11-29 09:15:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_markanthony, 'Updated WMSU-2026-D06537 from Submitted to Under Review', '2026-11-29 09:15:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_markanthony, 'Under Review', 'Requires Correction', @staff, 'Your Transcript of Records is missing the last page. Please upload the full copy.', '2026-12-01 14:15:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_markanthony, @a_markanthony, 'Application Requires Correction', 'Your application (WMSU-2026-D06537) is now Requires Correction. Open Application Tracking to view full registrar remarks.', 0, '2026-12-01 14:15:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_markanthony, 'Updated WMSU-2026-D06537 from Under Review to Requires Correction', '2026-12-01 14:15:00');

-- 17. Princess Abellana  (Draft)  login: princess / princess123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('princess', 'Princess Abellana', 'princess@gmail.com', '$2y$10$ccO7pi9A0tR.jRJnNal5.u4T0tn50h90fhNpIyzLwqwS9LC7xGy7u', 'student', 1, '2026-11-27 15:52:00', '2026-11-27 15:52:00');
SET @u_princess = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_princess, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_princess, 'Created student portal account ''princess''', '2026-11-27 15:52:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-68A6E2', @u_princess, 'New', NULL, 'Princess Abellana', '2007-09-29', 'Female', '09484120734', 'princess@gmail.com', 'Ayala, Zamboanga City', '2026-2027', '1st Semester', 'San Ramon', (SELECT id FROM courses WHERE code = 'BSED' LIMIT 1), 1, '2026-11-27 09:30:00', 'Draft', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-27 09:30:00', '2026-11-27 09:30:00');
SET @a_princess = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_princess, 'Jocelyn Abellana', 'Mother', '09220291777', 'Ayala, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_princess, 'Ayala National High School', 'Grade 12', 'HUMSS', '2026', 93.79);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_princess, (SELECT id FROM registration_requirements WHERE code = 'FORM_138' LIMIT 1), @u_princess, 'form138_princess.pdf', 'd86c695139cbaae27a3d079e0eae5479.pdf', 'application/pdf', 648, 'Pending', NULL, NULL, NULL, '2026-11-27 09:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_princess, 'SAVE_APPLICATION_DRAFT', 'application', @a_princess, 'Saved draft WMSU-2026-68A6E2', '2026-11-27 09:30:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_princess, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded form138_princess.pdf for application #', @a_princess), '2026-11-27 09:35:00');

-- 18. Rodel Manalo  (Under Review)  login: rodel / rodel123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('rodel', 'Rodel Manalo', 'rodel@gmail.com', '$2y$10$H0qTNVQJnd0KiljJCFw9kusPNRXR5scqMH8t.sMpLkv5i7VUYHOFu', 'student', 1, '2026-11-28 16:59:00', '2026-11-28 16:59:00');
SET @u_rodel = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rodel, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_rodel, 'Created student portal account ''rodel''', '2026-11-28 16:59:00');
SET @sno_rodel = '2025-04821';  -- number from his first enrollment (2025)
INSERT INTO students (student_no, full_name, email, course, course_id, year_level, status, campus, school_year, semester, registration_date) VALUES
    (@sno_rodel, 'Rodel Manalo', 'rodel@gmail.com', 'BS Information Technology', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 2, 'Inactive', 'Main - Baliwasan', '2025-2026', '2nd Semester', '2025-08-04 09:00:00');
INSERT INTO applications (reference_no, user_id, classification, student_no, full_name, date_of_birth, sex, contact_no, email, address, school_year, semester, campus, course_id, year_level, privacy_consent_at, status, registrar_remarks, internal_notes, submitted_at, reviewed_by, reviewed_at, claimed_by, claimed_at, approved_student_id, approved_at, cor_token, created_at, updated_at) VALUES
    ('WMSU-2026-D74A30', @u_rodel, 'Returning', @sno_rodel, 'Rodel Manalo', '2005-04-11', 'Male', '09352267778', 'rodel@gmail.com', 'Recodo, Zamboanga City', '2026-2027', '1st Semester', 'Main - Baliwasan', (SELECT id FROM courses WHERE code = 'BSIT' LIMIT 1), 3, '2026-11-29 10:07:00', 'Under Review', NULL, NULL, '2026-11-29 10:07:00', @staff, '2026-12-01 09:41:00', @staff, '2026-12-01 09:41:00', NULL, NULL, NULL, '2026-11-28 10:30:00', '2026-12-01 09:41:00');
SET @a_rodel = LAST_INSERT_ID();
INSERT INTO application_guardians (application_id, full_name, relationship, contact_no, address) VALUES
    (@a_rodel, 'Celso Manalo', 'Father', '09628470984', 'Recodo, Zamboanga City');
INSERT INTO application_previous_schools (application_id, school_name, last_grade_or_year, academic_track_or_program, year_graduated, gwa) VALUES
    (@a_rodel, 'Western Mindanao State University', '2nd Year', 'BS Information Technology', NULL, 2.16);
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rodel, (SELECT id FROM registration_requirements WHERE code = 'CLEARANCE' LIMIT 1), @u_rodel, 'clearance_rodel.pdf', '625ec3b46f55705a25ade148d6ebcef8.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-12-02 10:41:00', '2026-11-28 10:35:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rodel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded clearance_rodel.pdf for application #', @a_rodel), '2026-11-28 10:35:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''clearance_rodel.pdf'' for WMSU-2026-D74A30', '2026-12-02 10:41:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rodel, (SELECT id FROM registration_requirements WHERE code = 'PSA_BIRTH' LIMIT 1), @u_rodel, 'psa_birth_certificate_rodel.pdf', '1fe2eaafc9cbfe34dad2de62769eef6e.pdf', 'application/pdf', 648, 'Verified', NULL, @staff, '2026-12-02 11:41:00', '2026-11-28 10:38:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rodel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded psa_birth_certificate_rodel.pdf for application #', @a_rodel), '2026-11-28 10:38:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'VERIFY_DOCUMENT', 'document', @d, 'Verified document ''psa_birth_certificate_rodel.pdf'' for WMSU-2026-D74A30', '2026-12-02 11:41:00');
INSERT INTO documents (application_id, requirement_id, uploaded_by, original_filename, stored_filename, mime_type, file_size, verification_status, rejection_remarks, verified_by, verified_at, uploaded_at) VALUES
    (@a_rodel, (SELECT id FROM registration_requirements WHERE code = 'ID_PHOTO' LIMIT 1), @u_rodel, '2x2_photo_rodel.png', '67982d40ef6cf75d31dd46a220224da2.png', 'image/png', 460, 'Pending', NULL, NULL, NULL, '2026-11-28 10:41:00');
SET @d = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rodel, 'UPLOAD_DOCUMENT', 'document', @d, CONCAT('Uploaded 2x2_photo_rodel.png for application #', @a_rodel), '2026-11-28 10:41:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_rodel, NULL, 'Submitted', @u_rodel, 'Application submitted by student.', '2026-11-29 10:07:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rodel, @a_rodel, 'Application Submitted', 'Your registration application (WMSU-2026-D74A30) has been submitted for review.', 1, '2026-11-29 10:07:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at)
    SELECT id, @a_rodel, 'New Application Submitted', 'Rodel Manalo submitted application WMSU-2026-D74A30 (Returning).', 1, '2026-11-29 10:07:00'
    FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1;
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_rodel, 'SUBMIT_APPLICATION', 'application', @a_rodel, 'Submitted WMSU-2026-D74A30', '2026-11-29 10:07:00');
INSERT INTO application_status_history (application_id, old_status, new_status, changed_by, remarks, created_at) VALUES
    (@a_rodel, 'Submitted', 'Under Review', @staff, 'Status updated to Under Review', '2026-12-01 09:41:00');
INSERT INTO notifications (user_id, application_id, title, message, is_read, created_at) VALUES
    (@u_rodel, @a_rodel, 'Application Under Review', 'Your application (WMSU-2026-D74A30) is now Under Review.', 0, '2026-12-01 09:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'CLAIM_APPLICATION', 'application', @a_rodel, 'Claimed WMSU-2026-D74A30', '2026-12-01 09:41:00');
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@staff, 'REVIEW_APPLICATION', 'application', @a_rodel, 'Updated WMSU-2026-D74A30 from Submitted to Under Review', '2026-12-01 09:41:00');

-- 19. Jasmine Alonzo  (account only, not registered)  login: jasmine / jasmine123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('jasmine', 'Jasmine Alonzo', 'jasmine@gmail.com', '$2y$10$s31jg.1bBQeDRvCMIYMcvu0DPAb8zJpImFf4WxL6Pbibu.uM.muEW', 'student', 1, '2026-11-29 08:06:00', '2026-11-29 08:06:00');
SET @u_jasmine = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_jasmine, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_jasmine, 'Created student portal account ''jasmine''', '2026-11-29 08:06:00');

-- 20. Ronald Ilagan  (account only, not registered)  login: ronald / ronald123
INSERT INTO users (username, full_name, email, password_hash, role, is_active, privacy_consent_at, created_at) VALUES
    ('ronald', 'Ronald Ilagan', 'ronald@gmail.com', '$2y$10$kXpFm.fKqwQc8iwKltM6MOWjlB5EARvaJwVI38tbZs72he2nocVEy', 'student', 1, '2026-11-30 09:13:00', '2026-11-30 09:13:00');
SET @u_ronald = LAST_INSERT_ID();
INSERT INTO activity_logs (user_id, action, target_type, target_id, details, created_at) VALUES
    (@u_ronald, 'REGISTER_STUDENT_ACCOUNT', 'user', @u_ronald, 'Created student portal account ''ronald''', '2026-11-30 09:13:00');

-- Keep the app's student-number counter ahead of the numbers used above.
UPDATE student_number_seq SET last_no = @seq WHERE year = 2026;

COMMIT;

-- Quick check (should list 20 rows):
SELECT u.username, u.full_name, u.email, COALESCE(a.status, '(not registered)') AS application, s.student_no
FROM users u
LEFT JOIN applications a ON a.user_id = u.id
LEFT JOIN students s ON s.id = u.student_id
WHERE u.username IN ('niethan', 'pao', 'aljon', 'al', 'sheikh', 'kevin', 'goming', 'floralyn', 'kate', 'jericho', 'maricel', 'rheamae', 'joshua', 'angelica', 'kristine', 'markanthony', 'princess', 'rodel', 'jasmine', 'ronald')
ORDER BY u.id;
