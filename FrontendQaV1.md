# Frontend QA Checklist — Version 1

A step-by-step test list for every frontend change on the `payo's` branch. Work down the tables, try each step, and write **Pass** or **Fail** (plus a short note) in the last two columns.

It is updated with every frontend change. The backend hand-off notes are in `ForBackendDev.md`.

---

## Before you start

1. **Start the Kali VM** and make sure MariaDB is running. If it is off, every page shows "Database Connection Unavailable", and nothing below can be tested.
2. Open the site from WSL: `http://localhost/login.php`.
3. Have three accounts ready:
   - a **student** account (make one on "Student Sign Up"),
   - a **registrar** account (an admin can make one in Users),
   - an **admin** account.
4. Test each page twice:
   - **Desktop**: a normal browser window.
   - **Phone**: in Chrome press `F12`, click the phone/tablet icon, and pick a width of 375 px.
5. When a step says "Cancel" on an "Are you sure?" question, press **Cancel**, so nothing is deleted or changed.

### Words used in this file

| Word | Meaning |
|---|---|
| **Real** | The button really works and saves to the database. |
| **Demo** | A fake button: the server part does not exist yet. It shows a small **Demo** tag, saves only in your browser, and does not reach the database. "Reset demo data" clears it. |
| **Look** | Only checks how something looks. |

---

## 1. Sign in page

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| SI-01 | Signed out | Open `login.php`. | The heading says **Sign In**, with the line "For students and registrar staff. Use your portal username and password." | Look | | |
| SI-02 | Signed out | Look below the form. | Only "New student applicant? Create a student account" shows. **No** username or password hint appears anywhere. | Look | | |
| SI-03 | Signed out | Sign in with a wrong password 5 times. | After the 5th try: "Too many failed login attempts. Please wait … second(s)". | Real | | |

## 2. "Are you sure?" questions

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| AS-01 | Registrar | Students → click **Delete** on any student → press **Cancel**. | A question "Delete *name*? This cannot be undone." appears. After Cancel, the student is still listed. | Real | | |
| AS-02 | Registrar | Register a test student named `D'Souza Test` → Students → **Delete** on that row → **Cancel**. | The question shows the name with the apostrophe correctly, and Cancel keeps the record. (Before the fix, this record was deleted without asking.) | Real | | |
| AS-03 | Registrar | Courses → **Delete** on any course → **Cancel**. | "Delete course *CODE*?" appears. After Cancel, the course is still listed. | Real | | |
| AS-04 | Registrar | Open a submitted application (Applications → **Review**) → **Approve & Enroll** → **Cancel**. | "Approve this application and enroll student?" appears. After Cancel, the status does not change. | Real | | |
| AS-05 | Registrar | Same page → **Reject** → **Cancel**. | "Reject this application?" appears. After Cancel, the status does not change. | Real | | |
| AS-06 | Registrar | Same page → **Mark Under Review**. | No question. The status changes to Under Review. | Real | | |

## 3. Form fields and buttons

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| FF-01 | Student | My Registration → step 1 → look at **Date of Birth**. | Same border, height and rounded corners as the other boxes. Clicking it shows a crimson glow. | Look | | |
| FF-02 | Student | Requirements → look at the **Document File** field. | A light grey box with a white "Choose File" button that turns rose-colored on hover. | Look | | |
| FF-03 | Student | My Registration → step 1. | **← Previous** is faded and the cursor shows "not allowed" over it. Nothing happens on click. | Look | | |
| FF-04 | Student | My Registration → step 6 → look at the "I confirm…" checkbox. | When ticked, it is crimson, not blue. | Look | | |
| FF-05 | Any | Click into any text box. | The border turns crimson, with a soft crimson glow. | Look | | |

## 4. Keyboard use

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| KB-01 | Any | Open any page, click empty space at the top, then press `Tab` once. | A crimson "Skip to main content" button appears at the top left. | Look | | |
| KB-02 | Any | Press `Enter` on that button, then `Tab` again. | Focus jumps past the menu to the page content. | Real | | — |
| KB-03 | Any | Keep pressing `Tab` through the menu and buttons. | Each link or button shows a crimson outline when it is reached. Clicking with the mouse shows no outline. | Look | | — |
| KB-04 | Any | With a screen reader (Windows: `Ctrl`+`Win`+`Enter` starts Narrator), move to the menu. | The highlighted menu link is read as "current page". | Real | | — |

