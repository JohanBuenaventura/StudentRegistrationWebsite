<?php
if (session_status() === PHP_SESSION_NONE) {
    ini_set('session.gc_maxlifetime', '7200');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

/**
 * Return UTF-8 character count without requiring mbstring.
 */
function utf8_len(string $value): int
{
    if (function_exists('iconv_strlen')) {
        $len = @iconv_strlen($value, 'UTF-8');
        if ($len !== false) {
            return $len;
        }
    }
    return strlen($value);
}

/**
 * Return UTF-8 safe substring without requiring mbstring.
 */
function utf8_sub(string $value, int $start, int $length): string
{
    if (function_exists('iconv_substr')) {
        $sub = @iconv_substr($value, $start, $length, 'UTF-8');
        if ($sub !== false) {
            return $sub;
        }
    }
    return substr($value, $start, $length);
}

/**
 * Return client IP address for rate limiting.
 */
function client_ip(): string
{
    $ip = trim((string)($_SERVER['REMOTE_ADDR'] ?? '0.0.0.0'));
    return substr($ip, 0, 45);
}

/**
 * Escape output safely for HTML rendering.
 */
function e(mixed $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

/**
 * Check whether a registrar/admin user is signed in.
 */
function is_logged_in(): bool
{
    return isset($_SESSION['user']['id']);
}

/**
 * Return the currently signed-in user array, or null.
 */
function current_user(): ?array
{
    return $_SESSION['user'] ?? null;
}

/**
 * Check whether the signed-in user has one of the given roles.
 */
function has_role(string ...$roles): bool
{
    $user = current_user();
    if (!$user || !isset($user['role'])) {
        return false;
    }
    return in_array($user['role'], $roles, true);
}

/**
 * Return the default landing URL for a given role.
 */
function role_home_url(?string $role = null): string
{
    $role ??= current_user()['role'] ?? '';
    return $role === 'student' ? 'student/dashboard.php' : 'registrar/dashboard.php';
}

/**
 * Compute relative path prefix to the web root ('' or '../').
 */
function base_path_prefix(): string
{
    $dir = basename(dirname($_SERVER['SCRIPT_NAME'] ?? ''));
    return in_array($dir, ['student', 'registrar', 'admin'], true) ? '../' : '';
}

/**
 * Redirect unauthenticated visitors to login.php.
 */
function require_login(): void
{
    if (!is_logged_in()) {
        set_flash('error', 'Please sign in to access that page or perform that action.');
        header('Location: ' . base_path_prefix() . 'login.php');
        exit;
    }
}

/**
 * Enforce role-based authorization on protected pages and actions.
 */
function require_role(string ...$roles): void
{
    require_login();
    if (!has_role(...$roles)) {
        set_flash('error', 'You do not have permission to access that page.');
        header('Location: ' . base_path_prefix() . role_home_url());
        exit;
    }
}

/**
 * Return (and lazily create) the session CSRF token.
 */
function csrf_token(): string
{
    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

/**
 * Verify a submitted CSRF token in constant time.
 */
function verify_csrf(?string $token): bool
{
    if (empty($_SESSION['csrf_token']) || $token === null) {
        return false;
    }
    return hash_equals($_SESSION['csrf_token'], $token);
}

/**
 * Store a one-time flash message in the session.
 */
function set_flash(string $type, string $message): void
{
    $_SESSION['flash'] = [
        'type'    => $type,
        'message' => $message,
    ];
}

/**
 * Retrieve and clear the current flash message.
 */
function get_flash(): ?array
{
    if (!isset($_SESSION['flash'])) {
        return null;
    }
    $flash = $_SESSION['flash'];
    unset($_SESSION['flash']);
    return $flash;
}

/**
 * Record an audit entry in activity_logs without breaking primary flows.
 */
function log_activity(PDO $pdo, string $action, string $targetType, ?int $targetId, string $details): void
{
    try {
        $stmt = $pdo->prepare(
            'INSERT INTO activity_logs (user_id, action, target_type, target_id, details)
             VALUES (:user_id, :action, :target_type, :target_id, :details)'
        );
        $stmt->execute([
            'user_id'     => $_SESSION['user']['id'] ?? null,
            'action'      => $action,
            'target_type' => $targetType,
            'target_id'   => $targetId,
            'details'     => utf8_sub($details, 0, 255),
        ]);
    } catch (PDOException $e) {
        // Keep primary CRUD functional even if logging fails.
    }
}

/**
 * Fetch all courses ordered alphabetically.
 */
function fetch_courses(PDO $pdo): array
{
    $stmt = $pdo->query('SELECT id, code, name, department FROM courses ORDER BY name ASC');
    return $stmt->fetchAll();
}

/**
 * Allowed student status values.
 */
function allowed_statuses(): array
{
    return ['Active', 'Pending', 'Inactive', 'Graduated'];
}

/**
 * Allowed WMSU campus values.
 */
function allowed_campuses(): array
{
    return ['Main - Baliwasan', 'San Ramon', 'Curuan'];
}

/**
 * Allowed academic semester values.
 */
function allowed_semesters(): array
{
    return ['1st Semester', '2nd Semester', 'Summer'];
}

/**
 * Allowed online application statuses.
 */
function allowed_application_statuses(): array
{
    return ['Draft', 'Submitted', 'Under Review', 'Requires Correction', 'Approved', 'Rejected'];
}

/**
 * Map application status to a CSS badge class.
 */
function app_status_badge_class(string $status): string
{
    return match ($status) {
        'Approved'            => 'badge-active',
        'Submitted',
        'Under Review'        => 'badge-graduated',
        'Requires Correction' => 'badge-pending',
        'Rejected'            => 'badge-inactive',
        default               => 'badge-action',
    };
}

/**
 * Fetch the active school term (with safe defaults if columns/table are missing).
 *
 * @return array{id: int|null, label: string, semester: string, registration_open: int, opens_on: string|null, closes_on: string|null}
 */
function active_school_term(PDO $pdo): array
{
    $default = [
        'id'                => null,
        'label'             => '2026-2027',
        'semester'          => '1st Semester',
        'registration_open' => 1,
        'opens_on'          => null,
        'closes_on'         => null,
    ];
    try {
        $row = $pdo->query('SELECT * FROM school_years WHERE is_active = 1 ORDER BY id DESC LIMIT 1')->fetch();
        if (!$row) {
            return $default;
        }
        return [
            'id'                => (int)$row['id'],
            'label'             => (string)$row['label'],
            'semester'          => (string)$row['semester'],
            'registration_open' => (int)($row['registration_open'] ?? 1),
            'opens_on'          => $row['opens_on'] ?? null,
            'closes_on'         => $row['closes_on'] ?? null,
        ];
    } catch (PDOException $e) {
        return $default;
    }
}

/**
 * Evaluate whether student online registration is currently open for a term.
 *
 * @return array{open: bool, state: string, message: string}
 */
function is_registration_open(array $term): array
{
    $today = date('Y-m-d');
    $label = $term['label'] ?? '2026-2027';
    $sem = $term['semester'] ?? '1st Semester';

    if ((int)($term['registration_open'] ?? 1) === 0) {
        $msg = "Online registration for {$label} ({$sem}) is currently closed.";
        if (!empty($term['opens_on']) && $term['opens_on'] > $today) {
            $msg .= ' It opens on ' . date('F j, Y', strtotime($term['opens_on'])) . '.';
        }
        return ['open' => false, 'state' => 'closed', 'message' => $msg];
    }

    if (!empty($term['opens_on']) && $today < $term['opens_on']) {
        $openDate = date('F j, Y', strtotime($term['opens_on']));
        return [
            'open'    => false,
            'state'   => 'closed',
            'message' => "Online registration for {$label} ({$sem}) opens on {$openDate}.",
        ];
    }

    if (!empty($term['closes_on']) && $today > $term['closes_on']) {
        $closeDate = date('F j, Y', strtotime($term['closes_on']));
        return [
            'open'    => false,
            'state'   => 'closed',
            'message' => "Online registration for {$label} ({$sem}) closed on {$closeDate}.",
        ];
    }

    if (!empty($term['closes_on'])) {
        $daysLeft = (int)((strtotime($term['closes_on']) - strtotime($today)) / 86400);
        $closeDate = date('F j, Y', strtotime($term['closes_on']));
        $state = $daysLeft <= 5 ? 'closing' : 'open';
        $msg = "Registration for {$label} ({$sem}) is open until {$closeDate}"
            . ($daysLeft === 0 ? ' (last day today).' : " ({$daysLeft} day" . ($daysLeft === 1 ? '' : 's') . ' left).');
        return ['open' => true, 'state' => $state, 'message' => $msg];
    }

    return [
        'open'    => true,
        'state'   => 'open',
        'message' => "Online registration for {$label} ({$sem}) is currently open.",
    ];
}

/**
 * Send an in-system notification to all active registrar and admin staff.
 */
function notify_staff(PDO $pdo, ?int $applicationId, string $title, string $message): void
{
    try {
        $staffIds = $pdo->query(
            "SELECT id FROM users WHERE role IN ('admin', 'registrar') AND is_active = 1"
        )->fetchAll(PDO::FETCH_COLUMN);

        if (empty($staffIds)) {
            return;
        }

        $stmt = $pdo->prepare(
            'INSERT INTO notifications (user_id, application_id, title, message)
             VALUES (:user_id, :application_id, :title, :message)'
        );
        $safeTitle = utf8_sub($title, 0, 120);
        $safeMsg = utf8_sub($message, 0, 255);
        foreach ($staffIds as $staffId) {
            $stmt->execute([
                'user_id'        => (int)$staffId,
                'application_id' => $applicationId,
                'title'          => $safeTitle,
                'message'        => $safeMsg,
            ]);
        }
    } catch (PDOException $e) {
        // Never break primary workflows if notifications fail.
    }
}

/**
 * Build parameterized student directory query from GET filter parameters.
 *
 * @return array{sql: string, params: array<string, mixed>, filters: array<string, string>}
 */
function build_student_filter_query(array $query): array
{
    $statuses = allowed_statuses();
    $campuses = allowed_campuses();

    $search = trim($query['q'] ?? '');
    $courseFilter = trim($query['course_id'] ?? '');
    $statusFilter = trim($query['status'] ?? '');
    $campusFilter = trim($query['campus'] ?? '');

    $where = [];
    $params = [];

    if ($search !== '') {
        $where[] = '(s.full_name LIKE :q1 OR s.student_no LIKE :q2 OR s.email LIKE :q3)';
        $like = '%' . $search . '%';
        $params['q1'] = $like;
        $params['q2'] = $like;
        $params['q3'] = $like;
    }

    if ($courseFilter !== '' && ctype_digit($courseFilter)) {
        $where[] = 's.course_id = :course_id';
        $params['course_id'] = (int)$courseFilter;
    }

    if ($statusFilter !== '' && in_array($statusFilter, $statuses, true)) {
        $where[] = 's.status = :status';
        $params['status'] = $statusFilter;
    }

    if ($campusFilter !== '' && in_array($campusFilter, $campuses, true)) {
        $where[] = 's.campus = :campus';
        $params['campus'] = $campusFilter;
    }

    $sql = 'SELECT s.id, s.student_no, s.full_name, s.email, s.course, s.year_level,
                   s.status, s.campus, s.school_year, s.semester, s.registration_date,
                   c.code AS course_code
            FROM students s
            LEFT JOIN courses c ON s.course_id = c.id';

    if (!empty($where)) {
        $sql .= ' WHERE ' . implode(' AND ', $where);
    }

    $sql .= ' ORDER BY s.registration_date DESC, s.id DESC';

    return [
        'sql'     => $sql,
        'params'  => $params,
        'filters' => [
            'q'         => $search,
            'course_id' => $courseFilter,
            'status'    => $statusFilter,
            'campus'    => $campusFilter,
        ],
    ];
}
