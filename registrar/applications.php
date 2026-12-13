<?php
require_once __DIR__ . '/../db_config.php';
require_once __DIR__ . '/../includes/layout.php';

require_role('admin', 'registrar');

$staffUser = current_user();
$staffId = (int)$staffUser['id'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verify_csrf($_POST['csrf_token'] ?? null)) {
        set_flash('error', 'Invalid session token.');
        header('Location: applications.php');
        exit;
    }

    $action = $_POST['claim_action'] ?? '';
    $targetAppId = filter_input(INPUT_POST, 'application_id', FILTER_VALIDATE_INT);

    if ($targetAppId && $targetAppId > 0 && in_array($action, ['claim', 'release'], true)) {
        try {
            $appLookup = $pdo->prepare('SELECT id, reference_no, status, claimed_by FROM applications WHERE id = :id LIMIT 1');
            $appLookup->execute(['id' => $targetAppId]);
            $appRow = $appLookup->fetch();

            if ($appRow && in_array($appRow['status'], ['Submitted', 'Under Review', 'Requires Correction'], true)) {
                if ($action === 'claim') {
                    $upd = $pdo->prepare(
                        'UPDATE applications SET claimed_by = :uid, claimed_at = NOW() WHERE id = :id'
                    );
                    $upd->execute(['uid' => $staffId, 'id' => $targetAppId]);
                    log_activity($pdo, 'CLAIM_APPLICATION', 'application', $targetAppId, "Claimed {$appRow['reference_no']}");
                    set_flash('success', "Claimed {$appRow['reference_no']}.");
                } else {
                    $upd = $pdo->prepare(
                        'UPDATE applications SET claimed_by = NULL, claimed_at = NULL WHERE id = :id'
                    );
                    $upd->execute(['id' => $targetAppId]);
                    log_activity($pdo, 'RELEASE_APPLICATION', 'application', $targetAppId, "Released {$appRow['reference_no']}");
                    set_flash('success', "Released {$appRow['reference_no']}.");
                }
            }
        } catch (PDOException $e) {
            set_flash('error', 'Unable to update claim status. Ensure migration 002 has been applied.');
        }
    }

    $redirectQs = trim((string)($_POST['return_qs'] ?? ''));
    header('Location: applications.php' . ($redirectQs !== '' ? '?' . $redirectQs : ''));
    exit;
}

$courses = fetch_courses($pdo);
$statuses = allowed_application_statuses();
$campuses = allowed_campuses();

$search = trim($_GET['q'] ?? '');
$statusFilter = trim($_GET['status'] ?? '');
$courseFilter = trim($_GET['course_id'] ?? '');
$campusFilter = trim($_GET['campus'] ?? '');
$claimedFilter = trim($_GET['claimed'] ?? '');

$baseWhere = [];
$baseParams = [];

if ($search !== '') {
    $baseWhere[] = '(a.reference_no LIKE :q1 OR a.full_name LIKE :q2 OR a.email LIKE :q3 OR a.student_no LIKE :q4)';
    $like = '%' . $search . '%';
    $baseParams['q1'] = $like;
    $baseParams['q2'] = $like;
    $baseParams['q3'] = $like;
    $baseParams['q4'] = $like;
}
if ($courseFilter !== '' && ctype_digit($courseFilter)) {
    $baseWhere[] = 'a.course_id = :course_id';
    $baseParams['course_id'] = (int)$courseFilter;
}
if ($campusFilter !== '' && in_array($campusFilter, $campuses, true)) {
    $baseWhere[] = 'a.campus = :campus';
    $baseParams['campus'] = $campusFilter;
}
if ($claimedFilter === 'me') {
    $baseWhere[] = 'a.claimed_by = :claimed_me';
    $baseParams['claimed_me'] = $staffId;
}

$where = $baseWhere;
$params = $baseParams;
if ($statusFilter !== '' && in_array($statusFilter, $statuses, true)) {
    $where[] = 'a.status = :status';
    $params['status'] = $statusFilter;
}

$sql = 'SELECT a.id, a.reference_no, a.classification, a.student_no, a.full_name, a.email,
               a.school_year, a.semester, a.campus, a.year_level, a.status, a.submitted_at,
               a.claimed_by, claimer.full_name AS claimer_name,
               c.code AS course_code, c.name AS course_name
        FROM applications a
        LEFT JOIN courses c ON a.course_id = c.id
        LEFT JOIN users claimer ON a.claimed_by = claimer.id';

