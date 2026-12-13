-- ============================================================================
-- Migration 002: Backend To-Do List Enhancements (ForBackendDev.md)
-- Target DB: MariaDB 11.8+
--
-- Purpose:
--   - Registration period dates (school_years.opens_on, closes_on)
--   - Privacy consent timestamps (users, applications)
--   - Application claiming & approval timestamp / COR verification token
--   - DB-backed login rate limiting (login_attempts)
--   - Password reset tokens & requests (password_resets)
--   - Staff/student announcements (announcements)
--   - Sequential student number counter (student_number_seq)
-- ============================================================================

USE student_registration;

-- 1. School year registration window dates
ALTER TABLE school_years
    ADD COLUMN IF NOT EXISTS opens_on DATE NULL AFTER registration_open,
    ADD COLUMN IF NOT EXISTS closes_on DATE NULL AFTER opens_on;

-- 2. Users privacy consent timestamp
ALTER TABLE users
    ADD COLUMN IF NOT EXISTS privacy_consent_at TIMESTAMP NULL AFTER student_id;

-- 3. Applications claiming, consent, approved_at, and COR token
ALTER TABLE applications
    ADD COLUMN IF NOT EXISTS privacy_consent_at TIMESTAMP NULL AFTER year_level,
    ADD COLUMN IF NOT EXISTS claimed_by INT NULL AFTER reviewed_at,
    ADD COLUMN IF NOT EXISTS claimed_at TIMESTAMP NULL AFTER claimed_by,
    ADD COLUMN IF NOT EXISTS approved_at TIMESTAMP NULL AFTER approved_student_id,
    ADD COLUMN IF NOT EXISTS cor_token VARCHAR(32) NULL AFTER approved_at;

ALTER TABLE applications
    ADD UNIQUE INDEX IF NOT EXISTS uq_applications_cor_token (cor_token),
    ADD INDEX IF NOT EXISTS idx_applications_claimed_by (claimed_by),
    ADD CONSTRAINT fk_applications_claimer
        FOREIGN KEY IF NOT EXISTS (claimed_by) REFERENCES users(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE;

-- Backfill approved_at and cor_token for any previously approved applications
UPDATE applications
SET approved_at = COALESCE(reviewed_at, updated_at),
    cor_token = COALESCE(cor_token, LOWER(REPLACE(UUID(), '-', '')))
WHERE status = 'Approved' AND (approved_at IS NULL OR cor_token IS NULL);

-- 4. DB-backed login rate limiting
CREATE TABLE IF NOT EXISTS login_attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    identifier VARCHAR(120) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    failed_count INT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_login_attempts_id_ip (identifier, ip_address)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Password reset requests & tokens
CREATE TABLE IF NOT EXISTS password_resets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token_hash CHAR(64) NULL UNIQUE,
    expires_at DATETIME NULL,
    requested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    used_at DATETIME NULL,
    INDEX idx_resets_user_pending (user_id, used_at),
    CONSTRAINT fk_resets_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Student announcements
CREATE TABLE IF NOT EXISTS announcements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    body TEXT NOT NULL,
    posted_by INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_announcements_created (created_at),
    CONSTRAINT fk_announcements_user
        FOREIGN KEY (posted_by) REFERENCES users(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Sequential student number generator
CREATE TABLE IF NOT EXISTS student_number_seq (
    year SMALLINT UNSIGNED PRIMARY KEY,
    last_no INT UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Initialize current year counter from existing numeric YYYY-NNNN student numbers
INSERT IGNORE INTO student_number_seq (year, last_no)
SELECT YEAR(CURDATE()),
       COALESCE(MAX(CAST(SUBSTRING_INDEX(student_no, '-', -1) AS UNSIGNED)), 0)
FROM students
WHERE student_no REGEXP CONCAT('^', YEAR(CURDATE()), '-[0-9]+$');
