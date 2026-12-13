<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

require_login();

$user = current_user();
$userId = (int)$user['id'];
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf($_POST['csrf_token'] ?? null)) {
        $errors[] = 'Invalid session token. Please refresh and try again.';
    } else {
        $currentPassword = $_POST['current_password'] ?? '';
        $newPassword = $_POST['new_password'] ?? '';
        $confirmPassword = $_POST['confirm_password'] ?? '';

        if ($currentPassword === '' || $newPassword === '' || $confirmPassword === '') {
            $errors[] = 'All password fields are required.';
        } elseif (strlen($newPassword) < 8) {
            $errors[] = 'New password must be at least 8 characters long.';
        } elseif ($newPassword !== $confirmPassword) {
            $errors[] = 'New password and confirmation do not match.';
        } elseif ($newPassword === $currentPassword) {
            $errors[] = 'New password must be different from your current password.';
        } else {
            try {
                $stmt = $pdo->prepare('SELECT password_hash FROM users WHERE id = :id LIMIT 1');
                $stmt->execute(['id' => $userId]);
                $row = $stmt->fetch();

                if (!$row || !password_verify($currentPassword, $row['password_hash'])) {
                    $errors[] = 'Current password is incorrect.';
                } else {
                    $upd = $pdo->prepare('UPDATE users SET password_hash = :hash WHERE id = :id');
                    $upd->execute([
                        'hash' => password_hash($newPassword, PASSWORD_DEFAULT),
                        'id'   => $userId,
                    ]);

                    session_regenerate_id(true);
                    log_activity($pdo, 'CHANGE_PASSWORD', 'user', $userId, "Changed own password for '{$user['username']}'");
                    set_flash('success', 'Your password has been updated.');
                    header('Location: ' . role_home_url());
                    exit;
                }
            } catch (PDOException $e) {
                $errors[] = 'Unable to change password right now.';
            }
        }
    }
}

render_header('Change Password', '');
?>

<section class="card card-narrow">
    <div class="card-header">
        <div>
            <h1>Change Password</h1>
            <p class="subtitle">Signed in as <code><?= e($user['username']) ?></code>.</p>
        </div>
        <a href="<?= e(role_home_url()) ?>" class="btn btn-secondary btn-sm">&larr; Dashboard</a>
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

    <form method="POST" action="change_password.php" novalidate>
        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

        <div class="form-group">
            <label for="current_password">Current Password</label>
            <input type="password" id="current_password" name="current_password" autocomplete="current-password" required>
        </div>

        <div class="form-group">
            <label for="new_password">New Password (min. 8 characters)</label>
            <input type="password" id="new_password" name="new_password" autocomplete="new-password" required>
        </div>

        <div class="form-group">
            <label for="confirm_password">Confirm New Password</label>
            <input type="password" id="confirm_password" name="confirm_password" autocomplete="new-password" required>
        </div>

        <button type="submit" class="btn btn-primary btn-block">Update Password</button>
    </form>
</section>

<?php render_footer(); ?>