if (!empty($where)) {
    $sql .= ' WHERE ' . implode(' AND ', $where);
}

$sql .= ' ORDER BY FIELD(a.status, "Submitted", "Under Review", "Requires Correction", "Approved", "Rejected", "Draft"), a.updated_at DESC';

$applications = [];
$statusCounts = [];
$totalMatchingAllStatuses = 0;
$queryError = '';

try {
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $applications = $stmt->fetchAll();

    $cntSql = 'SELECT a.status, COUNT(*) AS cnt FROM applications a';
    if (!empty($baseWhere)) {
        $cntSql .= ' WHERE ' . implode(' AND ', $baseWhere);
    }
    $cntSql .= ' GROUP BY a.status';
    $cntStmt = $pdo->prepare($cntSql);
    $cntStmt->execute($baseParams);
    foreach ($cntStmt->fetchAll() as $row) {
        $statusCounts[$row['status']] = (int)$row['cnt'];
        $totalMatchingAllStatuses += (int)$row['cnt'];
    }
} catch (PDOException $e) {
    $queryError = 'Unable to load applications. Verify database migrations have been applied.';
}

$currentQs = http_build_query(array_filter([
    'q'         => $search,
    'status'    => $statusFilter,
    'course_id' => $courseFilter,
    'campus'    => $campusFilter,
    'claimed'   => $claimedFilter,
], static fn ($v) => $v !== ''));

render_header('Applications Queue', 'registrar_applications');
?>

