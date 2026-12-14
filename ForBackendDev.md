# For the Backend Developer

This file is kept by the frontend side of the WMSU Registrar Portal (branch `payo's`). It tells you:

1. **Commit log**: every frontend commit, newest first, and whether you need to do anything about it.
2. **Backend issues found**: problems we spotted in the backend code or the server setup while working on the pages. The frontend side has not changed any of them.
3. **Coming soon**: planned frontend work that will need your help.

**How it is kept:** after every frontend change, a row is added to the commit log. The update to this file (and to the test list `FrontendQaV1.md`) is committed on its own, always with the commit Summary `chanches`.

**Testing:** `FrontendQaV1.md` lists step-by-step checks for every frontend change. Run it again after any backend change that touches the same pages.

---

## The rules we work by

The frontend side only touches what the user sees:

- `style.css`, page markup inside the PHP templates, `includes/layout.php` (markup only) and `ui.js`.

The frontend side **never** touches:

- SQL queries, PDO code, PHP business logic, sessions/login logic, CSRF handling
- form field `name` attributes, POST handlers, page routes
- `db_config.php`, `schema.sql`, `dummy.sql`, `migrations/*`

If a page needs new data, a new rule or a new route, it is written down here for you instead.

### Two rules that keep the pages safe

1. **Print user data with `e()` only, and never inside inline JavaScript.** `onclick="..."` and `onsubmit="..."` are no longer used anywhere. `e()` turns `'` into `&#039;`, but the browser turns it back into `'` before running inline code. Names like *D'Souza* used to break that code, and a crafted name could run its own script.
2. **To ask "Are you sure?" before a form is sent, add a `data-confirm` attribute.** `ui.js` shows the question and stops the form on Cancel.

```php
<!-- whole form -->
<form method="POST" action="delete_student.php" data-confirm="Delete <?= e($student['full_name']) ?>? This cannot be undone.">

<!-- one button inside a form that has several buttons -->
<button type="submit" name="decision" value="reject" data-confirm="Reject this application?">Reject</button>
```

The question is only a convenience. The server must still check the role and the CSRF token, as it does today.

### Deploying to the WSL web server

- **Do not run `sync-to-wsl.ps1` as it is.** It copies every file, `db_config.php` included, and the Windows and WSL copies of `db_config.php` point to different database hosts. Copy only the files you changed, or use this, which leaves out `db_config.php`, the SQL files and every `.md` file:

```powershell
robocopy . "\\wsl.localhost\Ubuntu\var\www\html" /E /XD .git .agents .claude archive migrations /XF sync-to-wsl.ps1 db_config.php schema.sql dummy.sql *.md /NFL /NDL /NJH /NJS
```

- `ui.js` must sit next to `style.css` in the web root. `includes/layout.php` loads it on every page. If it is missing, the pages still work, but the "Are you sure?" questions do not appear.
- `sim.js` and `sim.css` (the demo buttons, see below) also sit next to `style.css`.
- Never copy this file to the web root: it lists weak spots. See issue B2.

---

## Demo (simulation) buttons: remove these when you build the backend

We have no backend for the new features yet. So that the pages can still be clicked through and QA-tested (`FrontendQaV1.md`), some new buttons are **fake**:

- They show a small dashed **DEMO** tag.
- They save only in the tester's browser (`localStorage`, keys starting with `wmsu-demo:`). They never send a form, never call the server and never touch the database.
- A "Demo buttons on · Reset demo data" bar sits in the bottom-left corner of every page. "Reset demo data" clears everything the demo saved.
- Existing real buttons (Approve, Delete, Upload, …) are **not** faked. They work as before.

**Everything fake lives in two files plus one block:**

| Part | Where |
|---|---|
| All demo logic | `sim.js` (each feature is one marked block inside it) |
| All demo styles | `sim.css` |
| The loader | The block between `DEMO BUTTONS START` and `DEMO BUTTONS END` in `includes/layout.php` |

`<body>` also has `data-role="student|registrar|admin"` (empty when signed out). `sim.js` uses it to know who is signed in. It is printed with `e()` and is harmless to keep.

**How to remove the demo for one feature:** build the real version, delete that feature's block in `sim.js`, and remove its row below and its **Demo** rows in `FrontendQaV1.md`.

**How to remove all demo buttons:** delete `sim.js` and `sim.css`, and delete the `DEMO BUTTONS` block in `includes/layout.php`. No other file depends on them.

### List of demo buttons

Each row is added as the feature is built.