## 5. Top menu

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| MN-01 | Admin | Desktop: open any page. | One header row: logo on the left, menu links in the middle (on one or two short lines), your name and "Sign Out" on the right. | Look | | — |
| MN-02 | Any | Phone width: open any page. | Only the logo and a **Menu** button with three lines. The page does not scroll sideways. | Look | — | |
| MN-03 | Admin | Phone width: tap **Menu**. | A list opens with all links (Dashboard … Settings), the current page highlighted, and your name with "Sign Out" at the bottom. The three lines turn into an X. | Real | — | |
| MN-04 | Any | Phone width: open the menu, then tap **Menu** (X) again. | The list closes. | Real | — | |
| MN-05 | Any | Phone width, with a keyboard: open the menu, press `Esc`. | The list closes and the Menu button is outlined. | Real | — | |
| MN-06 | Any | Open the menu at phone width, then widen the window past 960 px. | The normal desktop header comes back, with no leftover open list. | Look | | |
| MN-07 | Student | Phone width: open the menu. | The Notifications link still shows the red unread number. | Look | — | |

## 6. Demo buttons (general)

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| DM-01 | Any | Open any page. | A small bar in the bottom-left corner: a dashed **DEMO** tag, "Demo buttons on" (hidden on a phone) and **Reset demo data**. It does not cover any button you need. | Look | | |
| DM-02 | Any | Use any demo button below, then click **Reset demo data** → **OK**. | The page reloads and every demo change is gone. Real records (students, applications, courses) are unchanged. | Demo | | |
| DM-03 | Any | Click **Reset demo data** → **Cancel**. | Nothing is cleared. | Demo | | |
| DM-04 | Any | Press `Ctrl`+`P` (print preview) on any page. | The demo bar and **DEMO** tags do not print. | Look | | — |
| DM-05 | Any | Scroll to the very bottom of a long page (e.g. Help). | The demo bar sits below the footer text and hides nothing. | Look | | |

## 7. Help page

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| HP-01 | Signed out, Student, Registrar, Admin | Look at the menu. | Each one has a **Help** link at the end. On the Help page it is highlighted. | Look | | |
| HP-02 | Any | Open Help, click each round button at the top (For students … Common problems). | The page jumps to that section. | Real | | |
| HP-03 | Any | Look at "What each status means". | Six statuses, each with the same colored tag used on the dashboards. | Look | | |
| HP-04 | Any | Click each question under "Common problems". | It opens to show the answer. Clicking again closes it. | Real | | |
| HP-05 | Signed out | Click "Student Sign Up" in step 1. | The sign-up page opens. | Real | | |
| HP-06 | Any | With the Kali VM **off**, open `help.php`. | The Help page still opens (other pages show "Database Connection Unavailable"). | Real | | |

## 8. Dashboards

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| DB-01 | Student | Open the Dashboard. | Four summary cards in a row (two rows or one column on a phone), without a red top line. "Official Student No." and "Enrollment Status" use smaller text. | Look | | |
| DB-02 | Registrar | Open the Dashboard. | Seven summary cards, then "Recent Applications Queue" and "Recent Official Registrations", with space between the sections. | Look | | |

## 9. Reports

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| RP-01 | Registrar | Open **Reports**. | Every row in the five tables has a crimson bar, the number, and a grey percent. The biggest number has the longest bar. | Look | | |
| RP-02 | Registrar | Add up the percents in one table. | About 100% (rounding can make it 99% or 101%). A row with 0 shows an empty bar and 0%. | Look | | |
| RP-03 | Registrar | Register one more student in a course, then reload Reports. | That course's number and bar grow. | Real | | |
| RP-04 | Registrar | Phone width: open Reports. | Long program names wrap onto several lines. The tables do not scroll sideways. | Look | — | |
| RP-05 | Registrar | Press **Print Report** and look at the preview. | The bars show in the printout. | Look | | — |

