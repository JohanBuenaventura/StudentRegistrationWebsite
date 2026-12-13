<?php
require_once __DIR__ . '/includes/auth.php';

if (!is_logged_in()) {
    http_response_code(401);
    exit;
}

http_response_code(204);
exit;