| Feature | Page(s) | What the demo does | What the real version needs |
|---|---|---|---|
| Demo helper (no button yet) | every page | Shows the "Demo buttons on · Reset demo data" bar. Gives the features a shared toast message, pop-up window and **Demo** tag. | Nothing. It goes away with `sim.js`. |
| Forgot password | `login.php` | A **Forgot password?** link under Sign In opens a window asking for a username or email. **Send reset link** saves that text and the time in this browser (`wmsu-demo:reset-requests`) and shows "If an account matches, a reset link would be emailed now." No email is sent. | A `password_resets` table (user id, hashed token, expiry), a page that emails a one-time link (same answer whether or not the account exists), and a page that sets the new password and ends old sessions (B8). |
| Change my password (staff) | `registrar/dashboard.php` | A "My account" card at the bottom with **Change password**: current, new, new again. Checks: all filled, new ≥ 8 characters, both match, new differs from current. Nothing is saved or stored; the old password keeps working. | A staff page or form (POST + CSRF) that checks the current password with `password_verify`, saves `password_hash` of the new one, logs it, and regenerates the session ID. |
| Reset password (admin) | `admin/users.php` | A **Reset password** button on every account: "… will get a one-time link" (or "has no email yet"). Below the table, the forgot-password requests made in this browser, each with **Mark done**. Nothing is sent. | An admin action that starts the same email reset for the chosen account and logs it. Optionally list real pending reset requests here. |
| Claim an application | `registrar/applications.php`, `registrar/review_application.php` | A **Claim** button next to **Review** (queue) and next to the status (review page) for Submitted, Under Review and Requires Correction applications. After claiming: "Claimed by you · Release". Kept in this browser (`wmsu-demo:claims`), so other staff do not see it. | `applications.claimed_by` (user id) + `claimed_at`, claim/release POSTs (CSRF, staff only, log them), the claimer's name in the queue query, and a "Claimed by me" filter. Optionally release automatically after a decision or after some hours. |
| Registration period | `admin/settings.php`, `student/dashboard.php`, `student/apply.php` | Admin: a "Registration period" card above the terms (Open/Closed, Opens on, Closes on, **Save period**, and a preview of what students see). Students: a green, yellow or red banner, e.g. "Registration is open until December 21, 2026 (10 days left)" or "Registration is closed. It opens on …". Saved in this browser (`wmsu-demo:registration`). It does **not** block the real Submit button. | `school_years.registration_open` is already there (B4); add `opens_on` and `closes_on` (DATE) to `school_years`, a settings form (POST + CSRF), and in `student/apply.php` refuse new submissions (and new drafts, if wanted) outside the period with a clear message. Pass the period to the student pages so the banner can come from the server. |
| Announcements | `admin/settings.php`, `student/dashboard.php` | Admin: an "Announcements for students" card (Title up to 100, Message up to 500, **Post announcement**, list with **Delete**). Students: an "Announcements" card above the summary cards with the 3 newest. Saved in this browser (`wmsu-demo:announcements`). Text is always shown as plain text. | An `announcements` table (id, title VARCHAR(100), body TEXT, posted_by, posted_at, optional expires_at / audience), admin create/delete POSTs (CSRF, log them), and a query on the student dashboard. Print with `e()` and `nl2br()` only. Optionally notify students (B14 has the notification pattern). |
| Remove a document | `student/requirements.php` | A red **Remove** button (with **Demo** tag) on Pending and Rejected files. After "Remove this file?" → **Remove**, the row is hidden in this browser (`wmsu-demo:removed-docs`), with a "1 removed file hidden. Undo" line. The registrar still sees the file. | A POST (with CSRF) that lets a student delete their own Pending or Rejected document: delete the `documents` row and the stored file, log it, and stop it for Verified files or Approved/Rejected applications (B12). Then add a real Remove button and delete this block in `sim.js`. |

---

## Commit log

Newest first. One row per frontend commit on `payo's`. (Later `chanches` commits that only update this file do not get a row.)

