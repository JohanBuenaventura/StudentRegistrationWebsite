<?php
require_once __DIR__ . '/db_config.php';
require_once __DIR__ . '/includes/layout.php';

require_role('admin', 'registrar');

$actionFilter = trim($_GET['action'] ?? '');
$fromDate = trim($_GET['from_date'] ?? '');
$toDate = trim($_GET['to_date'] ?? '');
$userFilter = trim($_GET['user_id'] ?? '');
$search = trim($_GET['q'] ?? '');
$page = max(1, (int)($_GET['page'] ?? 1));
// Rows per page: 5, 10, 15 ... 50 (chosen in the filter bar); anything else falls back to 50.
$perPageOptions = range(5, 50, 5);
$perPage = (int)($_GET['per_page'] ?? 50);
if (!in_array($perPage, $perPageOptions, true)) {
    $perPage = 50;
}

$availableActions = [
    'LOGIN_SUCCESS',
    'LOGIN_FAILED',
    'LOGOUT',
    'REGISTER_STUDENT_ACCOUNT',
    'CHANGE_PASSWORD',
    'PASSWORD_RESET_REQUEST',
    'PASSWORD_RESET_COMPLETED',
    'ADMIN_RESET_PASSWORD',
    'CREATE_STUDENT',
    'UPDATE_STUDENT',
    'DELETE_STUDENT',
    'CREATE_COURSE',
    'UPDATE_COURSE',
    'DELETE_COURSE',
    'SAVE_APPLICATION_DRAFT',
    'SUBMIT_APPLICATION',
    'CLAIM_APPLICATION',
    'RELEASE_APPLICATION',
    'REVIEW_APPLICATION',
    'APPROVE_APPLICATION',
    'UPLOAD_DOCUMENT',
    'DELETE_DOCUMENT',
    'VERIFY_DOCUMENT',
    'REJECT_DOCUMENT',
    'UPDATE_REGISTRATION_PERIOD',
    'CREATE_ANNOUNCEMENT',
    'DELETE_ANNOUNCEMENT',
    'CREATE_USER',
    'TOGGLE_USER_STATUS',
    'EXPORT_CSV',
    'EXPORT_REPORT_CSV',
];

$where = [];
$params = [];

if ($actionFilter !== '' && in_array($actionFilter, $availableActions, true)) {
    $where[] = 'l.action = :action';
    $params['action'] = $actionFilter;
}
if ($fromDate !== '' && preg_match('/^\d{4}-\d{2}-\d{2}$/', $fromDate)) {
    $where[] = 'l.created_at >= :from_date';
    $params['from_date'] = $fromDate . ' 00:00:00';
}
if ($toDate !== '' && preg_match('/^\d{4}-\d{2}-\d{2}$/', $toDate)) {
    $where[] = 'l.created_at <= :to_date';
    $params['to_date'] = $toDate . ' 23:59:59';
}
if ($userFilter !== '' && ctype_digit($userFilter)) {
    $where[] = 'l.user_id = :user_id';
    $params['user_id'] = (int)$userFilter;
}
if ($search !== '') {
    $where[] = '(l.details LIKE :q1 OR l.action LIKE :q2 OR l.target_type LIKE :q3 OR u.username LIKE :q4)';
    $like = '%' . $search . '%';
    $params['q1'] = $like;
    $params['q2'] = $like;
    $params['q3'] = $like;
    $params['q4'] = $like;
}

$baseFrom = 'FROM activity_logs l LEFT JOIN users u ON l.user_id = u.id'
    . (!empty($where) ? ' WHERE ' . implode(' AND ', $where) : '');

/**
 * Neutralize spreadsheet formula prefixes (=, +, -, @) before CSV output.
 */
function csv_safe_cell(string $value): string
{
    if ($value !== '' && in_array($value[0], ['=', '+', '-', '@'], true)) {
        return "'" . $value;
    }
    return $value;
}