## 10. Audit logs

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| AL-01 | Registrar | Open **Audit Logs**. | Below the "All Action Types" bar, a second bar with From date, To date, User, Search details, **Clear**, **Download CSV**, and "Showing N of N events on this page." | Look | | |
| AL-02 | Registrar | Pick a name under **User**. | Only that person's rows stay, and the count drops. | Real | | |
| AL-03 | Registrar | Set **From date** to today. | Only today's rows stay. | Real | | |
| AL-04 | Registrar | Type a word that is in no row (e.g. `zzzz`). | The table hides and a "No events on this page match these filters" note shows. | Real | | |
| AL-05 | Registrar | Press **Clear**. | All fields empty, all rows back. | Real | | |
| AL-06 | Registrar | Filter to a few rows, press **Download CSV**, open the file in Excel. | One header row plus only the rows that were shown. Names with ñ or apostrophes look right. | Real | | |
| AL-07 | Registrar | Pick an action type in the top bar and press **Filter**, then use the quick filters. | The quick filters work on the rows the top filter returned. | Real | | |

## 11. Sign-out warning

Waiting 21 minutes is slow. **Shortcut:** sign in, press `F12` → **Console**, paste this and press `Enter`. It pretends the last request was 22 minutes ago:

```js
localStorage.setItem('wmsu-session-ping', Date.now() - 22 * 60 * 1000)
```

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| SO-01 | Signed out | Stay on the sign in page for a few minutes. | No warning ever appears. | Look | | |
| SO-02 | Any signed in | Use the shortcut and wait 1–2 seconds **without touching anything**. | A "Still there?" window with a countdown ("about 1:59"), **Sign out now** and **Stay signed in**. | Real | | |
| SO-03 | Any signed in | Press **Stay signed in**. | The window closes. You are still signed in (open another page). | Real | | |
| SO-04 | Any signed in | Shortcut again, then press `Esc`. | Same as Stay signed in. | Real | | — |
| SO-05 | Any signed in | Shortcut again, press **Sign out now**. | You are signed out and see the sign in page. | Real | | |
| SO-06 | Student | Open two tabs of the portal. Shortcut in tab 1, wait for the window, then click any link in tab 2, then go back to tab 1. | The window in tab 1 closes by itself within a second. | Real | | — |
| SO-07 | Student | Sign in, open **My Registration**, then sign out in a second tab. In the first tab use the shortcut and press **Stay signed in**. | The window says **Signed out** with **Close** and **Sign in again**. **Close** hides it so you can copy your typing. It does not come back. | Real | | |
| SO-08 | Student | Fill My Registration slowly for 30+ minutes, typing now and then, then press **Save Draft**. | It saves. No "Invalid session token". | Real | | |

## 12. Privacy consent

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| PC-01 | Signed out | Student Sign Up: fill everything, leave the privacy box empty, press **Create Account**. | Nothing is sent. The box turns light red with "Please tick the box above…", and the box is focused. | Real | | |
| PC-02 | Signed out | Tick the box. | The red note disappears. **Create Account** now works. | Real | | |
| PC-03 | Any | Click "privacy notice" in the box. | Help opens in a new tab at "Your personal data". The form tab keeps what you typed. | Real | | |
| PC-04 | Student | My Registration, step 2: press **Save Draft** (privacy box not ticked). | The draft saves as before. | Real | | |
| PC-05 | Student | My Registration, step 2: press **Submit Application** (privacy box not ticked). | Nothing is sent. The form jumps to step 6 and shows the red note under the privacy box. | Real | | |
| PC-06 | Student | Tick both boxes on step 6, press **Submit Application**. | Submits as before. | Real | | |
| PC-07 | Any | Open Help → **Your personal data**. | Five points: what is collected, why, who can see it, where it is kept, your rights. | Look | | |

