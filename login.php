<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

if (is_logged_in()) {
    header('Location: ' . role_home_url());
    exit;
}

$maxAttempts = 5;
$lockoutSeconds = 60;
$error = '';
$usernameInput = '';

/**
 * Check DB-backed login rate limit, falling back to session if table is missing.
 */
function check_login_lockout(PDO $pdo, string $identifier, string $ip): int
{
    try {
        $stmt = $pdo->prepare(
            'SELECT locked_until FROM login_attempts WHERE identifier = :id AND ip_address = :ip LIMIT 1'
        );
        $stmt->execute(['id' => $identifier, 'ip' => $ip]);
        $row = $stmt->fetch();
        if ($row && !empty($row['locked_until'])) {
            $remaining = strtotime($row['locked_until']) - time();
            if ($remaining > 0) {
                return $remaining;
            }
        }
    } catch (PDOException $e) {
        $attempts = $_SESSION['login_attempts'] ?? ['count' => 0, 'locked_until' => 0];
        $remaining = (int)$attempts['locked_until'] - time();
        if ($remaining > 0) {
            return $remaining;
        }
    }
    return 0;
}

/**
 * Record a failed login attempt in DB (with session fallback) and return lockout seconds if triggered.
 */
function record_failed_login(PDO $pdo, string $identifier, string $ip, int $maxAttempts, int $lockoutSeconds): int
{
    try {
        $stmt = $pdo->prepare(
            'SELECT failed_count FROM login_attempts WHERE identifier = :id AND ip_address = :ip LIMIT 1'
        );
        $stmt->execute(['id' => $identifier, 'ip' => $ip]);
        $row = $stmt->fetch();
        $count = ($row ? (int)$row['failed_count'] : 0) + 1;

        if ($count >= $maxAttempts) {
            $lockedUntil = date('Y-m-d H:i:s', time() + $lockoutSeconds);
            $upsert = $pdo->prepare(
                'INSERT INTO login_attempts (identifier, ip_address, failed_count, locked_until)
                 VALUES (:id, :ip, 0, :locked)
                 ON DUPLICATE KEY UPDATE failed_count = 0, locked_until = VALUES(locked_until)'
            );
            $upsert->execute(['id' => $identifier, 'ip' => $ip, 'locked' => $lockedUntil]);
            return $lockoutSeconds;
        }

        $upsert = $pdo->prepare(
            'INSERT INTO login_attempts (identifier, ip_address, failed_count, locked_until)
             VALUES (:id, :ip, :cnt, NULL)
             ON DUPLICATE KEY UPDATE failed_count = VALUES(failed_count), locked_until = NULL'
        );
        $upsert->execute(['id' => $identifier, 'ip' => $ip, 'cnt' => $count]);
        return 0;
    } catch (PDOException $e) {
        $attempts = $_SESSION['login_attempts'] ?? ['count' => 0, 'locked_until' => 0];
        $attempts['count'] = (int)$attempts['count'] + 1;
        $locked = 0;
        if ($attempts['count'] >= $maxAttempts) {
            $attempts['locked_until'] = time() + $lockoutSeconds;
            $attempts['count'] = 0;
            $locked = $lockoutSeconds;
        }
        $_SESSION['login_attempts'] = $attempts;
        return $locked;
    }
}

/**
 * Clear failed attempts after successful authentication.
 */
function clear_login_attempts(PDO $pdo, string $identifier, string $ip): void
{
    unset($_SESSION['login_attempts']);
    try {
        $del = $pdo->prepare('DELETE FROM login_attempts WHERE identifier = :id AND ip_address = :ip');
        $del->execute(['id' => $identifier, 'ip' => $ip]);
    } catch (PDOException $e) {
        // Ignore if table not yet migrated
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $usernameInput = trim($_POST['username'] ?? '');
    $passwordInput = $_POST['password'] ?? '';
    $token = $_POST['csrf_token'] ?? null;
    $identifierKey = strtolower($usernameInput !== '' ? $usernameInput : '_empty_');
    $ip = client_ip();

    $remainingLock = check_login_lockout($pdo, $identifierKey, $ip);

    if ($remainingLock > 0) {
        $error = "Too many failed login attempts. Please wait {$remainingLock} second(s) before trying again.";
    } elseif (!verify_csrf($token)) {
        $error = 'Invalid session token. Please try again.';
    } elseif ($usernameInput === '' || $passwordInput === '') {
        $error = 'Please enter both username and password.';
    } else {
        try {
            $stmt = $pdo->prepare(
                'SELECT id, username, full_name, email, password_hash, role, is_active, student_id
                 FROM users
                 WHERE username = :username
                 LIMIT 1'
            );
            $stmt->execute(['username' => $usernameInput]);
            $user = $stmt->fetch();

            if ($user && !(int)($user['is_active'] ?? 1)) {
                $error = 'This account is currently inactive. Please contact the Registrar.';
            } elseif ($user && password_verify($passwordInput, $user['password_hash'])) {
                clear_login_attempts($pdo, $identifierKey, $ip);
                session_regenerate_id(true);
                $_SESSION['user'] = [
                    'id'         => (int)$user['id'],
                    'username'   => $user['username'],
                    'full_name'  => $user['full_name'],
                    'email'      => $user['email'] ?? null,
                    'role'       => $user['role'],
                    'student_id' => $user['student_id'] !== null ? (int)$user['student_id'] : null,
                ];

                log_activity($pdo, 'LOGIN_SUCCESS', 'auth', (int)$user['id'], 'Signed in to WMSU Registrar Portal');
                set_flash('success', 'Welcome back, ' . $user['full_name'] . '.');
                header('Location: ' . role_home_url($user['role']));
                exit;
            } else {
                $triggered = record_failed_login($pdo, $identifierKey, $ip, $maxAttempts, $lockoutSeconds);
                if ($triggered > 0) {
                    $error = "Too many failed login attempts. Please wait {$triggered} seconds before trying again.";
                } else {
                    $error = 'Invalid username or password.';
                }

                log_activity(
                    $pdo,
                    'LOGIN_FAILED',
                    'auth',
                    $user ? (int)$user['id'] : null,
                    "Failed sign-in attempt for username '{$usernameInput}'"
                );
            }
        } catch (PDOException $e) {
            $error = 'Unable to verify credentials right now.';
        }
    }
}

render_header('Sign In', 'login');
?>

<section class="card card-narrow">
    <div class="card-header">
        <div>
            <h1>Sign In</h1>
            <p class="subtitle">For students and registrar staff. Use your portal username and password.</p>
        </div>
    </div>

    <?php if ($error !== ''): ?>
        <div class="alert alert-error" role="alert"><?= e($error) ?></div>
    <?php endif; ?>

    <form method="POST" action="login.php" novalidate>
        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

        <div class="form-group">
            <label for="username">Username</label>
            <input
                type="text"
                id="username"
                name="username"
                maxlength="50"
                autocapitalize="none"
                spellcheck="false"
                value="<?= e($usernameInput) ?>"
                autocomplete="username"
                required
                autofocus
            >
        </div>

        <div class="form-group">
            <label for="password">Password</label>
            <input
                type="password"
                id="password"
                name="password"
                autocomplete="current-password"
                required
            >
        </div>

        <button type="submit" class="btn btn-primary btn-block">Sign In</button>
    </form>

    <p class="helper-note">
        <a href="forgot_password.php">Forgot password?</a>
    </p>
    <p class="helper-note">
        New student applicant? <a href="register_account.php">Create a student account</a>
    </p>
</section>

<?php render_footer(); ?>
