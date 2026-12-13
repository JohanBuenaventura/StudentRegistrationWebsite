<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

$code = trim((string)($_GET['code'] ?? ''));
$record = null;
$checked = ($code !== '');

if ($checked && preg_match('/^[A-Za-z0-9\-]{8,64}$/', $code)) {
    try {
        $stmt = $pdo->prepare(
            "SELECT a.reference_no, a.full_name, a.classification, a.school_year, a.semester, a.campus,
                    a.year_level, a.approved_at, a.reviewed_at,
                    c.code AS course_code, c.name AS course_name,
                    s.student_no AS official_student_no
             FROM applications a
             LEFT JOIN courses c ON a.course_id = c.id
             LEFT JOIN students s ON a.approved_student_id = s.id
             WHERE a.cor_token = :code AND a.status = 'Approved'
             LIMIT 1"
        );
        $stmt->execute(['code' => $code]);
        $record = $stmt->fetch() ?: null;
    } catch (PDOException $e) {
        $record = null;
    }
}

render_header('Verify Registration Certificate', '');
?>

<section class="card card-medium">
    <div class="card-header">
        <div>
            <h1>Verify Certificate of Registration</h1>
            <p class="subtitle">Check whether a WMSU Certificate of Registration verification code is authentic.</p>
        </div>
    </div>

    <form method="GET" action="verify.php" class="filter-bar">
        <div class="filter-field filter-search">
            <label for="code" class="sr-only">Verification Code</label>
            <input type="text" id="code" name="code" maxlength="64" placeholder="Enter verification code..." value="<?= e($code) ?>" required>
        </div>
        <div class="filter-actions">
            <button type="submit" class="btn btn-primary btn-sm">Verify Code</button>
        </div>
    </form>

    <?php if ($checked): ?>
        <?php if ($record): ?>
            <div class="alert alert-success" role="status">
                <strong>Valid Certificate:</strong> This registration record is officially enrolled in the WMSU Registrar Portal.
            </div>
            <div class="review-grid">
                <div class="review-item">
                    <span class="review-label">Student Name</span>
                    <strong><?= e($record['full_name']) ?></strong>
                </div>
                <div class="review-item">
                    <span class="review-label">Official Student No.</span>
                    <strong><code><?= e($record['official_student_no'] ?: 'Assigned') ?></code></strong>
                </div>
                <div class="review-item">
                    <span class="review-label">Program &amp; Year</span>
                    <strong><?= e(($record['course_code'] ? $record['course_code'] . ' — ' : '') . ($record['course_name'] ?? '') . ' (Year ' . (int)$record['year_level'] . ')') ?></strong>
                </div>
                <div class="review-item">
                    <span class="review-label">Term &amp; Campus</span>
                    <strong><?= e($record['school_year'] . ' · ' . $record['semester'] . ' · ' . $record['campus']) ?></strong>
                </div>
                <div class="review-item">
                    <span class="review-label">Reference No.</span>
                    <strong><code><?= e($record['reference_no']) ?></code></strong>
                </div>
                <div class="review-item">
                    <span class="review-label">Date Approved</span>
                    <strong><?= ($record['approved_at'] ?? $record['reviewed_at']) ? e(date('F j, Y', strtotime($record['approved_at'] ?? $record['reviewed_at']))) : '—' ?></strong>
                </div>
            </div>
        <?php else: ?>
            <div class="alert alert-error" role="alert">
                <strong>Not Found:</strong> No approved registration matches that verification code.
            </div>
        <?php endif; ?>
    <?php endif; ?>
</section>

<?php render_footer(); ?>