## 13. "You already have an application"

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| OA-01 | New student (no applications) | Dashboard → **+ New Registration**. | Goes straight to My Registration. No window. | Real | | |
| OA-02 | Student with a **Draft** | Dashboard → **+ New Registration**. | Window: "Your application WMSU-… is "Draft"…", with **Cancel**, **Start a new one anyway** and **Continue Draft** (highlighted). | Real | | |
| OA-03 | Same | Press **Continue Draft**. | The draft opens in My Registration with its saved answers. | Real | | |
| OA-04 | Same | Press **Start a new one anyway**. | An empty My Registration form opens (as before). | Real | | |
| OA-05 | Same | Press **Cancel** (or `Esc`). | The window closes. You stay on the dashboard. | Real | | |
| OA-06 | Student with a **Submitted** or **Under Review** application only | **+ New Registration**. | Window says the registrar is still working on it, with **View it** (opens the tracking page). | Real | | |
| OA-07 | Student with a **Requires Correction** application | **+ New Registration**. | Window offers **Revise**. | Real | | |
| OA-08 | Student whose applications are all Approved or Rejected | **+ New Registration**. | No window. | Real | | |

## 14. Document check before approving

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| DC-01 | Registrar | Review an application with **no** uploaded documents. | Yellow note above the buttons: "No documents have been uploaded… Ask the student to upload them first." | Look | | |
| DC-02 | Registrar | Same → **Approve & Enroll** → **Cancel**. | The question starts with "Warning: No documents have been uploaded…". Cancel changes nothing. | Real | | |
| DC-03 | Registrar | Review one with 1 Pending and 1 Verified document. | Note: "1 of 2 uploaded documents is not verified yet (1 pending)…". | Look | | |
| DC-04 | Registrar | Reject one document, reload. | The note counts it as rejected. | Real | | |
| DC-05 | Registrar | Verify every document, reload. | No note. The Approve question is the normal "Approve this application and enroll student?". | Real | | |

## 15. Certificate of Registration

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| CR-01 | Student (not yet approved) | Dashboard → **Track** on a Draft, Submitted or Under Review application. | No certificate card. | Look | | |
| CR-02 | Student (approved) | Dashboard → **Track** on the Approved application. | A "Certificate of Registration" card under the details, with student no., name, program, year, classification, school year, semester, campus, date approved and reference no. | Look | | |
| CR-03 | Same | Check the values. | They match the dashboard and the registrar's records. A name with ñ or an apostrophe shows correctly. | Look | | |
| CR-04 | Same | Press **Print Certificate**. | The print preview shows **only** the certificate: no menu, buttons, history or demo bar. Colors show. | Real | | — |
| CR-05 | Same | In the print window choose "Save as PDF". | A one-page PDF of the certificate. | Real | | — |
| CR-06 | Same | Phone width. | The fields stack in one column and stay readable. | Look | — | |

## 16. Requirements page

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| RQ-01 | Student | Requirements: upload a file, then look at its row. | A **Replace** button next to Preview and Download (status Pending). | Look | | |
| RQ-02 | Student | Press **Replace**. | The page moves to the upload form. "Requirement Type" shows that document. The file field is outlined. A pink note says "Replacing …". | Real | | |
| RQ-03 | Student | Choose a new file, press **Upload Requirement**. | The new file is added (Pending). The old one is still listed. | Real | | |
| RQ-04 | Registrar → Student | Registrar verifies a document. Student reloads Requirements. | That row has no Replace button. | Look | | |
| RQ-05 | Student | Pick an Approved or Rejected application at the top. | No upload form and no Replace buttons. | Look | | |
| RQ-06 | Student | On a Pending or Rejected file, press **Remove** (it has a **DEMO** tag) → **Cancel**. | Nothing changes. | Demo | | |
| RQ-07 | Student | Press **Remove** → **Remove**. | The row disappears. A message says it was removed. Above the table: "1 removed file hidden. Undo". | Demo | | |
| RQ-08 | Student | Reload the page. | The file stays hidden. | Demo | | |
| RQ-09 | Registrar | Open that student's application in Review. | The file is **still listed** (the demo only hides it in the student's browser). | Demo | | |
| RQ-10 | Student | Press **Undo**. | The file is back. | Demo | | |
| RQ-11 | Student | A **Verified** file. | No Remove button. | Look | | |

---