| Commit | Summary | Files | What changed | What you need to do |
|---|---|---|---|---|
| `853b93d` | Sidebar navigation menu | `includes/layout.php`, `style.css`, `ui.js` | The top bar became a left sidebar: `render_nav_icon()` (inline SVG) and `render_nav_item()`, links grouped under Overview / Records & Reports / Administration / Support, and a user card (first letter of the name, role, Sign Out) at the bottom. Page content now sits in `.app-shell > .app-content > main#main`. On phones (960px and under) the sidebar is a drawer opened by the Menu button, with a dark backdrop, a close button and Esc. No forms, routes or queries changed. | Known small bug: the avatar letter uses `substr`, so a name starting with Ñ or É shows a blank circle; `mb_strtoupper(mb_substr(...))` fixes it. New pages must call `render_header()` / `render_footer()` so they get the sidebar. |
| `c8dcd91` | Twenty sample students | `seed_20_students.sql`, `seed_20_students_files.sh`, `seed_20_students_remove.sql` | Sample data, not run anywhere yet. 20 student accounts (login = first name in lowercase without spaces, password = that + `123`, email = that + `@gmail.com`, e.g. `goming` / `goming123` / `goming@gmail.com`). 4 have only an account; 16 have applications: 2 Draft, 3 Submitted, 3 Under Review (claimed), 2 Requires Correction, 1 Rejected, 5 Approved (in `students`, linked by `users.student_id`, numbers from `student_number_seq`). Each application has a guardian, a previous school, documents, status history, notifications (student and staff) and audit-log lines, written the same way the PHP pages write them. One Returning applicant (Rodel Manalo) already has an inactive `2025-04821` record. All in one transaction; a duplicate username or email stops it and saves nothing. Tested on a throwaway MariaDB 10.4 with `schema.sql`: loads, the pages show it, and the remove file undoes it. The `.sh` adds small sample PDF/PNG files to `/var/www/wmsu_uploads` so View/Download work. | Run once (see the top of the `.sql`): from WSL `mysql -h <Kali IP> -u dbadmin -p student_registration < seed_20_students.sql`, then `sed 's/\r$//' seed_20_students_files.sh \| bash`. Undo with `seed_20_students_remove.sql`. `.htaccess` and `sync-to-wsl.ps1` already keep `.sql` out of the web root; the `.sh` only holds sample file bytes. |
| `59afd83` | Pages for long lists | `ui.js`, `style.css`, `logs.php`, `notifications.php` | Every data table (and the notifications list, marked `data-paginate`) with more than 5 items gets "Rows per page" 5, 10, 15 … 50 (default 10, remembered per list in the browser), "Showing 11–20 of 37" and page buttons. All rows are still sent by the server; the browser only shows one page at a time, and printing shows everything. Report summaries (`data-bars`) are not paged. The audit log is paged by the server, so its table has `data-no-paging` and the filter bar got a `per_page` box (5–50, default 50). In `logs.php` only `$perPage` changed: it now reads `$_GET['per_page']` from that whitelist (the SQL is the same; `:limit` is still bound), and Previous/Next keep it. | If a list can grow large (students, applications), page it on the server like the audit log and mark its table `data-no-paging`. Keep `per_page` limited to `range(5, 50, 5)`. |
| `5845725` | Quick status filter buttons | `registrar/applications.php`, `style.css` | A row of links above the filters: All, Submitted, Under Review, Requires Correction, Approved, Rejected, Draft. Each link keeps the search, course and campus (`http_build_query`); the current one is highlighted (`aria-current`). Colored dots match the status colors. No query was changed. | Optional: a count on each button needs one `SELECT status, COUNT(*) … GROUP BY status` with the same search/course/campus filters. Pass it as `$statusCounts` and the frontend will show it. |
| `215bfdc` | Drag and drop uploads | `student/requirements.php`, `ui.js`, `style.css` | The file box got `data-max-bytes="<?= (int)max_document_bytes() ?>"` and `data-warn-bytes="2097152"` (no `name` change). `ui.js` wraps it in a drag-and-drop area (the normal button still works), shows the file name, size and a picture preview, and checks before upload: type from `accept`, not empty, not over `max_document_bytes()`. Files over 2 MB get a warning only (not blocked), because PHP `upload_max_filesize` is 2M today (B1). iPhone HEIC photos get their own message. A file dropped outside the area no longer opens in the browser. | After fixing B1: delete `data-warn-bytes` in `student/requirements.php` and the "under 2 MB for now" sentence on `help.php`. If you change the allowed types, change `accept` and `allowed_document_mimes()` together. |
| `224534f` | Warn before losing changes | `ui.js` | The browser asks "Leave site?" when a `method="post"` form (not the sign-in form) has a named field that differs from what the page loaded with. After a server error box (`.alert-error` with `role="alert"`), the re-shown values count as unsaved. Pressing the form's own button never warns. Flash messages (`role="status"`) are not counted. | Keep `role="alert"` only on form error boxes and `role="status"` on flash messages, as now. Sessions still end after 24 idle minutes (B10), so a long form can still be refused when it is finally sent. |
| `d60b8b0` | Smarter typing in forms | `register_account.php`, `login.php`, `student/apply.php`, `student/profile.php`, `admin/users.php`, `admin/settings.php`, `courses.php`, `index.php`, `edit_student.php`, `registrar/review_application.php`, `ui.js`, `style.css` | Every text box now has `maxlength` = its column size (or the stricter server rule, e.g. course code 20, school year 9). Added `autocomplete`, `inputmode` (phone keypad, numbers) and no spell check on usernames and codes. Staff forms (add/edit student, new user) use `autocomplete="off"` so the browser does not fill in the staff member's own name or password. A counter appears near the limit on boxes of 50+ characters. Registrar remarks are limited to 255 because the history keeps only the first 255 (`substr` in `review_application.php`). No `name` changed. | Add the matching server checks (B3) so a changed page or a script cannot send longer text. The server checks use `strlen()` (bytes), so a 100-letter name with ñ or é can pass the box but fail the server: use `mb_strlen()`. If you widen a column, raise the `maxlength` too. |
| `df6089a` | Point to missing details | `student/apply.php`, `ui.js`, `style.css` | Fields the server needs for **Submit** now carry `data-submit-required`, printed only when the matching `$validationRules` switch is on (student number: `data-submit-required="classification=Returning"`). `school_year` got `pattern="\d{4}-\d{4}"` (same as the server). The "I confirm" box got `data-submit-label`. No `name` changed. In the browser: "Needed to submit" tags on labels, and on Save Draft / Submit a red list of what is missing (links that open the step), red dots on step tabs, cursor in the first empty field. `required` fields are checked for both buttons (the form keeps `novalidate`). | Nothing needed. The server still checks everything. If you add a submit rule in `apply.php`, add `data-submit-required` to its field (or a `$validationRules` switch, like the others). |
| `45e35af` | Clearer status colors | `style.css`, `help.php`, `registrar/applications.php`, `registrar/dashboard.php`, `registrar/review_application.php`, `student/dashboard.php`, `student/track.php` | Every application status badge now also prints `data-status="<?= e(status) ?>"`. `style.css` gives each status its own look: Draft gray dashed, Submitted crimson, Under Review teal, Requires Correction yellow, Approved green, Rejected red. `includes/auth.php` was **not** changed. | Nothing needed. When you print a new application status badge, add the same `data-status` attribute. If you add a status, add its color in `style.css` ("Application status colors"). Later you can simplify `app_status_badge_class()`, since the colors now come from `data-status`. |
| `642c8fc` | Demo announcements | `sim.js`, `sim.css` | Demo announcements: admin posts, students read. See "List of demo buttons". | Build the announcements table and pages, then remove the demo block. |
| `db3dad2` | Demo registration period | `sim.js`, `sim.css` | Demo registration period settings and student banner. See "List of demo buttons". The demo pop-up messages now stay at 3 at most. | Build B4 with dates, then remove the demo block. |
| `3d389cc` | Demo claim applications | `sim.js`, `sim.css` | Demo **Claim** / **Release** on the queue and review page. See "List of demo buttons". | Build the claim columns and actions, then remove the demo block. |
| `16e690a` | Demo password buttons | `sim.js`, `sim.css` | Demo **Forgot password?**, staff **Change password** and admin **Reset password**. See "List of demo buttons". | Build B8, then remove the demo block. |
| `59e5705` | Demo remove document | `sim.js`, `sim.css` | Demo **Remove** button on the requirements page. See "List of demo buttons". | Build the real delete (B12), then remove the demo block. |
| `1f3789d` | Replace document button | `student/requirements.php`, `ui.js`, `style.css` | A **Replace** button on documents that are Pending or Rejected (not Verified, and only while the upload form is shown). It picks that requirement in the upload form, focuses the file field and explains that the old file stays listed. The upload is the normal one. | The old file still stays (B12). **Suggested backend:** when a student uploads a new file for a requirement that already has a Pending or Rejected file, mark the old one as replaced (or delete it), so the registrar reviews only the newest. A demo **Remove** button comes next (see "Demo buttons"). |
| `4ad85ad` | Printable registration certificate | `student/track.php`, `ui.js`, `style.css` | When an application is **Approved**, the tracking page shows a "Certificate of Registration" card (student no., name, program, year, classification, term, campus, date approved from `reviewed_at`, reference no.). Its **Print Certificate** button (`data-print-cor`) prints only that card. It uses only data `track.php` already loads; no new query. | We left out a "check code": anything made in the browser can be copied by anyone, so it would prove nothing. **Suggested backend:** a server-signed code (e.g. HMAC of reference no. + student no.) printed on the certificate with a QR code, and a public `verify.php?code=…` page that shows name, program and term for a valid code. Also: list the subjects/units once the system has class schedules. Note that `reviewed_at` changes on every decision; if approved applications ever become editable (B7), store a separate `approved_at`. |
| `cd08c94` | Warn on unverified documents | `registrar/review_application.php`, `ui.js`, `style.css` | Each document row has `data-doc-status`, and the Approve button has `data-doc-check`. If no document is uploaded, or any is Pending or Rejected, a yellow note appears above the decision buttons and the Approve question starts with the same warning. Staff can still approve. | This is only a warning (B6). It counts **uploaded** files, so it cannot tell that a required document was never uploaded when others were. **Suggested backend:** on approve, compare the required list for the student's classification with the Verified documents, and refuse (or require an override reason) when any is missing. Send the missing names to the page and the frontend will list them. |
| `16abcd2` | Warn about open application | `student/dashboard.php`, `ui.js`, `style.css` | "+ New Registration" now has `data-new-application`. Each application row has `data-app-ref` and `data-app-status`, and its Track / Continue Draft / Revise links have `data-app-track` / `data-app-edit`. If any application is not Approved or Rejected, clicking "+ New Registration" opens a window pointing to it (**Continue Draft**, **Revise** or **View it**), with **Start a new one anyway** still allowed. Also added a shared pop-up helper in `ui.js` (`openChoiceDialog`, class `ui-dialog`). | This only guides the student. The server still accepts any number of applications (B5). **Suggested backend:** in `student/apply.php`, refuse a new application when the student already has an open one for the same term, and redirect to it with a flash message. Keep the data attributes on the dashboard rows. |
| `9c83615` | Privacy consent checkbox | `register_account.php`, `student/apply.php`, `help.php`, `ui.js`, `style.css` | A privacy consent box on Student Sign Up and on step 6 of My Registration, linking to a new "Your personal data" section on `help.php#privacy`. `ui.js` stops the form until it is ticked. On My Registration this applies only to **Submit Application** (`data-consent-for="submit"`), never to **Save Draft**, and it opens step 6 if needed. The box has **no `name`**, so nothing is sent or saved. After a server-side error the student must tick it again. | **Suggested backend:** give the box a name (e.g. `privacy_consent`), check it on the server for sign-up and submit, and store when consent was given (e.g. `users.privacy_consent_at`, `applications.privacy_consent_at`), then keep it ticked after a validation error. **Legal:** the notice text on `help.php` describes this system as built; ask WMSU's Data Protection Officer to review it before going live. |
| `ec193a3` | Warn before automatic sign out | `ui.js`, `style.css` | For signed-in users (`<body data-role>` not empty). While the user types or clicks, `ui.js` loads `help.php` in the background at most every 10 minutes, which refreshes the PHP session. After 21 minutes with no request, a "Still there?" window counts down to 24 minutes and offers **Stay signed in** / **Sign out now**. If `help.php` comes back without the same `data-role`, the window says "Signed out" with **Close** and **Sign in again**. Tabs share the last request time in `localStorage` (`wmsu-session-ping`). | `help.php` must stay public, without database access, and keep `<body data-role="…">` (it is the keep-alive). The 21/24-minute numbers in `ui.js` match `session.gc_maxlifetime = 1440`; change both together. Note: Ubuntu sets `session.gc_probability = 0` and removes old sessions by cron, so real expiry is 24 to about 54 minutes; the window's wording allows for that. **Suggested backend:** a tiny `session_ping.php` that returns 204 or 401, and a longer lifetime for signed-in users (B10). |
| `dccaa77` | Audit log quick filters | `logs.php`, `ui.js`, `style.css` | A second filter bar (hidden without JavaScript) filters the rows **already on the page** by date range, user and words, and **Download CSV** saves the rows shown. Each `<tr>` now has `data-date="Y-m-d"` and `data-actor`. The new fields have no `name`, so nothing new reaches the server. CSV cells that start with `=`, `+`, `-` or `@` get a `'` in front so spreadsheets do not run them. | The page still loads only the newest 100 events, so older events cannot be found. **Suggested backend:** move date, user and word filters to the SQL query (GET parameters, prepared statements), add paging, and let the CSV export the whole filtered result on the server. Keep `data-date` and `data-actor` on each row. |
| `c4d197e` | Bar charts on reports | `reports.php`, `ui.js`, `style.css` | The five report tables now have `data-bars`. `ui.js` reads the number in the last cell of each row and adds a crimson bar (longest = biggest) and the row's share of that table in percent. The numbers come only from the table, so no new query was needed. Bars also print. | Keep the count as the **last cell** of each row in those tables. A new report table gets bars by adding `data-bars` to its `<table>`. |
| `904d6f1` | Demo bar spacing | `sim.css` | Extra space under the footer, so the demo bar never covers the last lines of a page. | Nothing. It goes away with `sim.css`. |
| `879f691` | Add help page | `help.php` (new), `style.css`, `includes/layout.php` | New **Help** page (`help.php`) with a "Help" link at the end of the menu for students, staff and signed-out visitors. It explains how to register, what each status means, the documents, the staff steps and common problems. It has no forms, does not load `db_config.php`, and so still opens when the database is off. Status tags use `allowed_application_statuses()` and `app_status_badge_class()`. | Keep the text true when the backend changes. The parts that depend on you: the 2 MB upload advice (change it to 5 MB after B1), the 24-minute sign-out (B10), "no reset link yet" (B8), the 5 tries / 60 seconds lock (`login.php`), and the usual document list (seed in `schema.sql`). |
| `b9b43c9` | Demo buttons helper | `sim.js` (new), `sim.css` (new), `includes/layout.php` | Added the removable demo layer (see "Demo (simulation) buttons" above). `layout.php` loads `sim.css` and `sim.js` inside a marked block, and `<body>` now carries `data-role`. | Deploy `sim.js` and `sim.css` with `layout.php`. Remove them when the real features exist. |
| `87a391b` | Phone friendly menu | `includes/layout.php`, `style.css`, `ui.js` | The menu links and the signed-in user now sit inside `<div class="nav-panel" id="site-nav">`, with a new "Menu" button (`.nav-toggle`) before it. Under 960 px the links fold into that button. A one-line inline script in `<head>` adds the `js` class to `<html>` (static, no user data). On wide screens the links wrap onto two short lines instead of pushing the header to three rows. | When you add a menu link, put it inside `<nav class="nav-links">` (inside `#site-nav`) so it also shows in the phone menu. Keep the `js` script line. |
| `838f6a3` | Easier keyboard navigation | `style.css`, `ui.js`, `includes/layout.php` | A "Skip to main content" link appears on the first Tab key press. `<main>` now has `id="main"` and `tabindex="-1"`. Links and buttons get a crimson outline when reached by keyboard. The active menu link gets `aria-current="page"`. | Keep `id="main"` on `<main>` and the `skip-link` as the first element in `<body>`. Keep the `active` class on the current menu link (it drives `aria-current`). |
| `dd10566` | Match all form field styles | `style.css` | Date, phone, number, file and multi-line text fields now look like the other fields. Disabled buttons fade and show a "not allowed" cursor. Checkboxes are crimson. | Nothing. A new `<textarea>`, `type="tel"`, `type="number"` or `type="date"` field is styled automatically. |
| `a1a96b4` | chanches | `ForBackendDev.md` | Added this notes file. | Read it. Check it again after each frontend change. |
| `5130f7b` | Hide default password hint | `login.php` | Removed the line that showed the starter admin username and password. The heading is now "Sign In", with a line for students and staff (it said "Registrar Sign In"). | The starter admin password is still in `schema.sql` and `README.md`, and both can be downloaded from the live site (B2). Make sure the live admin account no longer uses it. Staff have no way to change their own password (B8). |
| `ae47571` | Undo card style cleanup | `style.css`, `student/dashboard.php`, `registrar/dashboard.php` | Dashboard cards went back to how they looked before `db02fe2`: inline spacing again, no red top line, light-blue edge on the Graduated tag. | Nothing. |
| `963f2ff` | Fix delete warning popups | `ui.js` (new), `includes/layout.php`, `view_students.php`, `courses.php`, `registrar/review_application.php` | The "Are you sure?" questions moved from inline `onsubmit`/`onclick` code to `data-confirm` attributes, read by the new `ui.js`. Names with apostrophes no longer skip the delete question, and a script-injection hole is closed. | Deploy `ui.js` together with `layout.php`. For any new risky form, use `data-confirm` (see "Two rules" above), never inline JavaScript. |