if (($_GET['export'] ?? '') === 'csv') {
    $expSql = "SELECT l.created_at, l.action, l.target_type, l.target_id, l.details, u.username, u.full_name {$baseFrom} ORDER BY l.created_at DESC, l.id DESC";
    $expStmt = $pdo->prepare($expSql);
    $expStmt->execute($params);
    $rows = $expStmt->fetchAll();

    $filename = 'wmsu-audit-logs-' . date('Y-m-d') . '.csv';
    header('Content-Type: text/csv; charset=UTF-8');
    header('Content-Disposition: attachment; filename="' . $filename . '"');
    $out = fopen('php://output', 'wb');
    fwrite($out, "\xEF\xBB\xBF");
    fputcsv($out, ['Timestamp', 'Actor', 'Action', 'Target', 'Details']);
    foreach ($rows as $r) {
        $actor = $r['full_name'] ? $r['full_name'] . ' (@' . $r['username'] . ')' : 'System';
        $target = $r['target_type'] . ($r['target_id'] !== null ? ' #' . (int)$r['target_id'] : '');
        fputcsv($out, [
            csv_safe_cell((string)$r['created_at']),
            csv_safe_cell($actor),
            csv_safe_cell((string)$r['action']),
            csv_safe_cell($target),
            csv_safe_cell((string)$r['details']),
        ]);
    }
    fclose($out);
    exit;
}

$logs = [];
$usersList = [];
$totalLogs = 0;
$totalPages = 1;
$queryError = '';

try {
    $usersList = $pdo->query('SELECT id, username, full_name FROM users ORDER BY full_name ASC')->fetchAll();

    $cntStmt = $pdo->prepare("SELECT COUNT(*) {$baseFrom}");
    $cntStmt->execute($params);
    $totalLogs = (int)$cntStmt->fetchColumn();
    $totalPages = max(1, (int)ceil($totalLogs / $perPage));
    $page = min($page, $totalPages);
    $offset = ($page - 1) * $perPage;

    $sql = "SELECT l.id, l.action, l.target_type, l.target_id, l.details, l.created_at, u.username, u.full_name
            {$baseFrom}
            ORDER BY l.created_at DESC, l.id DESC
            LIMIT :limit OFFSET :offset";
    $stmt = $pdo->prepare($sql);
    foreach ($params as $k => $v) {
        $stmt->bindValue(':' . $k, $v);
    }
    $stmt->bindValue(':limit', $perPage, PDO::PARAM_INT);
    $stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
    $stmt->execute();
    $logs = $stmt->fetchAll();
} catch (PDOException $e) {
    $queryError = 'Unable to load audit logs.';
}

$filterQs = array_filter([
    'action'    => $actionFilter,
    'from_date' => $fromDate,
    'to_date'   => $toDate,
    'user_id'   => $userFilter,
    'q'         => $search,
    'per_page'  => $perPage !== 50 ? (string)$perPage : '',
], static fn ($v) => $v !== '');
$exportUrl = 'logs.php?' . http_build_query(array_merge($filterQs, ['export' => 'csv']));

function action_badge_class(string $action): string
{
    if (str_starts_with($action, 'CREATE_') || $action === 'APPROVE_APPLICATION' || $action === 'VERIFY_DOCUMENT') {
        return 'badge-action-create';
    }
    if (str_starts_with($action, 'UPDATE_') || str_starts_with($action, 'REVIEW_')) {
        return 'badge-action-update';
    }
    if (str_starts_with($action, 'DELETE_') || $action === 'REJECT_DOCUMENT') {
        return 'badge-action-delete';
    }
    return 'badge-action';
}

render_header('Audit Logs', 'logs');
?>