## 17. Passwords (demo)

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| PW-01 | Signed out | Sign in page. | Under **Sign In**: "Forgot password?" with a **DEMO** tag. | Look | | |
| PW-02 | Signed out | Click it, press **Send reset link** with the box empty. | "Please type your username or email." The window stays open. | Demo | | |
| PW-03 | Signed out | Type a username, press **Send reset link**. | The window closes. Message: "If an account matches, a reset link would be emailed now. (No email was sent.)" | Demo | | |
| PW-04 | Registrar | Dashboard → bottom → **My account** → **Change password**. Use a made-up password, not a real one. | A window with three password boxes. | Demo | | |
| PW-05 | Registrar | Try: empty boxes; a 5-letter new password; two different new passwords; new = current. | Each shows its own red message and the window stays open. | Demo | | |
| PW-06 | Registrar | Fill it correctly, press **Change password**. Sign out and in again with the **old** password. | "Password changed. (Demo: nothing was saved.)" The old password still works. | Demo | | |
| PW-07 | Admin | Users → **Reset password** on an account with an email. | The window names the person and the email. **Send reset link** shows a message. Nothing is sent. | Demo | | |
| PW-08 | Admin | Same on an account with no email. | The window says the account has no email yet. | Demo | | |
| PW-09 | Admin (same browser as PW-03) | Users → below the table. | "Forgot-password requests" lists the username from PW-03 with the time. **Mark done** removes it. | Demo | | |

## 18. Claim applications (demo)

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| CL-01 | Registrar | Applications. | A **Claim** button (with **DEMO** tag) next to **Review** on Submitted, Under Review and Requires Correction rows. None on Draft, Approved or Rejected rows. | Look | | |
| CL-02 | Registrar | Press **Claim** on one row. | It changes to "Claimed by you · Release". A message confirms. | Demo | | |
| CL-03 | Registrar | Press **Review** on that row. | The review page also says "Claimed by you · Release" next to the status. | Demo | | |
| CL-04 | Registrar | Press **Release**. | It goes back to **Claim**, here and in the queue after reload. | Demo | | |
| CL-05 | Second registrar, other browser | Open the same application. | Shows **Claim** (not claimed): demo claims are not shared between browsers. | Demo | | |

## 19. Registration period (demo)

Use the **same browser** for the admin and student steps (demo data is per browser).

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| RG-01 | Admin | Settings. | A "Registration period" card (with **DEMO** tag) above Academic Terms: "Registration is", "Opens on", "Closes on", **Save period**, and "Students see: …". | Look | | |
| RG-02 | Admin | Set Opens on = 5 days ahead, Closes on = tomorrow, **Save period**. | Red message: the closing date must be on or after the opening date. Nothing saved. | Demo | | |
| RG-03 | Admin | Opens on = 3 days ago, Closes on = 10 days ahead, Open, **Save period**. | "Students see: Registration is open until … (10 days left)." in green. | Demo | | |
| RG-04 | Student | Sign in (same browser), open Dashboard and My Registration. | The same green banner at the top of both pages. | Demo | | |
| RG-05 | Admin | Closes on = tomorrow → Save. Then today → Save. | Yellow: "closes tomorrow, …", then "closes today at 11:59 PM…". | Demo | | |
| RG-06 | Admin | Set **Closed** → Save. Student: reload Dashboard. | Red banner "Registration is closed." with "(Demo: … you can still submit.)" | Demo | | |
| RG-07 | Student | With the red banner, submit an application. | It is still accepted (the demo never blocks the real button). | Real | | |
| RG-08 | Any | **Reset demo data**. | The banner disappears. | Demo | | |

## 20. Announcements (demo)

Use the **same browser** for the admin and student steps.

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| AN-01 | Admin | Settings → "Announcements for students" (with **DEMO** tag) → **Post announcement** with empty boxes. | "Please write both a title and a message." | Demo | | |
| AN-02 | Admin | Write a title and a two-line message → **Post announcement**. | It appears under "Posted" with the date and time. The boxes empty. | Demo | | |
| AN-03 | Student | Sign in (same browser) → Dashboard. | An "Announcements" card above the summary cards shows it, line breaks kept. | Demo | | |
| AN-04 | Admin | Post 4 announcements. Student: Dashboard. | The 3 newest show, with "Showing the 3 newest of 4". | Demo | | |
| AN-05 | Admin | Post a title like `<b>Hi</b>`. | It shows exactly as typed (no bold). | Demo | | |
| AN-06 | Admin | **Delete** one → **OK**. | It is gone here and on the student dashboard. | Demo | | |
| AN-07 | Student | No announcements posted. | No Announcements card. | Look | | |