---

## Backend issues found

Found while reading the code for frontend work and checked against the code and the WSL server settings. Nothing here has been changed by the frontend side. Most important first.

| # | Issue | Where | Why it matters | Suggested fix |
|---|---|---|---|---|
| B1 | **Uploads over 2 MB fail, but the site promises 5 MB.** | WSL `/etc/php/8.5/apache2/php.ini`: `upload_max_filesize = 2M`, `post_max_size = 8M`. App limit: `max_document_bytes()` = 5 MB in `includes/documents_helper.php`. | A 3 MB scan of a birth certificate is refused with "File exceeds the maximum allowed upload size." | Set `upload_max_filesize = 5M` (or more) and keep `post_max_size` above it, then restart Apache. Keep both in step with `max_document_bytes()`. |
| B2 | **Anyone can download the notes and SQL files from the live site.** | `/var/www/html` holds `README.md`, `schema.sql`, the other `.md` files, `migrations/`, `archive/` and `.agents/`. `http://<server>/schema.sql` and `/README.md` answer `200`. | They show the database layout and the starter admin password. | Remove them from the web root, or block them in Apache (deny `*.md`, `*.sql`, `migrations/`, `archive/`, `.agents/`). Deploy with the command above, which leaves them out. |
| B3 | **Most application fields have no length check.** | `student/apply.php` checks only `full_name`, `email`, school year, year level, GWA and course. | In MariaDB strict mode, a too-long contact number, address, guardian or school field makes the whole save fail with the vague "Unable to save application". | Check lengths before saving: `contact_no` 30, `address` 255, `student_no` 30, guardian name 100 / relationship 50 / contact 30 / address 255, school name 150, last grade 50, track 120, year graduated 10. |
| B4 | **Registration can never be closed.** | `school_years.registration_open` is only written when a term is added; no code reads it. Students can also type any school year in `apply.php`. | Students can apply all year, for any term. | Block new submissions when the active term has `registration_open = 0`, and lock school year and semester to the active term. Add an open/close switch in `admin/settings.php`. |
| B5 | **Students can create any number of applications.** | `student/apply.php` makes a new application whenever no `id` is given. | Duplicate applications for the same term pile up in the registrar queue. | Allow one open application per student per term, or warn the registrar about duplicates. |
| B6 | **An application can be approved with unchecked documents.** | The approve branch in `registrar/review_application.php` never looks at `documents`. | Students can be enrolled with missing or rejected papers. | Before approving, require every required document for the student's classification to be "Verified", or show a clear warning. |
| B7 | **"Rejected" is not final.** | The decision panel and handler only block Draft and Approved. | A rejected application can be moved again, even approved. The student cannot edit it either. | Decide the rule. If Rejected is final, block decisions on it too. |
| B8 | **No way to change or reset passwords for staff, and no "forgot password" for anyone.** | `admin/users.php` only creates accounts and turns them on or off. `student/profile.php` is for students only. | A forgotten staff password can only be fixed directly in the database. | Add "change my password" for staff, "reset password" for admins, and later an email reset link. |
| B9 | **The sign-in lock can be skipped.** | `login.php` keeps the failed-try count (5 tries, then 60 seconds) in the session. | Clearing cookies resets the limit. | Count failed tries per username (and/or IP) in the database. |
| B10 | **Sessions end after about 24 minutes of no activity.** | `session.gc_maxlifetime = 1440` in the WSL `php.ini`. | A student filling the long form slowly gets "Invalid session token" on submit and loses what they typed. | Make sessions last longer for signed-in users, or add a keep-alive. The frontend will add an "unsaved changes" warning (roadmap Task 16). |
| B11 | **Long remarks are cut off.** | `registrar_remarks` is `TEXT`, but notification messages and history remarks are cut to 255 characters with `substr()`. `substr()` can also split a letter like "ñ" in half. | Students see half a sentence in their notifications. | Keep notification text short ("See your application for details") and show the full remark on the tracking page, which already does. Use `mb_substr()`. |
| B12 | **Students cannot remove or replace a document.** | `student/requirements.php` only adds files; nothing deletes from `documents`. | Rejected files stay on the list next to the new one. | Let students delete their own documents while they are "Pending" or "Rejected". |
| B13 | **"Sex" starts as "Male".** | `$formData['sex']` default in `student/apply.php`. | Students who skip the field are saved as Male. | Default to empty, so nothing is pre-selected. The frontend can then add a "Select…" option. |
| B14 | **Staff get no notifications.** | Notifications are only created for the student (`apply.php`, `review_application.php`), and `includes/layout.php` counts unread ones for students only. | Registrars must keep checking the dashboard for new submissions. | Notify staff when an application is submitted or resubmitted. |
| B15 | **Signing out works from a plain link.** | `logout.php` signs out on any visit, with no CSRF token. | Any page can sign a user out by loading that address, for example in an image tag. Low risk, but annoying mid-form. | Sign out through a POST form with the CSRF token. Tell the frontend side and the "Sign Out" button will be switched to a small form. |

