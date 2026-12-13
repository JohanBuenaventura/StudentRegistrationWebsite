<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

$token = trim((string)($_GET['token'] ?? $_POST['token'] ?? ''));
$errors = [];
$resetRecord = null;

if ($token !== '' && preg_match('/^[a-f0-9]{32,64}$/i', $token)) {
    try {
        $tokenHash = hash('sha256', $token);
        $stmt = $pdo->prepare(
            'SELECT pr.id, pr.user_id, pr.expires_at, u.username, u.full_name
             FROM password_resets pr
             INNER JOIN users u ON pr.user_id = u.id
             WHERE pr.token_hash = :hash
               AND pr.used_at IS NULL
               AND pr.expires_at > NOW()
               AND u.is_active = 1
             LIMIT 1'
        );
        $stmt->execute(['hash' => $tokenHash]);
        $resetRecord = $stmt->fetch() ?: null;
    } catch (PDOException $e) {
        $resetRecord = null;
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf($_POST['csrf_token'] ?? null)) {
        $errors[] = 'Invalid session token. Please refresh and try again.';
    } elseif (!$resetRecord) {
        $errors[] = 'This password reset link is invalid or has expired.';
    } else {
        $newPassword = $_POST['new_password'] ?? '';
        $confirmPassword = $_POST['confirm_password'] ?? '';

        if (strlen($newPassword) < 8) {
            $errors[] = 'Password must be at least 8 characters long.';
        } elseif ($newPassword !== $confirmPassword) {
            $errors[] = 'Password and confirmation do not match.';
        } else {
            try {
                $pdo->beginTransaction();
                $updUser = $pdo->prepare('UPDATE users SET password_hash = :hash WHERE id = :uid');
                $updUser->execute([
                    'hash' => password_hash($newPassword, PASSWORD_DEFAULT),
                    'uid'  => (int)$resetRecord['user_id'],
                ]);

                $markUsed = $pdo->prepare('UPDATE password_resets SET used_at = NOW() WHERE user_id = :uid AND used_at IS NULL');
                $markUsed->execute(['uid' => (int)$resetRecord['user_id']]);
                $pdo->commit();

                log_activity(
                    $pdo,
                    'PASSWORD_RESET_COMPLETED',
                    'user',
                    (int)$resetRecord['user_id'],
                    "Completed password reset for '{$resetRecord['username']}'"
                );

                set_flash('success', 'Your password has been updated. You can now sign in.');
                header('Location: login.php');
                exit;
            } catch (PDOException $e) {
                if ($pdo->inTransaction()) {
                    $pdo->rollBack();
                }
                $errors[] = 'Unable to reset password right now.';
            }
        }
    }
}

render_header('Reset Password', 'login');
?>

<section class="card card-narrow">
    <div class="card-header">
        <div>
            <h1>Reset Password</h1>
            <p class="subtitle">Choose a new password for your portal account.</p>
        </div>
    </div>

    <?php if (!empty($errors)): ?>
        <div class="alert alert-error" role="alert">
            <ul class="error-list">
                <?php foreach ($errors as $err): ?>
                    <li><?= e($err) ?></li>
                <?php endforeach; ?>
            </ul>
        </div>
    <?php endif; ?>

    <?php if (!$resetRecord): ?>
        <div class="alert alert-error">
            This password reset link is invalid, already used, or expired. Request a new link from an administrator.
        </div>
        <p class="helper-note"><a href="forgot_password.php">Request another reset</a> &middot; <a href="login.php">Back to Sign In</a></p>
    <?php else: ?>
        <p class="subtitle" style="margin-bottom:1rem;">
            Resetting password for <strong><?= e($resetRecord['full_name']) ?></strong> (<code><?= e($resetRecord['username']) ?></code>).
        </p>

        <form method="POST" action="reset_password.php" novalidate>
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
            <input type="hidden" name="token" value="<?= e($token) ?>">

            <div class="form-group">
                <label for="new_password">New Password (min. 8 characters)</label>
                <input type="password" id="new_password" name="new_password" autocomplete="new-password" required autofocus>
            </div>

            <div class="form-group">
                <label for="confirm_password">Confirm New Password</label>
                <input type="password" id="confirm_password" name="confirm_password" autocomplete="new-password" required>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Save New Password</button>
        </form>
    <?php endif; ?>
</section>

<?php render_footer(); ?>