## 21. Status colors

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| ST-01 | Anyone | Help → "What each status means". | Six different looks: Draft gray with a dashed edge, Submitted crimson, Under Review teal, Requires Correction yellow, Approved green, Rejected red. | Look | | |
| ST-02 | Registrar | Applications and Dashboard with Submitted and Under Review applications. | Submitted and Under Review are no longer the same color. | Look | | |
| ST-03 | Student | Dashboard and Track (with a history). | The same colors as on the Help page, also in the history list. | Look | | |
| ST-04 | Anyone | Print a page with a status badge. | Badges still readable in black and white (text is printed). | Look | | |

## 22. Missing details in the registration form

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| MD-01 | Student | New Registration. | A line under the step tabs explains `*` and "Needed to submit". Date of Birth, Contact Number, Address, Student Number, the three guardian fields and Previous School Name have a small "Needed to submit" tag. | Look | | |
| MD-02 | Student | Leave them empty → **Save Draft**. | The draft saves (nothing listed). | Real | | |
| MD-03 | Student | Empty form (but name and email filled) → go to step 6 → **Submit Application**. | Not sent. A red list "Before you submit, please fill in these … things" at the top, with the step of each one. Step tabs with missing fields show a red dot. Step 1 opens with the cursor in Date of Birth. | Real | | |
| MD-04 | Student | Press an item in the list (e.g. Course / Program). | That step opens and the cursor goes to that field. | Real | | |
| MD-05 | Student | Fill the fields one by one. | The list gets shorter as you type. At the end: "Almost done: tick the privacy box…", then "All set…" (green) after ticking it. | Real | | |
| MD-06 | Student | Classification = Returning, student number empty → **Submit Application**. | "Existing Student Number" is listed. Not listed for New or Transferee. | Real | | |
| MD-07 | Student | Empty the Full Name → **Save Draft**. | Not sent. "Before you save, please fix this: Full Name". | Real | | |
| MD-08 | Student | School Year = `2026` → **Save Draft**. | "School Year (check the format)" is listed. | Real | | |
| MD-09 | Student | Everything filled and both boxes ticked → **Submit Application**. | Sent, accepted by the server. | Real | | |
| MD-10 | Student | Phone width. | The list and tags fit, no sideways scrolling. | Look | | |

## 23. Typing limits

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| TL-01 | Anyone | Sign Up: paste 150 letters into Full Name. | Stops at 100. A counter "100 / 100 characters (limit reached)" shows under the box. | Look | | |
| TL-02 | Student | New Registration → Complete Address: type about 210 characters. | A small counter appears ("… / 255 characters"). It hides again when the text is short. | Look | | |
| TL-03 | Student | School Year: try to type `2026-2027-x`. | Stops at `2026-2027`. | Look | | |
| TL-04 | Student, phone | Tap Contact Number, then GWA. | The phone shows a number/phone keypad. | Look | | |
| TL-05 | Admin | Users → new user form. | The browser does not fill in your own username or password. | Look | | |
| TL-06 | Registrar | Review → Registrar Remarks: paste 300 characters. | Stops at 255 with the counter. | Look | | |
| TL-07 | Anyone | Save any form with normal text. | Saved as before. | Real | | |

## 24. Warn before leaving a half-filled form

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| UW-01 | Student | New Registration → type an address → press **Help** in the menu. | The browser asks "Leave site?" (its own wording). **Cancel** keeps you on the form with the text. | Real | | |
| UW-02 | Student | Type something, then delete it again → leave. | No question (nothing changed). | Real | | |
| UW-03 | Student | Type, then **Save Draft**. | No question; the draft saves. | Real | | |
| UW-04 | Student | Press **Submit Application** with missing fields, then leave. | The question appears (the form was not sent). | Real | | |
| UW-05 | Anyone | Sign In page: type a username → go to Sign Up. | No question. | Real | | |
| UW-06 | Registrar | Applications: type in the search box → open another page. | No question (search boxes are not watched). | Real | | |
| UW-07 | Student | Submit a form the server refuses (e.g. Sign Up with a taken username) → leave. | The question appears (the shown values are not saved). | Real | | |
| UW-08 | Admin | Courses: type a course code → press **Back** in the browser. | The question appears. | Real | | |

