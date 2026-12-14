<?php
require_once __DIR__ . '/auth.php';

/**
 * Return a crisp 16x16 inline SVG icon for sidebar navigation items.
 */
function render_nav_icon(string $name): string
{
    $icons = [
        'dashboard'     => '<rect x="3" y="3" width="7" height="9" rx="1"/><rect x="14" y="3" width="7" height="5" rx="1"/><rect x="14" y="12" width="7" height="9" rx="1"/><rect x="3" y="16" width="7" height="5" rx="1"/>',
        'applications'  => '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="8" y1="13" x2="16" y2="13"/><line x1="8" y1="17" x2="13" y2="17"/>',
        'register'      => '<path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/>',
        'students'      => '<path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>',
        'courses'       => '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/>',
        'reports'       => '<line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/>',
        'notifications' => '<path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/>',
        'logs'          => '<polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>',
        'users'         => '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
        'settings'      => '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09a1.65 1.65 0 0 0 1.51-1 1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9c.26.6.85 1 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>',
        'requirements'  => '<path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/>',
        'profile'       => '<path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/>',
        'help'          => '<circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
        'login'         => '<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/>',
        'signup'        => '<path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/>',
    ];
    $body = $icons[$name] ?? '<circle cx="12" cy="12" r="4"/>';

    return '<svg class="nav-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' . $body . '</svg>';
}

/**
 * Render a single sidebar navigation link with icon and optional badge.
 */
function render_nav_item(string $href, string $icon, string $label, bool $isActive, int $badge = 0): string
{
    $activeClass = $isActive ? ' active' : '';
    $badgeHtml = $badge > 0 ? '<span class="notif-count">' . $badge . '</span>' : '';

    return '<a href="' . e($href) . '" class="nav-link' . $activeClass . '">'
        . '<span class="nav-link-content">' . render_nav_icon($icon) . '<span>' . e($label) . '</span></span>'
        . $badgeHtml
        . '</a>';
}

/**
 * Render the shared page header, role-aware sidebar navigation, and flash banner.
 */