---

## Backend-only ideas (no frontend part yet)

Suggested registrar features that are almost all server work, so the frontend has not started them.

| # | Idea | Why | Suggested backend | Frontend part later |
|---|---|---|---|---|
| I1 | **Staff notifications and email** | Registrars only find new submissions by checking the dashboard (B14). Students get no email when their status changes. | Create a notification for every registrar/admin when an application is Submitted or resubmitted. Count unread ones for staff too in `includes/layout.php`. Optionally email students on status changes (PHPMailer + SMTP settings outside the web root). | The menu already shows a red count for students; it will show for staff as soon as `layout.php` counts theirs. |
| I2 | **Sequential student numbers** | Approval now makes `YYYY-XXXX` from random letters (`registrar/review_application.php`, `bin2hex(random_bytes(2))`), with only a duplicate check. Numbers are hard to read aloud and can collide. | A counter table, e.g. `student_number_seq (year SMALLINT PRIMARY KEY, last_no INT)`. In the approval transaction: `SELECT last_no … FOR UPDATE`, add 1, save, and format as `2026-00001`. Keep the "Assign / Confirm Student Number" field for returning students. | None needed. |

## Backend to-do list (status after backend pass)

| Order | Work | Status | Notes |
|---|---|---|---|
| 1 | Hide notes, SQL and `.agents` from the web root (B2) | **Done** | Updated `sync-to-wsl.ps1`, added `.htaccess`, cleaned `/var/www/html`. |
| 2 | Raise the upload limit to match 5 MB (B1) | **Manual WSL step** | Requires `sudo` edit to `/etc/php/8.5/apache2/php.ini` (`upload_max_filesize = 5M`), then delete `data-warn-bytes` in `student/requirements.php`. |
| 3 | Longer sessions and `session_ping.php` (B10) | **Done** | Added `session_ping.php`, 2h `session.gc_maxlifetime`, updated `ui.js`. |
| 4 | Registration open/close with dates in `apply.php` (B4) | **Done** | `opens_on`/`closes_on` in `002`, admin form in `admin/settings.php`, banner in `student/dashboard.php`, enforced in `student/apply.php`. |
| 5 | Check documents before approving (B6) | **Done** | `registrar/review_application.php` requires all required docs `Verified`. |
| 6 | One open application per student per term (B5) | **Done** | Enforced in `student/apply.php`. |
| 7 | Change password, admin reset, forgot-password (B8) | **Done** | Added `change_password.php`, `forgot_password.php`, `reset_password.php`, and admin controls in `admin/users.php`. |
| 8 | Students delete Pending/Rejected documents (B12) | **Done** | Added `delete_document` POST handler + Remove button + auto-cleanup on replace in `student/requirements.php`. |
| 9 | Save privacy consent (`privacy_consent_at`) | **Done** | Validated server-side and saved on `users` and `applications`. |
| 10 | Claim applications | **Done** | Added `claimed_by`/`claimed_at` + Claim/Release POSTs and filter in `registrar/applications.php` & `review_application.php`. |
| 11 | Announcements | **Done** | Added `announcements` table, admin CRUD in `admin/settings.php`, and student view in `student/dashboard.php`. |
| 12 | Certificate verification code and `verify.php` | **Done** | Added `cor_token`, `approved_at`, and public `verify.php?code=...`. |
| 13 | Audit log server filters, CSV, and paging | **Done** | Added SQL filters, pagination (50/page), and formula-safe CSV export in `logs.php`. |
| 14 | Field length checks (B3) | **Done** | Added `utf8_len()` / `utf8_sub()` checks across all fields in `student/apply.php`. |
| 15 | Staff notifications (B14 / I1) | **Done** | `notify_staff()` notifies staff on submission; unread badge shown in staff navbar. |
| 16 | Sequential student numbers (I2) | **Done** | `student_number_seq` (`YYYY-00001` via `FOR UPDATE`) in `registrar/review_application.php`. |
| 17 | Remaining issues (B7, B9, B11, B13, B15) | **Done** | `Rejected` is final; DB-backed `login_attempts`; UTF-8 safe short notifications; `sex` defaults to `''`; `logout.php` requires POST + CSRF. |

All demo buttons (`sim.js`, `sim.css`, and the `DEMO BUTTONS` loader block) have been removed.

---

## Coming soon (frontend work that needs you)

From the frontend roadmap. **All roadmap tasks are done** (see the commit log). What is still open for you is in "Backend to-do list" above.
