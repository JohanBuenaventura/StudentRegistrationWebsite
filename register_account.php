<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

if (is_logged_in()) {
    header('Location: ' . role_home_url());
    exit;
}

$formData = [
    'full_name'       => '',
    'email'           => '',
    'username'        => '',
    'privacy_consent' => false,
];
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf($_POST['csrf_token'] ?? null)) {
        $errors[] = 'Invalid session token. Please refresh and try again.';
    }

    $formData['full_name']       = trim($_POST['full_name'] ?? '');
    $formData['email']           = trim($_POST['email'] ?? '');
    $formData['username']        = trim($_POST['username'] ?? '');
    $formData['privacy_consent'] = !empty($_POST['privacy_consent']);
    $password                    = $_POST['password'] ?? '';
    $confirmPassword             = $_POST['confirm_password'] ?? '';

    if ($formData['full_name'] === '' || utf8_len($formData['full_name']) > 100) {
        $errors[] = 'Full name is required (max 100 characters).';
    }
    if (!filter_var($formData['email'], FILTER_VALIDATE_EMAIL) || utf8_len($formData['email']) > 100) {
        $errors[] = 'Please provide a valid email address (max 100 characters).';
    }
    if (!preg_match('/^[A-Za-z0-9_.\-]{3,50}$/', $formData['username'])) {
        $errors[] = 'Username must be 3-50 characters (letters, numbers, dot, underscore, or hyphen).';
    }
    if (strlen($password) < 8) {
        $errors[] = 'Password must be at least 8 characters long.';
    }
    if ($password !== $confirmPassword) {
        $errors[] = 'Password and confirmation do not match.';
    }
    if (!$formData['privacy_consent']) {
        $errors[] = 'You must agree to the WMSU privacy notice before creating an account.';
    }

    if (empty($errors)) {
        try {
            $dupStmt = $pdo->prepare(
                'SELECT username, email FROM users WHERE username = :username OR email = :email LIMIT 1'
            );
            $dupStmt->execute([
                'username' => $formData['username'],
                'email'    => $formData['email'],
            ]);
            $existing = $dupStmt->fetch();

            if ($existing) {
                if (strcasecmp((string)$existing['username'], $formData['username']) === 0) {
                    $errors[] = 'That username is already taken.';
                }
                if ($existing['email'] !== null && strcasecmp((string)$existing['email'], $formData['email']) === 0) {
                    $errors[] = 'An account with that email address already exists.';
                }
            } else {
                $hash = password_hash($password, PASSWORD_DEFAULT);
                $insertStmt = $pdo->prepare(
                    "INSERT INTO users (username, full_name, email, password_hash, role, is_active, student_id, privacy_consent_at)
                     VALUES (:username, :full_name, :email, :password_hash, 'student', 1, NULL, NOW())"
                );
                $insertStmt->execute([
                    'username'      => $formData['username'],
                    'full_name'     => $formData['full_name'],
                    'email'         => $formData['email'],
                    'password_hash' => $hash,
                ]);

                $newUserId = (int)$pdo->lastInsertId();
                log_activity(
                    $pdo,
                    'REGISTER_STUDENT_ACCOUNT',
                    'user',
                    $newUserId,
                    "Created student portal account '{$formData['username']}'"
                );

                set_flash('success', 'Student account created! You can now sign in and submit your registration application.');
                header('Location: login.php');
                exit;
            }
        } catch (PDOException $e) {
            $errors[] = 'Unable to create account right now. Ensure the database migration has been applied.';
        }
    }
}

render_header('Student Sign Up', 'signup');
?>

<section class="card card-narrow">
    <div class="card-header">
        <div>
            <h1>Create Student Account</h1>
            <p class="subtitle">Sign up to complete your WMSU online registration application.</p>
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

    <form method="POST" action="register_account.php" novalidate>
        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

        <div class="form-group">
            <label for="full_name">Full Name</label>
            <input
                type="text"
                id="full_name"
                name="full_name"
                maxlength="100"
                autocomplete="name"
                placeholder="e.g. Juan Dela Cruz"
                value="<?= e($formData['full_name']) ?>"
                required
                autofocus
            >
        </div>

        <div class="form-group">
            <label for="email">Email Address</label>
            <input
                type="email"
                id="email"
                name="email"
                maxlength="100"
                autocomplete="email"
                placeholder="student@wmsu.edu.ph"
                value="<?= e($formData['email']) ?>"
                required
            >
        </div>

        <div class="form-group">
            <label for="username">Username</label>
            <input
                type="text"
                id="username"
                name="username"
                maxlength="50"
                autocapitalize="none"
                spellcheck="false"
                placeholder="e.g. juan.delacruz"
                value="<?= e($formData['username']) ?>"
                autocomplete="username"
                required
            >
        </div>

        <div class="form-group">
            <label for="password">Password (min. 8 characters)</label>
            <input
                type="password"
                id="password"
                name="password"
                autocomplete="new-password"
                required
            >
        </div>

        <div class="form-group">
            <label for="confirm_password">Confirm Password</label>
            <input
                type="password"
                id="confirm_password"
                name="confirm_password"
                autocomplete="new-password"
                required
            >
        </div>

        <div class="form-group consent-box">
            <label class="checkbox-row consent-row" for="privacy_consent">
                <input type="checkbox" id="privacy_consent" name="privacy_consent" value="1" <?= !empty($formData['privacy_consent']) ? 'checked' : '' ?> data-consent-required aria-describedby="privacy_consent_error">
                <span>I agree that WMSU may collect and use my personal information for my registration and enrollment, as explained in the <a href="help.php#privacy" target="_blank" rel="noopener">privacy notice</a> (Data Privacy Act of 2012).</span>
            </label>
            <p class="consent-error" id="privacy_consent_error" data-consent-error hidden>Please tick the box above to agree before you continue.</p>
        </div>

        <button type="submit" class="btn btn-primary btn-block">Create Account</button>
    </form>

    <p class="helper-note">
        Already have an account? <a href="login.php">Sign in here</a>
    </p>
</section>

<?php render_footer(); ?>