## 25. Drag and drop uploads

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| DD-01 | Student | Requirements page. | The file box sits in a dashed area: "Drag a file here, or use the button below." and "PDF, JPG or PNG · up to 5 MB". | Look | | |
| DD-02 | Student | Drag a small PDF onto the area. | The area turns crimson while dragging. After the drop: the name and size, a "PDF" tile, and "Ready. Press Upload Requirement…". | Real | | |
| DD-03 | Student | Drop a photo (JPG/PNG). | A small preview of the photo appears. | Real | | |
| DD-04 | Student | Drop a Word file, then an iPhone HEIC photo. | Refused with a clear message each time; the file box is emptied. | Real | | |
| DD-05 | Student | Drop a PDF over 5 MB. | Refused: "… over the 5 MB limit …". | Real | | |
| DD-06 | Student | Drop a 3 MB file → Upload. | A yellow warning before upload. The server may refuse it until B1 is fixed. | Real | | |
| DD-07 | Student | Drop two files at once. | Only the first is used, with a note. | Real | | |
| DD-08 | Student | Drop a file on the page header (outside the area). | Nothing happens (the page stays). | Real | | |
| DD-09 | Student | Choose a file with the button instead (and on a phone). | Same checks and messages. | Real | | |
| DD-10 | Student | Press **Replace** on a document, then drop a file → Upload. | The requirement is selected and the new file uploads. | Real | | |

## 26. Quick status filter

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| QF-01 | Registrar | Applications. | A row: All, Submitted, Under Review, Requires Correction, Approved, Rejected, Draft, each with a colored dot. "All" is highlighted. | Look | | |
| QF-02 | Registrar | Press **Under Review**. | Only Under Review applications; that button is highlighted; the Status dropdown also shows Under Review. | Real | | |
| QF-03 | Registrar | Search a name and pick a campus → **Filter**, then press **Approved**. | The search and campus stay; only approved ones are shown. | Real | | |
| QF-04 | Registrar | Press **All**. | The status filter is removed; search and campus stay. | Real | | |
| QF-05 | Registrar | Phone width. | The buttons wrap onto more lines, no sideways scrolling. | Look | | |

## 27. Pages for long lists

| ID | Who | Steps | Expected | Type | Desktop | Phone |
|---|---|---|---|---|---|---|
| PG-01 | Registrar | Applications (more than 10). | Under the table: "Rows per page 10", "Showing 1–10 of …", and ‹ Prev 1 2 … Next ›. | Look | | |
| PG-02 | Registrar | Change "Rows per page" to 5, then 15, … 50. | The table shows that many rows; the choices go up by 5. | Real | | |
| PG-03 | Registrar | Go to the last page. | "Showing 31–37 of 37" (for example); **Next** is greyed out. | Real | | |
| PG-04 | Registrar | Pick 20, reload the page. | Still 20 (remembered in this browser). | Real | | |
| PG-05 | Any | Students, Courses, Users, Settings, Dashboard, Requirements, Review, Track. | Each table with more than 5 rows has its own pager. Tables with 5 or fewer have none. | Look | | |
| PG-06 | Any | Notifications with more than 5. | "Items per page" pager under the list. | Look | | |
| PG-07 | Admin | Audit Logs → "per page" box → 15. | The page reloads with 15 events; Previous/Next keep 15 and the filters. | Real | | |
| PG-08 | Any | Reports. | The summary tables with bars have no pager. | Look | | |
| PG-09 | Any | Print a paged table (Ctrl+P). | All rows print; the pager does not. | Look | | |
| PG-10 | Any | Phone width. | The pager stacks; no sideways scrolling. | Look | | |

## Known limits of version 1

- Demo data lives only in the browser where it was made. For example, an announcement "posted" by the admin only shows for a student signed in **in the same browser**.
- Nothing can be tested while the Kali VM is off.
