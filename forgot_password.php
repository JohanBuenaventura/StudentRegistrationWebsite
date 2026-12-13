<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

if (is_logged_in()) {
    header('Location: ' . role_home_url());
    exit;
}

$submitted = false;
$error = '';
$lookupInput = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $lookupInput = trim($_POST['identifier'] ?? '');
    if (!verify_csrf($_POST['csrf_token'] ?? null)) {
        $error = 'Invalid session token. Please try again.';
    } elseif ($lookupInput === '' || utf8_len($lookupInput) > 100) {
        $error = 'Please enter your username or email address.';
    } else {
        $submitted = true;
        try {
            $stmt = $pdo->prepare(
                'SELECT id, username FROM users WHERE (username = :u OR email = :e) AND is_active = 1 LIMIT 1'
            );
            $stmt->execute(['u' => $lookupInput, 'e' => $lookupInput]);
            $user = $stmt->fetch();

            if ($user) {
                $ins = $pdo->prepare(
                    'INSERT INTO password_resets (user_id, token_hash, expires_at)
                     VALUES (:uid, NULL, NULL)'
                );
                $ins->execute(['uid' => (int)$user['id']]);
                log_activity($pdo, 'PASSWORD_RESET_REQUEST', 'user', (int)$user['id'], "Password reset requested for '{$user['username']}'");
            }
        } catch (PDOException $e) {
            // Keep response neutral even if password_resets table is unavailable
        }
    }
}

render_header('Forgot Password', 'login');
?>

<section class="card card-narrow">
    <div class="card-header">
        <div>
            <h1>Forgot Password</h1>
            <p class="subtitle">Request a password reset through the Registrar Admin.</p>
        </div>
    </div>

    <?php if ($error !== ''): ?>
        <div class="alert alert-error" role="alert"><?= e($error) ?></div>
    <?php elseif ($submitted): ?>
        <div class="alert alert-success" role="status">
            If a matching active account exists, a reset request has been recorded. Contact an administrator or the Office of the University Registrar to receive your one-time reset link.
        </div>
    <?php endif; ?>

    <form method="POST" action="forgot_password.php" novalidate>
        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

        <div class="form-group">
            <label for="identifier">Username or Email Address</label>
            <input
                type="text"
                id="identifier"
                name="identifier"
                maxlength="100"
                value="<?= e($lookupInput) ?>"
                required
                autofocus
            >
        </div>

        <button type="submit" class="btn btn-primary btn-block">Request Reset</button>
    </form>

    <p class="helper-note">
        <a href="login.php">&larr; Back to Sign In</a>
    </p>
</section>

<?php render_footer(); ?>
