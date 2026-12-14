-- Removes the 20 sample people added by seed_20_students.sql, and everything linked to them
-- (applications, documents, history, notifications, audit-log lines). Only removes an account when BOTH its
-- username and its email match the seed, so real accounts are never touched.
--     mysql -h <Kali IP> -u dbadmin -p student_registration < seed_20_students_remove.sql   (from WSL)
--     sudo mysql student_registration < seed_20_students_remove.sql                     (on Kali)
USE student_registration;
START TRANSACTION;
CREATE TEMPORARY TABLE seed_people (username VARCHAR(50), email VARCHAR(100));
INSERT INTO seed_people VALUES
    ('niethan', 'niethan@gmail.com'),
    ('pao', 'pao@gmail.com'),
    ('aljon', 'aljon@gmail.com'),
    ('al', 'al@gmail.com'),
    ('sheikh', 'sheikh@gmail.com'),
    ('kevin', 'kevin@gmail.com'),
    ('goming', 'goming@gmail.com'),
    ('floralyn', 'floralyn@gmail.com'),
    ('kate', 'kate@gmail.com'),
    ('jericho', 'jericho@gmail.com'),
    ('maricel', 'maricel@gmail.com'),
    ('rheamae', 'rheamae@gmail.com'),
    ('joshua', 'joshua@gmail.com'),
    ('angelica', 'angelica@gmail.com'),
    ('kristine', 'kristine@gmail.com'),
    ('markanthony', 'markanthony@gmail.com'),
    ('princess', 'princess@gmail.com'),
    ('rodel', 'rodel@gmail.com'),
    ('jasmine', 'jasmine@gmail.com'),
    ('ronald', 'ronald@gmail.com');
CREATE TEMPORARY TABLE seed_users AS SELECT u.id FROM users u JOIN seed_people p ON p.username = u.username AND p.email = u.email;
CREATE TEMPORARY TABLE seed_apps AS SELECT a.id FROM applications a JOIN seed_users su ON su.id = a.user_id;
CREATE TEMPORARY TABLE seed_docs AS SELECT d.id FROM documents d JOIN seed_apps sa ON sa.id = d.application_id;
-- The audit-log lines about these sample people (theirs, and staff lines about their applications).
DELETE FROM activity_logs WHERE user_id IN (SELECT id FROM seed_users)
    OR (target_type = 'user' AND target_id IN (SELECT id FROM seed_users))
    OR (target_type = 'application' AND target_id IN (SELECT id FROM seed_apps))
    OR (target_type = 'document' AND target_id IN (SELECT id FROM seed_docs));
DELETE s FROM students s JOIN seed_people p ON p.email = s.email;
DELETE u FROM users u JOIN seed_people p ON p.username = u.username AND p.email = u.email;
DROP TEMPORARY TABLE seed_people, seed_users, seed_apps, seed_docs;
COMMIT;
-- Applications, documents, history and notifications go with the accounts (ON DELETE CASCADE).
-- The student-number counter is left as it is, so no number is ever given out twice.
