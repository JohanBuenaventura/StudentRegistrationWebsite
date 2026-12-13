<?php
/*
 * Help & Guide page: plain text for students and staff.
 * No database and no forms, so it also opens when the database is off.
 */
require_once __DIR__ . '/includes/layout.php';

$statusHelp = [
    'Draft'               => 'Saved but not sent yet. Only you can see it. You can still change everything.',
    'Submitted'           => 'Sent to the registrar. Wait for them to open it. You cannot edit it now.',
    'Under Review'        => 'A registrar is checking your details and documents.',
    'Requires Correction' => 'The registrar asked you to fix something. Read their remarks, press Revise, fix it, and submit again.',
    'Approved'            => 'You are enrolled. Your official student number appears on your dashboard.',
    'Rejected'            => 'The application was not accepted. Read the remarks, then contact the registrar\'s office.',
];

render_header('Help & Guide', 'help');
?>

<section class="card card-medium">
    <div class="card-header">
        <div>
            <h1>Help &amp; Guide</h1>
            <p class="subtitle">How to use the WMSU Registrar Portal, step by step.</p>
        </div>
    </div>

    <nav aria-label="On this page">
        <ul class="help-toc">
            <li><a href="#students">For students</a></li>
            <li><a href="#statuses">What each status means</a></li>
            <li><a href="#documents">Documents</a></li>
            <li><a href="#staff">For registrar staff</a></li>
            <li><a href="#problems">Common problems</a></li>
            <li><a href="#privacy">Your personal data</a></li>
        </ul>
    </nav>

    <section class="help-section" id="students" aria-labelledby="students-title">
        <h2 class="section-subtitle" id="students-title">For students: how to register</h2>
        <ol class="help-steps">
            <li><strong>Make an account.</strong> Click <a href="<?= e(base_path_prefix()) ?>register_account.php">Student Sign Up</a>, fill in your details and pick a username and password.</li>
            <li><strong>Sign in</strong> and open <strong>My Registration</strong>.</li>
            <li><strong>Fill in the 6 steps:</strong> Personal, Academic, Guardian, Previous School, Requirements, and Review &amp; Submit. Press <strong>Save Draft</strong> at any time to keep your work.</li>
            <li><strong>Submit.</strong> On step 6, tick the "I confirm…" box and press <strong>Submit Application</strong>. You get a reference number like <code>WMSU-2026-A1B2C3</code>. Write it down.</li>
            <li><strong>Upload your documents</strong> on the <strong>Requirements</strong> page (see <a href="#documents">Documents</a>).</li>
            <li><strong>Follow your application.</strong> Your <strong>Dashboard</strong> shows its status. <strong>Notifications</strong> tells you when the registrar changes it, and the tracking page shows every change with remarks.</li>
        </ol>
    </section>

    <section class="help-section" id="statuses" aria-labelledby="statuses-title">
        <h2 class="section-subtitle" id="statuses-title">What each status means</h2>
        <dl class="help-status-list">
            <?php foreach (allowed_application_statuses() as $status): ?>
                <?php if (isset($statusHelp[$status])): ?>
                    <div>
                        <dt><span class="badge <?= e(app_status_badge_class($status)) ?>" data-status="<?= e($status) ?>"><?= e($status) ?></span></dt>
                        <dd><?= e($statusHelp[$status]) ?></dd>
                    </div>
                <?php endif; ?>
            <?php endforeach; ?>
        </dl>
    </section>

    <section class="help-section" id="documents" aria-labelledby="documents-title">
        <h2 class="section-subtitle" id="documents-title">Documents</h2>
        <p>Upload clear scans or photos as <strong>PDF, JPG or PNG</strong>. Keep each file <strong>under 2 MB</strong> for now: larger files may be refused.</p>
        <p>The usual list is below. The registrar can change it, so the exact list for you is on <strong>step 5 of My Registration</strong>.</p>
        <ul class="help-steps">
            <li><strong>Everyone:</strong> PSA Birth Certificate, 2x2 ID picture (white background).</li>
            <li><strong>New students (freshmen):</strong> Form 138 / Report Card, Certificate of Good Moral Character.</li>
            <li><strong>Returning WMSU students:</strong> Registrar / Accounting Clearance.</li>
            <li><strong>Transferees:</strong> Transcript of Records / Honorable Dismissal.</li>
        </ul>
        <p>Each file shows <strong>Pending</strong> until the registrar checks it, then <strong>Verified</strong> or <strong>Rejected</strong> (with a reason). If one is rejected, upload a better copy.</p>
    </section>

    <section class="help-section" id="staff" aria-labelledby="staff-title">
        <h2 class="section-subtitle" id="staff-title">For registrar staff</h2>
        <ol class="help-steps">
            <li>Open <strong>Applications</strong> and press <strong>Review</strong> on a submitted application.</li>
            <li>Check the details, open each document, and press <strong>Verify</strong> or <strong>Reject</strong> (type a reason when rejecting).</li>
            <li>Choose a decision:
                <strong>Mark Under Review</strong> while you work on it,
                <strong>Request Correction</strong> if the student must fix something,
                <strong>Approve &amp; Enroll</strong> to enroll the student, or
                <strong>Reject</strong>. Remarks are required for Request Correction and Reject, and the student can read them.</li>
            <li>Walk-in students can be added directly with <strong>Register</strong>. All students are listed in <strong>Students</strong>.</li>
            <li><strong>Reports</strong> shows enrollment totals. <strong>Audit Logs</strong> shows who did what and when.</li>
            <li>Admins also manage staff accounts in <strong>Users</strong>, and terms and document lists in <strong>Settings</strong>.</li>
        </ol>
    </section>

    <section class="help-section help-faq" id="problems" aria-labelledby="problems-title">
        <h2 class="section-subtitle" id="problems-title">Common problems</h2>
        <details>
            <summary>"Invalid session token" when I press Submit or Save</summary>
            <p>You were signed out because the page sat idle for more than 2 hours. Sign in again and repeat the step. On long forms, press Save Draft often.</p>
        </details>
        <details>
            <summary>"Too many failed login attempts"</summary>
            <p>After 5 wrong passwords, wait 60 seconds before trying again. Check that Caps Lock is off.</p>
        </details>
        <details>
            <summary>I forgot my password</summary>
            <p>Use <a href="<?= e(base_path_prefix()) ?>forgot_password.php">Forgot password</a> on the Sign In page to submit a reset request, then contact the Office of the University Registrar for your one-time reset link.</p>
        </details>
        <details>
            <summary>My document upload failed</summary>
            <p>Use a PDF, JPG or PNG under 2 MB. A phone photo can be made smaller by taking it at a lower quality or by sending it to yourself first.</p>
        </details>
        <details>
            <summary>I cannot edit my application</summary>
            <p>You can only edit it while it is a Draft or when the registrar asks for a correction. Otherwise, wait for the registrar's decision.</p>
        </details>
        <details>
            <summary>Every page says "Database Connection Unavailable"</summary>
            <p>The database server is off or cannot be reached. Try again later or tell the registrar's office.</p>
        </details>
    </section>

    <section class="help-section" id="privacy" aria-labelledby="privacy-title">
        <h2 class="section-subtitle" id="privacy-title">Your personal data (privacy notice)</h2>
        <ul class="help-steps">
            <li><strong>What is collected:</strong> the details you type in your account and application (name, email, birth date, contact number, address, guardian, previous school, program) and the documents you upload.</li>
            <li><strong>Why:</strong> to process your registration and enrollment at WMSU, and to contact you about it.</li>
            <li><strong>Who can see it:</strong> you, and the registrar staff and administrators of this portal. Staff actions are recorded in an audit log.</li>
            <li><strong>Where it is kept:</strong> on the university's own servers. Uploaded documents are stored outside the public website folder and can only be opened by you and the registrar staff.</li>
            <li><strong>Your rights:</strong> under the Data Privacy Act of 2012 (Republic Act No. 10173), you may ask the Office of the University Registrar to show you your data or correct it, or ask about other requests.</li>
        </ul>
    </section>
</section>

<?php render_footer(); ?>