function render_header(string $pageTitle, string $activeNav = ''): void
{
    global $pdo;
    $user = current_user();
    $flash = get_flash();
    $base = base_path_prefix();
    $role = $user['role'] ?? '';
    $homeHref = $base . ($role === 'student' ? 'student/dashboard.php' : ($role !== '' ? 'registrar/dashboard.php' : 'login.php'));
    $unreadNotifs = 0;

    if ($user && isset($pdo) && $pdo instanceof PDO) {
        try {
            $nStmt = $pdo->prepare('SELECT COUNT(*) FROM notifications WHERE user_id = :uid AND is_read = 0');
            $nStmt->execute(['uid' => (int)$user['id']]);
            $unreadNotifs = (int)$nStmt->fetchColumn();
        } catch (PDOException $e) {
            $unreadNotifs = 0;
        }
    }
    ?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script>document.documentElement.className += ' js';</script>
    <title><?= e($pageTitle) ?> — WMSU Office of the University Registrar</title>
    <link rel="stylesheet" href="<?= e($base) ?>style.css">
    <script src="<?= e($base) ?>ui.js" defer></script>
</head>
<body data-role="<?= e($role) ?>" class="has-sidebar">
    <a class="skip-link" href="#main">Skip to main content</a>

    <header class="mobile-header">
        <a href="<?= e($homeHref) ?>" class="brand">
            <span class="brand-mark">WMSU</span>
            <span class="brand-text">
                <span>WMSU Registrar Portal</span>
                <small class="brand-sub">Zamboanga City</small>
            </span>
        </a>
        <button type="button" class="nav-toggle" aria-expanded="false" aria-controls="site-nav">
            <span class="nav-toggle-bars" aria-hidden="true"></span>
            <span>Menu</span>
        </button>
    </header>

    <div class="sidebar-backdrop" data-sidebar-backdrop hidden></div>

    <div class="app-shell">
        <aside class="sidebar" id="site-nav" aria-label="Sidebar">
            <div class="sidebar-header">
                <a href="<?= e($homeHref) ?>" class="brand">
                    <span class="brand-mark">WMSU</span>
                    <span class="brand-text">
                        <span>WMSU Registrar Portal</span>
                        <small class="brand-sub">Zamboanga City</small>
                    </span>
                </a>
                <button type="button" class="sidebar-close" aria-label="Close navigation menu">&times;</button>
            </div>

            <nav class="nav-links" aria-label="Primary navigation">
                <?php if ($role === 'student'): ?>
                    <div class="nav-section-label">Student Portal</div>
                    <?= render_nav_item($base . 'student/dashboard.php', 'dashboard', 'Dashboard', $activeNav === 'student_dashboard') ?>
                    <?= render_nav_item($base . 'student/apply.php', 'register', 'My Registration', $activeNav === 'student_apply') ?>
                    <?= render_nav_item($base . 'student/requirements.php', 'requirements', 'Requirements', $activeNav === 'student_requirements') ?>
                    <?= render_nav_item($base . 'notifications.php', 'notifications', 'Notifications', $activeNav === 'notifications', $unreadNotifs) ?>

                    <div class="nav-section-label">Account</div>
                    <?= render_nav_item($base . 'student/profile.php', 'profile', 'My Profile', $activeNav === 'student_profile') ?>
                    <?= render_nav_item($base . 'help.php', 'help', 'Help', $activeNav === 'help') ?>
                <?php elseif (in_array($role, ['admin', 'registrar'], true)): ?>
                    <div class="nav-section-label">Overview</div>
                    <?= render_nav_item($base . 'registrar/dashboard.php', 'dashboard', 'Dashboard', $activeNav === 'registrar_dashboard') ?>
                    <?= render_nav_item($base . 'registrar/applications.php', 'applications', 'Applications', $activeNav === 'registrar_applications') ?>
                    <?= render_nav_item($base . 'index.php', 'register', 'Register Student', $activeNav === 'register') ?>
                    <?= render_nav_item($base . 'view_students.php', 'students', 'Students', $activeNav === 'students') ?>

                    <div class="nav-section-label">Records &amp; Reports</div>
                    <?= render_nav_item($base . 'courses.php', 'courses', 'Courses', $activeNav === 'courses') ?>
                    <?= render_nav_item($base . 'reports.php', 'reports', 'Reports', $activeNav === 'reports') ?>
                    <?= render_nav_item($base . 'notifications.php', 'notifications', 'Notifications', $activeNav === 'notifications', $unreadNotifs) ?>
                    <?= render_nav_item($base . 'logs.php', 'logs', 'Audit Logs', $activeNav === 'logs') ?>

                    <?php if ($role === 'admin'): ?>
                        <div class="nav-section-label">Administration</div>
                        <?= render_nav_item($base . 'admin/users.php', 'users', 'Users', $activeNav === 'admin_users') ?>
                        <?= render_nav_item($base . 'admin/settings.php', 'settings', 'Settings', $activeNav === 'admin_settings') ?>
                    <?php endif; ?>

                    <div class="nav-section-label">Support</div>
                    <?= render_nav_item($base . 'help.php', 'help', 'Help', $activeNav === 'help') ?>
                <?php else: ?>
                    <div class="nav-section-label">Portal Access</div>
                    <?= render_nav_item($base . 'login.php', 'login', 'Sign In', $activeNav === 'login') ?>
                    <?= render_nav_item($base . 'register_account.php', 'signup', 'Student Sign Up', $activeNav === 'signup') ?>
                    <?= render_nav_item($base . 'help.php', 'help', 'Help', $activeNav === 'help') ?>
                <?php endif; ?>
            </nav>

            <div class="nav-user">
                <?php if ($user): ?>
                    <?php $userInitial = strtoupper(substr(trim((string)$user['full_name']), 0, 1) ?: 'U'); ?>
                    <div class="user-card">
                        <span class="user-avatar" aria-hidden="true"><?= e($userInitial) ?></span>
                        <div class="user-meta">
                            <span class="user-name"><?= e($user['full_name']) ?></span>
                            <small class="user-role"><?= e($user['role']) ?></small>
                        </div>
                    </div>
                    <form method="POST" action="<?= e($base) ?>logout.php" class="sidebar-logout-form">
                        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                        <button type="submit" class="btn btn-secondary btn-sm btn-block">Sign Out</button>
                    </form>
                <?php else: ?>
                    <a href="<?= e($base) ?>login.php" class="btn btn-primary btn-sm btn-block">Sign In</a>
                <?php endif; ?>
            </div>
        </aside>

        <div class="app-content">
            <main class="page-wrapper" id="main" tabindex="-1">
                <?php if ($flash): ?>
                    <div class="alert alert-<?= $flash['type'] === 'success' ? 'success' : 'error' ?>" role="status">
                        <?= e($flash['message']) ?>
                    </div>
                <?php endif; ?>
    <?php
}

/**
 * Render the shared page footer and close the sidebar layout shell.
 */
function render_footer(): void
{
    ?>
            </main>
            <footer class="site-footer">
                <p>Western Mindanao State University &middot; Office of the University Registrar &middot; Zamboanga City</p>
            </footer>
        </div>
    </div>
</body>
</html>
    <?php
}