<section class="card">
    <div class="card-header">
        <div>
            <h1>Registrar Audit Logs</h1>
            <p class="subtitle">Showing <?= count($logs) ?> of <?= $totalLogs ?> matching event<?= $totalLogs === 1 ? '' : 's' ?> (Page <?= $page ?> of <?= $totalPages ?>).</p>
        </div>
        <a href="<?= e($exportUrl) ?>" class="btn btn-secondary btn-sm">Export Filtered CSV</a>
    </div>

    <form method="GET" action="logs.php" class="filter-bar">
        <div class="filter-field">
            <label for="action" class="sr-only">Filter by action type</label>
            <select id="action" name="action">
                <option value="">All Action Types</option>
                <?php foreach ($availableActions as $act): ?>
                    <option value="<?= e($act) ?>" <?= $act === $actionFilter ? 'selected' : '' ?>><?= e($act) ?></option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-field">
            <label for="user_id" class="sr-only">Filter by user</label>
            <select id="user_id" name="user_id">
                <option value="">All Users</option>
                <?php foreach ($usersList as $u): ?>
                    <option value="<?= (int)$u['id'] ?>" <?= (string)$u['id'] === $userFilter ? 'selected' : '' ?>>
                        <?= e($u['full_name'] . ' (@' . $u['username'] . ')') ?>
                    </option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-field">
            <label for="from_date" class="sr-only">From date</label>
            <input type="date" id="from_date" name="from_date" value="<?= e($fromDate) ?>">
        </div>

        <div class="filter-field">
            <label for="to_date" class="sr-only">To date</label>
            <input type="date" id="to_date" name="to_date" value="<?= e($toDate) ?>">
        </div>

        <div class="filter-field filter-search">
            <label for="q" class="sr-only">Search details</label>
            <input type="search" id="q" name="q" placeholder="Search details, action, user..." value="<?= e($search) ?>">
        </div>

        <div class="filter-field">
            <label for="per_page" class="sr-only">Rows per page</label>
            <select id="per_page" name="per_page" data-autosubmit>
                <?php foreach ($perPageOptions as $size): ?>
                    <option value="<?= (int)$size ?>" <?= $size === $perPage ? 'selected' : '' ?>><?= (int)$size ?> per page</option>
                <?php endforeach; ?>
            </select>
        </div>

        <div class="filter-actions">
            <button type="submit" class="btn btn-primary btn-sm">Filter</button>
            <?php if (!empty($filterQs)): ?>
                <a href="logs.php" class="btn btn-secondary btn-sm">Reset</a>
            <?php endif; ?>
        </div>
    </form>

    <?php if ($queryError !== ''): ?>
        <div class="alert alert-error" role="alert"><?= e($queryError) ?></div>
    <?php elseif (count($logs) === 0): ?>
        <div class="empty-state">
            <p>No audit log entries match your filter.</p>
        </div>
    <?php else: ?>
        <div class="table-responsive">
            <table data-no-paging>
                <thead>
                    <tr>
                        <th>Timestamp</th>
                        <th>Actor</th>
                        <th>Action</th>
                        <th>Target</th>
                        <th>Details</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($logs as $log): ?>
                        <?php
                        $actor = $log['full_name']
                            ? $log['full_name'] . ' (@' . $log['username'] . ')'
                            : 'System';
                        $target = $log['target_type'];
                        if ($log['target_id'] !== null) {
                            $target .= ' #' . (int)$log['target_id'];
                        }
                        ?>
                        <tr data-date="<?= e(date('Y-m-d', strtotime($log['created_at']))) ?>" data-actor="<?= e($actor) ?>">
                            <td><?= e(date('M j, Y g:i A', strtotime($log['created_at']))) ?></td>
                            <td><?= e($actor) ?></td>
                            <td>
                                <span class="badge <?= e(action_badge_class($log['action'])) ?>">
                                    <?= e($log['action']) ?>
                                </span>
                            </td>
                            <td><code><?= e($target) ?></code></td>
                            <td><?= e($log['details']) ?></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>

        <?php if ($totalPages > 1): ?>
            <div class="wizard-footer" style="border-top:none; padding-top:1rem;">
                <div class="wizard-nav">
                    <?php if ($page > 1): ?>
                        <a href="logs.php?<?= e(http_build_query(array_merge($filterQs, ['page' => $page - 1]))) ?>" class="btn btn-secondary btn-sm">&larr; Previous</a>
                    <?php endif; ?>
                    <?php if ($page < $totalPages): ?>
                        <a href="logs.php?<?= e(http_build_query(array_merge($filterQs, ['page' => $page + 1]))) ?>" class="btn btn-secondary btn-sm">Next &rarr;</a>
                    <?php endif; ?>
                </div>
                <span class="text-muted-link">Page <?= $page ?> of <?= $totalPages ?></span>
            </div>
        <?php endif; ?>
    <?php endif; ?>
</section>

<?php render_footer(); ?>