<section class="card">
    <div class="card-header">
        <div>
            <h1>Online Applications</h1>
            <p class="subtitle">Showing <?= count($applications) ?> application<?= count($applications) === 1 ? '' : 's' ?>.</p>
        </div>
        <a href="dashboard.php" class="btn btn-secondary btn-sm">&larr; Dashboard</a>
    </div>

    <?php
    $chipStatuses = array_values(array_intersect(['Submitted', 'Under Review', 'Requires Correction', 'Approved', 'Rejected', 'Draft'], $statuses));
    $chipLink = static function (string $status) use ($search, $courseFilter, $campusFilter, $claimedFilter): string {
        $query = array_filter(
            ['q' => $search, 'status' => $status, 'course_id' => $courseFilter, 'campus' => $campusFilter, 'claimed' => $claimedFilter],
            static fn ($value) => $value !== ''
        );
        return 'applications.php' . ($query ? '?' . http_build_query($query) : '');
    };
    ?>
    <nav class="status-chips" aria-label="Show applications by status">
        <a href="<?= e($chipLink('')) ?>" class="status-chip<?= $statusFilter === '' ? ' is-active' : '' ?>"<?= $statusFilter === '' ? ' aria-current="true"' : '' ?>>
            All (<?= $totalMatchingAllStatuses ?>)
        </a>
        <?php foreach ($chipStatuses as $st): ?>
            <a href="<?= e($chipLink($st)) ?>" class="status-chip<?= $st === $statusFilter ? ' is-active' : '' ?>"<?= $st === $statusFilter ? ' aria-current="true"' : '' ?>>
                <span class="status-chip-dot" data-status="<?= e($st) ?>" aria-hidden="true"></span><?= e($st) ?> (<?= (int)($statusCounts[$st] ?? 0) ?>)
            </a>
        <?php endforeach; ?>
    </nav>

    <form method="GET" action="applications.php" class="filter-bar">
        <div class="filter-field filter-search">
            <label for="q" class="sr-only">Search applications</label>
            <input type="search" id="q" name="q" placeholder="Search reference no., name, email, or student no..." value="<?= e($search) ?>">
        </div>

        <div class="filter-field">
            <label for="status" class="sr-only">Filter by status</label>
            <select id="status" name="status">
                <option value="">All Statuses</option>
                <?php foreach ($statuses as $st): ?>
                    <option value="<?= e($st) ?>" <?= $st === $statusFilter ? 'selected' : '' ?>><?= e($st) ?></option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-field">
            <label for="course_id" class="sr-only">Filter by course</label>
            <select id="course_id" name="course_id">
                <option value="">All Courses</option>
                <?php foreach ($courses as $course): ?>
                    <option value="<?= (int)$course['id'] ?>" <?= (string)$course['id'] === $courseFilter ? 'selected' : '' ?>>
                        <?= e($course['code'] . ' — ' . $course['name']) ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-field">
            <label for="campus" class="sr-only">Filter by campus</label>
            <select id="campus" name="campus">
                <option value="">All Campuses</option>
                <?php foreach ($campuses as $c): ?>
                    <option value="<?= e($c) ?>" <?= $c === $campusFilter ? 'selected' : '' ?>><?= e($c) ?></option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-field">
            <label for="claimed" class="sr-only">Filter by claim</label>
            <select id="claimed" name="claimed">
                <option value="">All Assignees</option>
                <option value="me" <?= $claimedFilter === 'me' ? 'selected' : '' ?>>Claimed by me</option>
            </select>
        </div>

        <div class="filter-actions">
            <button type="submit" class="btn btn-primary btn-sm">Filter</button>
            <?php if ($search !== '' || $statusFilter !== '' || $courseFilter !== '' || $campusFilter !== '' || $claimedFilter !== ''): ?>
                <a href="applications.php" class="btn btn-secondary btn-sm">Reset</a>
            <?php endif; ?>
        </div>
    </form>

    <?php if ($queryError !== ''): ?>
        <div class="alert alert-error" role="alert"><?= e($queryError) ?></div>
    <?php elseif (count($applications) === 0): ?>
        <div class="empty-state">
            <p>No applications match your current filters.</p>
        </div>
    <?php else: ?>
        <div class="table-responsive">
            <table>
                <thead>
                    <tr>
                        <th>Reference No.</th>
                        <th>Applicant</th>
                        <th>Type</th>
                        <th>Program</th>
                        <th>Term &amp; Campus</th>
                        <th>Status</th>
                        <th>Claimed By</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($applications as $app): ?>
                        <?php $canClaim = in_array($app['status'], ['Submitted', 'Under Review', 'Requires Correction'], true); ?>
                        <tr>
                            <td><code><?= e($app['reference_no']) ?></code></td>
                            <td>
                                <strong><?= e($app['full_name']) ?></strong><br>
                                <small class="text-muted-link"><?= e($app['email']) ?></small>
                            </td>
                            <td><?= e($app['classification']) ?></td>
                            <td><?= e($app['course_code'] ?? '—') ?> (Yr <?= (int)$app['year_level'] ?>)</td>
                            <td><?= e($app['school_year'] . ' · ' . $app['semester'] . ' · ' . $app['campus']) ?></td>
                            <td>
                                <span class="badge <?= e(app_status_badge_class($app['status'])) ?>" data-status="<?= e($app['status']) ?>">
                                    <?= e($app['status']) ?>
                                </span>
                            </td>
                            <td>
                                <?php if (!empty($app['claimed_by'])): ?>
                                    <span class="badge badge-action">
                                        <?= (int)$app['claimed_by'] === $staffId ? 'You' : e($app['claimer_name'] ?? 'Staff') ?>
                                    </span>
                                <?php else: ?>
                                    <span class="text-muted-link">Unclaimed</span>
                                <?php endif; ?>
                            </td>
                            <td class="actions-cell">
                                <a href="review_application.php?id=<?= (int)$app['id'] ?>" class="btn btn-edit btn-sm">Review</a>
                                <?php if ($canClaim): ?>
                                    <form method="POST" action="applications.php" class="inline-form">
                                        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                                        <input type="hidden" name="application_id" value="<?= (int)$app['id'] ?>">
                                        <input type="hidden" name="return_qs" value="<?= e($currentQs) ?>">
                                        <?php if ((int)($app['claimed_by'] ?? 0) === $staffId): ?>
                                            <button type="submit" name="claim_action" value="release" class="btn btn-secondary btn-sm">Release</button>
                                        <?php else: ?>
                                            <button type="submit" name="claim_action" value="claim" class="btn btn-secondary btn-sm">Claim</button>
                                        <?php endif; ?>
                                    </form>
                                <?php endif; ?>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    <?php endif; ?>
</section>

<?php render_footer(); ?>
