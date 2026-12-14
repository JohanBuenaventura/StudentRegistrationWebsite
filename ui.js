/*
 * WMSU Registrar Portal - small page helpers.
 * Plain JavaScript, no libraries. Loaded on every page by includes/layout.php.
 */
(function () {
    'use strict';

    // Where this file is served from, so pages in sub-folders can find help.php and logout.php.
    var scriptSrc = document.currentScript ? document.currentScript.src : '';

    /*
     * Ask before risky actions (delete, approve, reject).
     * The question is read from a data-confirm attribute, so names with
     * quotes or apostrophes (e.g. D'Souza) can never break the prompt.
     */
    function isConfirmed(element) {
        var message = element.getAttribute('data-confirm');
        return !message || window.confirm(message);
    }

    // A single button that needs a question (e.g. "Approve & Enroll").
    document.addEventListener('click', function (event) {
        if (!(event.target instanceof Element)) {
            return;
        }
        var button = event.target.closest('button[data-confirm]');
        if (button && !isConfirmed(button)) {
            event.preventDefault();
        }
    });

    // Phone & tablet sidebar drawer: the "Menu" button slides open #site-nav.
    var navToggle = document.querySelector('.nav-toggle');
    var navPanel = document.getElementById('site-nav');
    var sidebarBackdrop = document.querySelector('[data-sidebar-backdrop]');
    var sidebarClose = document.querySelector('.sidebar-close');
    if (navToggle && navPanel) {
        var setMenuOpen = function (open) {
            navPanel.classList.toggle('is-open', open);
            navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
            document.body.classList.toggle('nav-open', open);
            if (sidebarBackdrop) {
                sidebarBackdrop.hidden = !open;
            }
        };
        navToggle.addEventListener('click', function () {
            setMenuOpen(navToggle.getAttribute('aria-expanded') !== 'true');
        });
        if (sidebarClose) {
            sidebarClose.addEventListener('click', function () {
                setMenuOpen(false);
                navToggle.focus();
            });
        }
        if (sidebarBackdrop) {
            sidebarBackdrop.addEventListener('click', function () {
                setMenuOpen(false);
                navToggle.focus();
            });
        }
        // Escape closes the drawer and puts focus back on the menu button.
        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape' && navToggle.getAttribute('aria-expanded') === 'true') {
                setMenuOpen(false);
                navToggle.focus();
            }
        });
        // Back on a wide screen, reset the drawer.
        var wideScreen = window.matchMedia('(min-width: 961px)');
        var onWidthChange = function (event) {
            if (event.matches) {
                setMenuOpen(false);
            }
        };
        if (wideScreen.addEventListener) {
            wideScreen.addEventListener('change', onWidthChange);
        } else if (wideScreen.addListener) {
            wideScreen.addListener(onWidthChange);
        }
    }

    // Tell screen readers which menu link is the current page.
    document.querySelectorAll('.nav-link.active').forEach(function (link) {
        link.setAttribute('aria-current', 'page');
    });

    // A whole form that needs a question (e.g. "Delete student").
    document.addEventListener('submit', function (event) {
        var form = event.target;
        if (form instanceof HTMLFormElement && form.hasAttribute('data-confirm') && !isConfirmed(form)) {
            event.preventDefault();
        }
    });

    /*
     * Missing details in the registration form (student/apply.php), before it goes to the server.
     *  - [required]: needed for Save Draft and Submit (empty, or in the wrong format)
     *  - [data-submit-required]: needed only for "Submit Application" (value="submit")
     *  - [data-submit-required="classification=Returning"]: only when that field has that value
     * Lists what is missing at the top of the form, marks the fields and the step tabs,
     * then opens the step of the first one and puts the cursor there. The server still checks everything.
     */
    function wizardStepButtonFor(element) {
        var panel = element.closest('.wizard-panel');
        return panel ? document.querySelector('.wizard-step[data-step="' + panel.getAttribute('data-panel') + '"]') : null;
    }

    function openWizardStepFor(element) {
        var panel = element.closest('.wizard-panel');
        var stepButton = wizardStepButtonFor(element);
        if (panel && stepButton && !panel.classList.contains('active')) {
            stepButton.click();
        }
    }

    function wizardStepNameFor(element) {
        var stepButton = wizardStepButtonFor(element);
        return stepButton ? stepButton.textContent.trim().replace(/^(\d+)\.\s*/, 'Step $1: ') : '';
    }

    function neededFieldLabel(field) {
        if (field.getAttribute('data-submit-label')) {
            return field.getAttribute('data-submit-label');
        }
        var label = (field.id && document.querySelector('label[for="' + field.id + '"]')) || field.closest('label');
        if (!label) {
            return field.name;
        }
        var copy = label.cloneNode(true);
        copy.querySelectorAll('.submit-needed').forEach(function (tag) {
            tag.remove();
        });
        return copy.textContent.replace(/\*/g, '').replace(/\s+/g, ' ').trim();
    }

    function submitRuleApplies(field) {
        var rule = field.getAttribute('data-submit-required');
        if (!rule) {
            return true;
        }
        var parts = rule.split('=');
        var other = field.form ? field.form.elements[parts[0]] : null;
        return !!other && other.value === parts.slice(1).join('=');
    }

    // Returns '' when the field is fine, otherwise 'empty' or 'format'.
    function neededFieldProblem(field, forSubmit) {
        var empty = field.type === 'checkbox' ? !field.checked : field.value.trim() === '';
        if (field.hasAttribute('required')) {
            if (empty) {
                return 'empty';
            }
            if (!field.validity.valid) {
                return 'format';
            }
        }
        if (forSubmit && field.hasAttribute('data-submit-required') && submitRuleApplies(field) && empty) {
            return 'empty';
        }
        return '';
    }

    function neededMarkTarget(field) {
        return field.type === 'checkbox' ? (field.closest('.checkbox-row') || field) : field;
    }

    function clearNeededMarks(form) {
        form.querySelectorAll('[data-needed-mark]').forEach(function (field) {
            field.removeAttribute('aria-invalid');
            field.removeAttribute('data-needed-mark');
            neededMarkTarget(field).classList.remove('is-missing');
        });
        document.querySelectorAll('.wizard-step.has-missing').forEach(function (step) {
            step.classList.remove('has-missing');
        });
    }

    function neededSummaryFor(form) {
        var summary = form.querySelector('.missing-summary');
        if (!summary) {
            summary = document.createElement('div');
            summary.className = 'missing-summary';
            summary.setAttribute('role', 'alert');
            form.insertBefore(summary, form.querySelector('.wizard-panel') || form.firstChild);
        }
        return summary;
    }

    // Mark the fields and draw the list. Returns the fields that still need attention.
    function showNeededSummary(form, forSubmit) {
        clearNeededMarks(form);
        var problems = [];
        form.querySelectorAll('[required], [data-submit-required]').forEach(function (field) {
            var problem = neededFieldProblem(field, forSubmit);
            if (problem) {
                problems.push({ field: field, problem: problem });
            }
        });
        // On Submit the privacy box joins the list when other things are missing too.
        var consent = form.querySelector('input[type="checkbox"][data-consent-required]');
        var consentMissing = forSubmit && problems.length > 0 && !!consent && !consent.checked;

        var summary = neededSummaryFor(form);
        summary.textContent = '';
        summary.classList.remove('is-done');
        if (problems.length === 0) {
            summary.hidden = true;
            return [];
        }
        summary.hidden = false;
        var count = problems.length + (consentMissing ? 1 : 0);
        var heading = document.createElement('p');
        heading.className = 'missing-heading';
        heading.textContent = (forSubmit ? 'Before you submit, please fill in ' : 'Before you save, please fix ')
            + (count === 1 ? 'this:' : 'these ' + count + ' things:');
        summary.appendChild(heading);

        var list = document.createElement('ul');
        var addItem = function (field, text) {
            var item = document.createElement('li');
            var link = document.createElement('button');
            link.type = 'button';
            link.className = 'missing-link';
            link.textContent = text;
            link.addEventListener('click', function () {
                openWizardStepFor(field);
                field.focus({ preventScroll: true });
                neededMarkTarget(field).scrollIntoView({ block: 'center' });
            });
            item.appendChild(link);
            var stepName = wizardStepNameFor(field);
            if (stepName) {
                var step = document.createElement('span');
                step.className = 'missing-step';
                step.textContent = ' · ' + stepName;
                item.appendChild(step);
            }
            list.appendChild(item);
        };
        problems.forEach(function (entry) {
            var field = entry.field;
            field.setAttribute('aria-invalid', 'true');
            field.setAttribute('data-needed-mark', '');
            neededMarkTarget(field).classList.add('is-missing');
            var stepButton = wizardStepButtonFor(field);
            if (stepButton) {
                stepButton.classList.add('has-missing');
            }
            addItem(field, neededFieldLabel(field) + (entry.problem === 'format' ? ' (check the format)' : ''));
        });
        if (consentMissing) {
            var box = consent.closest('.consent-box');
            var message = form.querySelector('[data-consent-error]');
            if (box) {
                box.classList.add('is-missing');
            }
            if (message) {
                message.hidden = false;
            }
            consent.setAttribute('aria-invalid', 'true');
            addItem(consent, 'Privacy consent');
        }
        summary.appendChild(list);
        if (forSubmit) {
            var note = document.createElement('p');
            note.className = 'missing-note';
            note.textContent = 'Fields marked "Needed to submit" can stay empty when you Save Draft.';
            summary.appendChild(note);
        }
        return problems.map(function (entry) {
            return entry.field;
        });
    }

    // Small "Needed to submit" tags next to the labels, and one line that explains the marks.
    document.querySelectorAll('form').forEach(function (form) {
        var submitNeeded = form.querySelectorAll('[data-submit-required]');
        if (submitNeeded.length === 0) {
            return;
        }
        submitNeeded.forEach(function (field) {
            var label = field.id ? form.querySelector('label[for="' + field.id + '"]') : null;
            if (!label || label.textContent.indexOf('*') !== -1 || label.querySelector('.submit-needed')) {
                return;
            }
            var tag = document.createElement('span');
            tag.className = 'submit-needed';
            tag.textContent = 'Needed to submit';
            label.appendChild(tag);
        });
        var legend = document.createElement('p');
        legend.className = 'form-legend';
        legend.textContent = '* = needed even for Save Draft. "Needed to submit" = can stay empty in a draft, but must be filled in before you submit.';
        form.insertBefore(legend, form.querySelector('.wizard-panel') || form.firstChild);
    });

    document.addEventListener('submit', function (event) {
        var form = event.target;
        if (!(form instanceof HTMLFormElement) || event.defaultPrevented || !form.querySelector('[data-submit-required]')) {
            return;
        }
        var submitter = event.submitter || document.activeElement;
        var forSubmit = !!submitter && submitter.value === 'submit';
        form.setAttribute('data-needed-for', forSubmit ? 'submit' : 'draft');
        var missing = showNeededSummary(form, forSubmit);
        if (missing.length === 0) {
            return; // the privacy check below still runs
        }
        event.preventDefault();
        openWizardStepFor(missing[0]);
        missing[0].focus({ preventScroll: true });
        neededMarkTarget(missing[0]).scrollIntoView({ block: 'center' });
    }, true);

    // Update the list while the student fixes things.
    ['input', 'change'].forEach(function (type) {
        document.addEventListener(type, function (event) {
            var form = event.target && event.target.form;
            var summary = form ? form.querySelector('.missing-summary') : null;
            if (!summary || summary.hidden) {
                return;
            }
            var forSubmit = form.getAttribute('data-needed-for') === 'submit';
            if (showNeededSummary(form, forSubmit).length === 0) {
                summary.hidden = false;
                summary.classList.add('is-done');
                var done = document.createElement('p');
                done.className = 'missing-heading';
                var consentBox = form.querySelector('input[type="checkbox"][data-consent-required]');
                done.textContent = !forSubmit
                    ? 'All set. You can press Save Draft now.'
                    : consentBox && !consentBox.checked
                        ? 'Almost done: tick the privacy box in Step 6, then press Submit Application.'
                        : 'All set. You can press Submit Application now.';
                summary.appendChild(done);
            }
        });
    });

    /*
     * Privacy consent: a form with a [data-consent-required] checkbox is not sent until it is ticked.
     * data-consent-for="submit" limits this to the button with value="submit" (so "Save Draft" still works).
     * In the step-by-step registration form, it opens the step that holds the box.
     */
    document.addEventListener('submit', function (event) {
        var form = event.target;
        if (!(form instanceof HTMLFormElement) || event.defaultPrevented) {
            return;
        }
        var consent = form.querySelector('input[type="checkbox"][data-consent-required]');
        if (!consent || consent.checked) {
            return;
        }
        var onlyFor = consent.getAttribute('data-consent-for');
        var submitter = event.submitter || document.activeElement;
        if (onlyFor && (!submitter || submitter.value !== onlyFor)) {
            return;
        }
        event.preventDefault();
        var panel = consent.closest('.wizard-panel');
        if (panel && !panel.classList.contains('active')) {
            var stepButton = document.querySelector('.wizard-step[data-step="' + panel.getAttribute('data-panel') + '"]');
            if (stepButton) {
                stepButton.click();
            }
        }
        var box = consent.closest('.consent-box');
        var message = form.querySelector('[data-consent-error]');
        if (box) {
            box.classList.add('is-missing');
        }
        if (message) {
            message.hidden = false;
        }
        consent.setAttribute('aria-invalid', 'true');
        consent.focus();
        if (box) {
            box.scrollIntoView({ block: 'center' });
        }
    }, true);

    // Clear the consent warning as soon as the box is ticked.
    document.addEventListener('change', function (event) {
        var consent = event.target;
        if (!(consent instanceof HTMLInputElement) || !consent.hasAttribute('data-consent-required') || !consent.checked) {
            return;
        }
        var box = consent.closest('.consent-box');
        var form = consent.form;
        if (box) {
            box.classList.remove('is-missing');
        }
        if (form && form.querySelector('[data-consent-error]')) {
            form.querySelector('[data-consent-error]').hidden = true;
        }
        consent.removeAttribute('aria-invalid');
    });

    /*
     * A small pop-up window with a title, a sentence and buttons.
     * Each action: { label, kind: 'primary'|'secondary'|'danger', href (a link) or onClick (a button) }.
     * An action with neither just closes the window. Text is set with textContent (never HTML).
     */
    function openChoiceDialog(options) {
        var dialog = document.createElement('dialog');
        dialog.className = 'ui-dialog';
        dialog.setAttribute('aria-labelledby', 'ui-dialog-title');
        dialog.setAttribute('aria-describedby', 'ui-dialog-text');
        var title = document.createElement('h2');
        title.id = 'ui-dialog-title';
        title.textContent = options.title;
        var text = document.createElement('p');
        text.id = 'ui-dialog-text';
        text.textContent = options.text;
        var actions = document.createElement('div');
        actions.className = 'ui-dialog-actions';

        var close = function () {
            if (dialog.open && typeof dialog.close === 'function') {
                dialog.close();
            }
            dialog.remove();
        };
        var focusTarget = null;
        options.actions.forEach(function (action) {
            var control;
            if (action.href) {
                control = document.createElement('a');
                control.href = action.href;
            } else {
                control = document.createElement('button');
                control.type = 'button';
                control.addEventListener('click', function () {
                    close();
                    if (action.onClick) {
                        action.onClick();
                    }
                });
            }
            control.className = 'btn btn-' + (action.kind || 'secondary');
            control.textContent = action.label;
            actions.appendChild(control);
            if (action.kind === 'primary') {
                focusTarget = control;
            }
        });

        dialog.appendChild(title);
        dialog.appendChild(text);
        dialog.appendChild(actions);
        dialog.addEventListener('close', function () { dialog.remove(); });
        document.body.appendChild(dialog);
        if (typeof dialog.showModal === 'function') {
            dialog.showModal();
        } else {
            dialog.setAttribute('open', '');
        }
        if (focusTarget) {
            focusTarget.focus();
        }
    }

    /*
     * Student dashboard: "+ New Registration" first points to an application that is still open
     * (anything but Approved or Rejected), so students do not pile up duplicates by mistake.
     * Reads the rows of the applications table (data-app-ref, data-app-status, data-app-edit/-track links).
     */
    document.addEventListener('click', function (event) {
        if (!(event.target instanceof Element) || event.button !== 0
            || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) {
            return;
        }
        var newLink = event.target.closest('a[data-new-application]');
        if (!newLink) {
            return;
        }
        var openRow = null;
        document.querySelectorAll('tr[data-app-status]').forEach(function (row) {
            var status = row.getAttribute('data-app-status');
            if (status === 'Approved' || status === 'Rejected') {
                return;
            }
            // Prefer an application the student can still edit.
            if (!openRow || (!openRow.querySelector('[data-app-edit]') && row.querySelector('[data-app-edit]'))) {
                openRow = row;
            }
        });
        if (!openRow) {
            return;
        }
        event.preventDefault();
        var ref = openRow.getAttribute('data-app-ref');
        var status = openRow.getAttribute('data-app-status');
        var editLink = openRow.querySelector('[data-app-edit]');
        var trackLink = openRow.querySelector('[data-app-track]');
        var goTo = editLink || trackLink;
        openChoiceDialog({
            title: 'You already have an application',
            text: 'Your application ' + ref + ' is "' + status + '". '
                + (editLink
                    ? 'You can continue it instead of starting a new one.'
                    : 'The registrar is still working on it, so a new one is usually not needed.'),
            actions: [
                { label: 'Cancel' },
                { label: 'Start a new one anyway', href: newLink.href },
                goTo ? { label: editLink ? editLink.textContent.trim() : 'View it', kind: 'primary', href: goTo.href } : null
            ].filter(Boolean)
        });
    });

    /*
     * Review page: before "Approve & Enroll", say how many documents are not verified yet.
     * Counts the document rows (tr[data-doc-status]) on the page, shows a note above the
     * decision buttons, and adds the same warning to the Approve question.
     */
    var approveButton = document.querySelector('button[data-doc-check]');
    if (approveButton) {
        var docStatuses = Array.prototype.map.call(document.querySelectorAll('tr[data-doc-status]'), function (row) {
            return row.getAttribute('data-doc-status');
        });
        var pendingDocs = docStatuses.filter(function (s) { return s === 'Pending'; }).length;
        var rejectedDocs = docStatuses.filter(function (s) { return s === 'Rejected'; }).length;
        var otherDocs = docStatuses.length - pendingDocs - rejectedDocs
            - docStatuses.filter(function (s) { return s === 'Verified'; }).length;
        var notVerified = pendingDocs + rejectedDocs + otherDocs;
        var docWarning = '';
        if (docStatuses.length === 0) {
            docWarning = 'No documents have been uploaded for this application yet.';
        } else if (notVerified > 0) {
            var parts = [];
            if (pendingDocs) { parts.push(pendingDocs + ' pending'); }
            if (rejectedDocs) { parts.push(rejectedDocs + ' rejected'); }
            if (otherDocs) { parts.push(otherDocs + ' other'); }
            docWarning = notVerified + ' of ' + docStatuses.length + ' uploaded document'
                + (docStatuses.length === 1 ? ' is' : 's are') + ' not verified yet (' + parts.join(', ') + ').';
        }
        if (docWarning) {
            var note = document.createElement('p');
            note.className = 'doc-check-note form-full';
            note.setAttribute('role', 'status');
            note.textContent = docWarning + (docStatuses.length === 0
                ? ' Ask the student to upload them first.'
                : ' Check the documents below before approving.');
            var actionsRow = approveButton.closest('.form-actions');
            if (actionsRow) {
                actionsRow.parentNode.insertBefore(note, actionsRow);
            }
            approveButton.setAttribute('data-confirm', 'Warning: ' + docWarning
                + '\n\nApprove this application and enroll the student anyway?');
        }
    }

    /*
     * Requirements page: "Replace" on a pending or rejected document fills in the upload form
     * (same requirement type) and moves to the file field. The upload itself is the normal one.
     */
    document.addEventListener('click', function (event) {
        if (!(event.target instanceof Element)) {
            return;
        }
        var replaceButton = event.target.closest('[data-replace-req]');
        var typeSelect = document.getElementById('requirement_id');
        var fileInput = document.getElementById('document_file');
        if (!replaceButton || !typeSelect || !fileInput) {
            return;
        }
        var reqId = replaceButton.getAttribute('data-replace-req');
        var reqName = replaceButton.getAttribute('data-replace-name') || 'this requirement';
        typeSelect.value = reqId;
        var note = document.getElementById('replace-note');
        if (!note) {
            note = document.createElement('p');
            note.id = 'replace-note';
            note.className = 'form-note form-full';
            note.setAttribute('role', 'status');
            var actionsRow = fileInput.form ? fileInput.form.querySelector('.form-actions') : null;
            if (actionsRow) {
                actionsRow.parentNode.insertBefore(note, actionsRow);
            }
        }
        note.textContent = typeSelect.value === reqId
            ? 'Replacing "' + reqName + '". Choose the new file, then press Upload Requirement. The old file stays on the list so the registrar can compare.'
            : 'This requirement is no longer in the list. Pick the right type above, then upload the new file.';
        fileInput.scrollIntoView({ block: 'center' });
        fileInput.focus();
    });

    // Tracking page: "Print Certificate" prints only the Certificate of Registration (see .print-cor in style.css).
    document.addEventListener('click', function (event) {
        if (!(event.target instanceof Element) || !event.target.closest('[data-print-cor]')) {
            return;
        }
        document.body.classList.add('print-cor');
        window.print();
    });
    window.addEventListener('afterprint', function () {
        document.body.classList.remove('print-cor');
    });

    // Reports: a small bar and a share (%) next to each number in tables marked data-bars.
    // The numbers come from the table itself; the last cell of each row holds the count.
    document.querySelectorAll('table[data-bars]').forEach(function (table) {
        var cells = Array.prototype.map.call(table.querySelectorAll('tbody tr'), function (row) {
            return row.cells[row.cells.length - 1];
        }).filter(Boolean);
        var values = cells.map(function (cell) {
            return Math.max(0, parseInt(cell.textContent.replace(/[^0-9]/g, ''), 10) || 0);
        });
        var max = Math.max.apply(null, values.concat([0]));
        var total = values.reduce(function (sum, value) { return sum + value; }, 0);

        cells.forEach(function (cell, i) {
            var wrap = document.createElement('div');
            wrap.className = 'bar-cell';

            var track = document.createElement('span');
            track.className = 'bar-track';
            track.setAttribute('aria-hidden', 'true');
            var fill = document.createElement('span');
            fill.className = 'bar-fill';
            fill.style.width = (max > 0 ? (values[i] / max) * 100 : 0) + '%';
            track.appendChild(fill);

            var count = document.createElement('span');
            count.className = 'bar-count';
            while (cell.firstChild) {
                count.appendChild(cell.firstChild);
            }

            var share = document.createElement('small');
            share.className = 'bar-share';
            share.textContent = (total > 0 ? Math.round((values[i] / total) * 100) : 0) + '%';

            wrap.appendChild(track);
            wrap.appendChild(count);
            wrap.appendChild(share);
            cell.appendChild(wrap);
        });
        table.classList.add('has-bars');
    });

    // Audit logs: quick filters (date, user, words) and a CSV download of the rows shown.
    // Works only on the rows already on the page; it never asks the server for more.
    var logTools = document.querySelector('[data-log-tools]');
    var logTable = document.querySelector('table[data-log-table]');
    if (logTools && logTable) {
        var logRows = Array.prototype.slice.call(logTable.tBodies[0].rows);
        var fromInput = document.getElementById('log-from');
        var toInput = document.getElementById('log-to');
        var userSelect = document.getElementById('log-user');
        var searchInput = document.getElementById('log-search');
        var countText = logTools.querySelector('[data-log-count]');
        var emptyNote = document.querySelector('[data-log-empty]');

        // Fill the user list from the rows (sorted, no repeats).
        var actors = [];
        logRows.forEach(function (row) {
            var actor = row.getAttribute('data-actor') || '';
            if (actor && actors.indexOf(actor) === -1) {
                actors.push(actor);
            }
        });
        actors.sort(function (a, b) { return a.localeCompare(b); }).forEach(function (actor) {
            var option = document.createElement('option');
            option.value = actor;
            option.textContent = actor;
            userSelect.appendChild(option);
        });

        var applyLogFilters = function () {
            var from = fromInput.value;
            var to = toInput.value;
            var user = userSelect.value;
            var words = searchInput.value.trim().toLowerCase();
            var shown = 0;
            logRows.forEach(function (row) {
                var date = row.getAttribute('data-date') || '';
                var match = (!from || date >= from)
                    && (!to || date <= to)
                    && (!user || row.getAttribute('data-actor') === user)
                    && (!words || row.textContent.toLowerCase().indexOf(words) !== -1);
                row.hidden = !match;
                if (match) {
                    shown += 1;
                }
            });
            countText.textContent = 'Showing ' + shown + ' of ' + logRows.length + ' events on this page.';
            emptyNote.hidden = shown !== 0;
            logTable.parentNode.hidden = shown === 0;
        };

        [fromInput, toInput, userSelect].forEach(function (field) {
            field.addEventListener('change', applyLogFilters);
        });
        searchInput.addEventListener('input', applyLogFilters);

        logTools.querySelector('[data-log-clear]').addEventListener('click', function () {
            fromInput.value = '';
            toInput.value = '';
            userSelect.value = '';
            searchInput.value = '';
            applyLogFilters();
        });

        // CSV: one line per shown row. Cells starting with = + - @ get a ' in front,
        // so a spreadsheet does not run them as a formula.
        var csvCell = function (text) {
            var value = text.replace(/\s+/g, ' ').trim();
            if (/^[=+\-@]/.test(value)) {
                value = "'" + value;
            }
            return '"' + value.replace(/"/g, '""') + '"';
        };
        logTools.querySelector('[data-log-csv]').addEventListener('click', function () {
            var lines = [Array.prototype.map.call(logTable.tHead.rows[0].cells, function (cell) {
                return csvCell(cell.textContent);
            }).join(',')];
            logRows.forEach(function (row) {
                if (!row.hidden) {
                    lines.push(Array.prototype.map.call(row.cells, function (cell) {
                        return csvCell(cell.textContent);
                    }).join(','));
                }
            });
            var blob = new Blob(['﻿' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8' });
            var link = document.createElement('a');
            var today = new Date();
            var stamp = today.getFullYear() + '-' + ('0' + (today.getMonth() + 1)).slice(-2) + '-' + ('0' + today.getDate()).slice(-2);
            link.href = URL.createObjectURL(blob);
            link.download = 'audit-logs-' + stamp + '.csv';
            document.body.appendChild(link);
            link.click();
            link.remove();
            window.setTimeout(function () { URL.revokeObjectURL(link.href); }, 1000);
        });

        logTools.hidden = false;
        applyLogFilters();
    }

    /*
     * Sign-out warning (signed-in users only).
     * The server forgets a session after about 24 minutes without a request
     * (session.gc_maxlifetime = 1440; see ForBackendDev.md B10). Typing in a form
     * sends nothing, so a slow student could lose a half-filled form.
     *  - While the user is busy on the page, the session is refreshed quietly
     *    (at most every 10 minutes) by loading help.php in the background.
     *  - After 21 quiet minutes, a window offers "Stay signed in".
     *  - Open tabs share the time of the last request (localStorage).
     */
    var signedInRole = document.body.getAttribute('data-role');
    if (signedInRole && scriptSrc && window.fetch && window.URL) {
        var SESSION_MS = 120 * 60 * 1000;
        var WARN_MS = 115 * 60 * 1000;
        var QUIET_REFRESH_MS = 10 * 60 * 1000;
        var PING_KEY = 'wmsu-session-ping';
        var pingUrl = new URL('session_ping.php', scriptSrc).href;
        var logoutUrl = new URL('logout.php', scriptSrc).href;
        var loginUrl = new URL('login.php', scriptSrc).href;
        var memoryPing = Date.now();
        var lastActivity = 0;
        var checking = false;
        var signedOutShown = false;

        var readPing = function () {
            try {
                var stored = parseInt(window.localStorage.getItem(PING_KEY), 10);
                return isNaN(stored) ? memoryPing : stored;
            } catch (err) {
                return memoryPing;
            }
        };
        var writePing = function (time) {
            memoryPing = time;
            try {
                window.localStorage.setItem(PING_KEY, String(time));
            } catch (err) {
                /* storage blocked: this tab keeps its own time */
            }
        };
        writePing(Date.now()); // loading this page was a request

        // Ping session_ping.php (no database). Resolves true if HTTP 204.
        var refreshSession = function () {
            return window.fetch(pingUrl, { credentials: 'same-origin', cache: 'no-store' })
                .then(function (response) {
                    var stillSignedIn = response.status === 204;
                    if (stillSignedIn) {
                        writePing(Date.now());
                    }
                    return stillSignedIn;
                });
        };

        var sessionDialog = null;
        var sessionTitle = null;
        var sessionText = null;
        var signOutLink = null;
        var stayButton = null;

        var buildSessionDialog = function () {
            sessionDialog = document.createElement('dialog');
            sessionDialog.className = 'session-dialog';
            sessionDialog.setAttribute('aria-labelledby', 'session-dialog-title');
            sessionDialog.setAttribute('aria-describedby', 'session-dialog-text');

            sessionTitle = document.createElement('h2');
            sessionTitle.id = 'session-dialog-title';
            sessionTitle.textContent = 'Still there?';
            sessionText = document.createElement('p');
            sessionText.id = 'session-dialog-text';

            var actions = document.createElement('div');
            actions.className = 'session-dialog-actions';
            signOutLink = document.createElement('button');
            signOutLink.type = 'button';
            signOutLink.className = 'btn btn-secondary';
            signOutLink.textContent = 'Sign out now';
            signOutLink.addEventListener('click', function () {
                var logoutForm = document.querySelector('form[action$="logout.php"]');
                if (logoutForm) {
                    allowUnload();
                    logoutForm.submit();
                } else {
                    window.location.href = loginUrl;
                }
            });
            stayButton = document.createElement('button');
            stayButton.type = 'button';
            stayButton.className = 'btn btn-primary';
            stayButton.textContent = 'Stay signed in';
            stayButton.addEventListener('click', staySignedIn);
            actions.appendChild(signOutLink);
            actions.appendChild(stayButton);

            sessionDialog.appendChild(sessionTitle);
            sessionDialog.appendChild(sessionText);
            sessionDialog.appendChild(actions);
            // Esc means "I am here": treat it like "Stay signed in".
            sessionDialog.addEventListener('cancel', function (event) {
                if (signedOutShown) {
                    return; // already signed out: Esc just closes the window
                }
                event.preventDefault();
                staySignedIn();
            });
            document.body.appendChild(sessionDialog);
        };

        var openSessionDialog = function () {
            if (!sessionDialog) {
                buildSessionDialog();
            }
            if (!sessionDialog.open) {
                if (typeof sessionDialog.showModal === 'function') {
                    sessionDialog.showModal();
                } else {
                    sessionDialog.setAttribute('open', '');
                }
                stayButton.focus();
            }
        };

        var closeSessionDialog = function () {
            if (sessionDialog && sessionDialog.open) {
                if (typeof sessionDialog.close === 'function') {
                    sessionDialog.close();
                } else {
                    sessionDialog.removeAttribute('open');
                }
            }
        };

        var showSignedOut = function () {
            if (signedOutShown) {
                return;
            }
            signedOutShown = true;
            openSessionDialog();
            sessionTitle.textContent = 'Signed out';
            // "Close" lets the user copy what they typed before leaving the page.
            var closeButton = document.createElement('button');
            closeButton.type = 'button';
            closeButton.className = 'btn btn-secondary';
            closeButton.textContent = 'Close';
            closeButton.addEventListener('click', closeSessionDialog);
            signOutLink.replaceWith(closeButton);
            sessionText.textContent = 'You were signed out. Copy anything you typed on this page, then sign in again.';
            var signIn = document.createElement('a');
            signIn.className = 'btn btn-primary';
            signIn.href = loginUrl;
            signIn.textContent = 'Sign in again';
            stayButton.replaceWith(signIn);
            signIn.focus();
        };

        function staySignedIn() {
            if (checking || !stayButton.isConnected) {
                return;
            }
            checking = true;
            stayButton.disabled = true;
            stayButton.textContent = 'Checking…';
            refreshSession().then(function (stillSignedIn) {
                if (stillSignedIn) {
                    closeSessionDialog();
                } else {
                    showSignedOut();
                }
            }).catch(function () {
                sessionText.textContent = 'Could not reach the server. Check your connection, then try again.';
            }).then(function () {
                checking = false;
                stayButton.disabled = false;
                stayButton.textContent = 'Stay signed in';
            });
        }

        var updateSessionText = function (quietMs) {
            var left = Math.max(0, SESSION_MS - quietMs);
            if (left > 0) {
                var seconds = Math.ceil(left / 1000);
                var clock = Math.floor(seconds / 60) + ':' + ('0' + (seconds % 60)).slice(-2);
                sessionText.textContent = 'Nothing has been sent to the server for a while. For your safety you will be signed out in about '
                    + clock + '. Anything you have not saved would be lost.';
            } else {
                sessionText.textContent = 'You may already be signed out. Press "Stay signed in" to check.';
            }
        };

        ['keydown', 'pointerdown', 'input', 'wheel', 'touchstart'].forEach(function (type) {
            document.addEventListener(type, function () { lastActivity = Date.now(); }, { passive: true, capture: true });
        });

        window.setInterval(function () {
            if (checking || (stayButton && !stayButton.isConnected)) {
                return;
            }
            var lastPing = readPing();
            var quiet = Date.now() - lastPing;
            if (sessionDialog && sessionDialog.open) {
                if (quiet < WARN_MS) {
                    closeSessionDialog(); // another tab kept the session alive
                } else {
                    updateSessionText(quiet);
                }
                return;
            }
            if (lastActivity > lastPing && quiet >= QUIET_REFRESH_MS) {
                checking = true;
                refreshSession().then(function (stillSignedIn) {
                    if (!stillSignedIn) {
                        showSignedOut();
                    }
                }).catch(function () { /* offline: try again on the next tick */ }).then(function () {
                    checking = false;
                });
                return;
            }
            if (quiet >= WARN_MS) {
                openSessionDialog();
                updateSessionText(quiet);
            }
        }, 1000);
    }

    /*
     * Character counter for long text boxes. maxlength (from the database column size) stops typing
     * at the limit; this shows "90 / 100 characters" once the text gets close, so it is clear why.
     * Only for boxes that allow 50 or more characters, never for passwords.
     */
    document.addEventListener('input', function (event) {
        var field = event.target;
        if (!(field instanceof HTMLInputElement || field instanceof HTMLTextAreaElement) || field.type === 'password') {
            return;
        }
        var max = parseInt(field.getAttribute('maxlength'), 10);
        if (!max || max < 50) {
            return;
        }
        var counter = field.nextElementSibling && field.nextElementSibling.classList.contains('char-count')
            ? field.nextElementSibling
            : null;
        var length = field.value.length;
        if (length < Math.floor(max * 0.8)) {
            if (counter) {
                counter.hidden = true;
            }
            return;
        }
        if (!counter) {
            counter = document.createElement('small');
            counter.className = 'char-count';
            field.insertAdjacentElement('afterend', counter);
        }
        counter.hidden = false;
        counter.classList.toggle('is-full', length >= max);
        counter.textContent = length + ' / ' + max + ' characters' + (length >= max ? ' (limit reached)' : '');
    });

    /*
     * Warn before leaving a page with unsaved typing (the browser asks "Leave site?").
     * Watches forms that save something (method="post"), except the sign-in form.
     * A field counts when it has a name (so it would be sent) and differs from what the page loaded with.
     * If the page shows a form error box (role="alert"), the values shown were not saved yet,
     * so those forms count as changed from the start. Sending a form never warns for that form.
     */
    function isWatchedForm(form) {
        return form instanceof HTMLFormElement
            && (form.getAttribute('method') || '').toLowerCase() === 'post'
            && !/(^|\/)login\.php$/.test(form.getAttribute('action') || '');
    }

    function fieldChanged(field) {
        if (!field.name || field.disabled) {
            return false;
        }
        if (field instanceof HTMLSelectElement) {
            if (field.multiple) {
                return Array.prototype.some.call(field.options, function (option) {
                    return option.selected !== option.defaultSelected;
                });
            }
            var defaultIndex = 0;
            Array.prototype.forEach.call(field.options, function (option, index) {
                if (option.defaultSelected) {
                    defaultIndex = index;
                }
            });
            return field.options.length > 0 && field.selectedIndex !== defaultIndex;
        }
        if (field instanceof HTMLTextAreaElement) {
            return field.value !== field.defaultValue;
        }
        if (!(field instanceof HTMLInputElement)) {
            return false;
        }
        switch (field.type) {
            case 'hidden':
            case 'submit':
            case 'button':
            case 'reset':
            case 'image':
                return false;
            case 'checkbox':
            case 'radio':
                return field.checked !== field.defaultChecked;
            case 'file':
                return field.value !== '';
            default:
                return field.value !== field.defaultValue;
        }
    }

    var formErrorShown = !!document.querySelector('main .alert-error[role="alert"]');
    var sendingForm = null;
    var unsavedWarningOn = false;

    function formHasUnsavedChanges(form) {
        if (form === sendingForm) {
            return false;
        }
        var fields = Array.prototype.slice.call(form.elements);
        if (formErrorShown && fields.some(function (field) {
            return field.name && (field instanceof HTMLTextAreaElement
                || (field instanceof HTMLInputElement && /^(text|email|tel|date|number|search|url)$/.test(field.type)))
                && field.defaultValue !== '';
        })) {
            return true; // typed values came back with an error and are not saved yet
        }
        return fields.some(fieldChanged);
    }

    function warnBeforeLeaving(event) {
        event.preventDefault();
        event.returnValue = '';
        return '';
    }

    function updateUnsavedWarning() {
        var changed = Array.prototype.some.call(document.forms, function (form) {
            return isWatchedForm(form) && formHasUnsavedChanges(form);
        });
        if (changed && !unsavedWarningOn) {
            window.addEventListener('beforeunload', warnBeforeLeaving);
            unsavedWarningOn = true;
        } else if (!changed && unsavedWarningOn) {
            window.removeEventListener('beforeunload', warnBeforeLeaving);
            unsavedWarningOn = false;
        }
    }

    ['input', 'change'].forEach(function (type) {
        document.addEventListener(type, function (event) {
            var form = event.target && event.target.form;
            if (!form || !isWatchedForm(form)) {
                return;
            }
            if (form === sendingForm) {
                sendingForm = null; // typing again after pressing a button (e.g. the page did not leave)
            }
            updateUnsavedWarning();
        });
    });

    // Runs after the checks above: only a form that is really being sent is let go.
    document.addEventListener('submit', function (event) {
        if (!event.defaultPrevented && isWatchedForm(event.target)) {
            sendingForm = event.target;
            updateUnsavedWarning();
        }
    });

    window.addEventListener('pageshow', function () {
        sendingForm = null;
        updateUnsavedWarning();
    });
    updateUnsavedWarning();

    /*
     * Drag-and-drop upload area for file boxes with data-max-bytes (student/requirements.php).
     * The normal "Choose file" button stays inside it. Before upload the browser checks the type
     * (from the accept list), that the file is not empty and not over data-max-bytes, and warns
     * (without blocking) above data-warn-bytes. The server still checks the real file content.
     */
    function formatBytes(bytes) {
        if (bytes >= 1024 * 1024) {
            return (bytes / (1024 * 1024)).toFixed(1).replace(/\.0$/, '') + ' MB';
        }
        return Math.max(1, Math.round(bytes / 1024)) + ' KB';
    }

    function dragHasFiles(event) {
        return !!event.dataTransfer && Array.prototype.indexOf.call(event.dataTransfer.types || [], 'Files') !== -1;
    }

    var dropInputs = document.querySelectorAll('input[type="file"][data-max-bytes]');
    dropInputs.forEach(function (input) {
        var maxBytes = parseInt(input.getAttribute('data-max-bytes'), 10) || 0;
        var warnBytes = parseInt(input.getAttribute('data-warn-bytes'), 10) || 0;
        var allowed = (input.getAttribute('accept') || '').split(',').map(function (ext) {
            return ext.trim().toLowerCase();
        }).filter(Boolean);
        var allowedNames = allowed.map(function (ext) {
            return ext.replace('.', '').toUpperCase();
        }).filter(function (name, index, list) {
            return name !== 'JPEG' && list.indexOf(name) === index;
        });
        var allowedText = allowedNames.length > 1
            ? allowedNames.slice(0, -1).join(', ') + ' or ' + allowedNames[allowedNames.length - 1]
            : allowedNames.join('');

        var zone = document.createElement('div');
        zone.className = 'drop-zone';
        var hint = document.createElement('p');
        hint.className = 'drop-hint';
        hint.textContent = 'Drag a file here, or use the button below.';
        var limits = document.createElement('p');
        limits.className = 'drop-limits';
        limits.textContent = allowedText + (maxBytes ? ' · up to ' + formatBytes(maxBytes) : '');
        var chosen = document.createElement('div');
        chosen.className = 'drop-chosen';
        chosen.hidden = true;
        var message = document.createElement('p');
        message.className = 'drop-message';
        message.id = (input.id || 'file') + '-check';
        message.setAttribute('aria-live', 'polite');
        message.hidden = true;
        input.parentNode.insertBefore(zone, input);
        zone.appendChild(hint);
        zone.appendChild(input);
        zone.appendChild(limits);
        zone.appendChild(chosen);
        zone.appendChild(message);
        input.setAttribute('aria-describedby', message.id);

        var previewUrl = null;
        var extraDropped = 0;

        var showMessage = function (text, kind) {
            message.textContent = text;
            message.className = 'drop-message is-' + kind;
            message.hidden = text === '';
        };

        var problemWith = function (file) {
            var name = file.name || 'This file';
            var dot = name.lastIndexOf('.');
            var ext = dot >= 0 ? name.slice(dot).toLowerCase() : '';
            if (allowed.length && allowed.indexOf(ext) === -1) {
                if (ext === '.heic' || ext === '.heif') {
                    return 'iPhone photos (HEIC) cannot be uploaded. Save or share the photo as JPG (or take a screenshot of it), then upload that.';
                }
                return '"' + name + '" is not a ' + allowedText + ' file. Please choose a ' + allowedText + ' file.';
            }
            if (file.size === 0) {
                return '"' + name + '" is empty (0 bytes). Please choose the file again.';
            }
            if (maxBytes && file.size > maxBytes) {
                return '"' + name + '" is ' + formatBytes(file.size) + ', over the ' + formatBytes(maxBytes)
                    + ' limit. Scan it at a lower quality or save a smaller copy, then try again.';
            }
            return '';
        };

        var useChosenFile = function () {
            chosen.textContent = '';
            chosen.hidden = true;
            if (previewUrl) {
                URL.revokeObjectURL(previewUrl);
                previewUrl = null;
            }
            zone.classList.remove('has-file', 'has-error');
            var file = input.files && input.files[0];
            if (!file) {
                showMessage('', 'ok');
                return;
            }
            var problem = problemWith(file);
            if (problem) {
                input.value = '';
                zone.classList.add('has-error');
                showMessage(problem, 'error');
                return;
            }
            zone.classList.add('has-file');
            if (/^image\/(jpeg|png)$/.test(file.type) && window.URL && URL.createObjectURL) {
                previewUrl = URL.createObjectURL(file);
                var thumb = document.createElement('img');
                thumb.className = 'drop-thumb';
                thumb.alt = '';
                // A picture the browser cannot open is probably damaged; the server would refuse it too.
                thumb.addEventListener('error', function () {
                    var tile = document.createElement('span');
                    tile.className = 'drop-icon';
                    tile.setAttribute('aria-hidden', 'true');
                    tile.textContent = (file.name.split('.').pop() || 'IMG').toUpperCase().slice(0, 4);
                    if (thumb.parentNode) {
                        thumb.parentNode.replaceChild(tile, thumb);
                    }
                    showMessage('This picture could not be opened here, so it may be damaged and the server may refuse it. If so, take the photo or scan again.', 'warn');
                });
                thumb.src = previewUrl;
                chosen.appendChild(thumb);
            } else {
                var icon = document.createElement('span');
                icon.className = 'drop-icon';
                icon.setAttribute('aria-hidden', 'true');
                icon.textContent = (file.name.split('.').pop() || 'FILE').toUpperCase().slice(0, 4);
                chosen.appendChild(icon);
            }
            var info = document.createElement('span');
            info.className = 'drop-file';
            var fileName = document.createElement('strong');
            fileName.textContent = file.name;
            info.appendChild(fileName);
            info.appendChild(document.createTextNode(' · ' + formatBytes(file.size)));
            chosen.appendChild(info);
            chosen.hidden = false;

            var note = extraDropped > 0 ? ' Only this one was used: upload one file at a time.' : '';
            extraDropped = 0;
            if (warnBytes && file.size > warnBytes) {
                showMessage('This file is ' + formatBytes(file.size) + '. Right now the server may refuse files over '
                    + formatBytes(warnBytes) + '. If the upload fails, save a smaller copy.' + note, 'warn');
            } else {
                showMessage('Ready. Press "Upload Requirement" to send it.' + note, 'ok');
            }
        };
        input.addEventListener('change', useChosenFile);

        var dragDepth = 0;
        zone.addEventListener('dragenter', function (event) {
            if (dragHasFiles(event)) {
                event.preventDefault();
                dragDepth += 1;
                zone.classList.add('is-over');
            }
        });
        zone.addEventListener('dragover', function (event) {
            if (dragHasFiles(event)) {
                event.preventDefault();
                event.dataTransfer.dropEffect = 'copy';
            }
        });
        zone.addEventListener('dragleave', function () {
            dragDepth = Math.max(0, dragDepth - 1);
            if (dragDepth === 0) {
                zone.classList.remove('is-over');
            }
        });
        zone.addEventListener('drop', function (event) {
            if (!dragHasFiles(event)) {
                return;
            }
            event.preventDefault();
            dragDepth = 0;
            zone.classList.remove('is-over');
            var files = event.dataTransfer.files;
            if (!files || files.length === 0) {
                return;
            }
            try {
                var picked = new DataTransfer();
                picked.items.add(files[0]);
                input.files = picked.files;
            } catch (error) {
                showMessage('This browser cannot take dropped files here. Please use the button instead.', 'error');
                return;
            }
            extraDropped = files.length - 1;
            input.dispatchEvent(new Event('change', { bubbles: true }));
        });
    });

    // On a page with an upload area, a file dropped anywhere else must not open in the browser (and leave the page).
    if (dropInputs.length > 0) {
        ['dragover', 'drop'].forEach(function (type) {
            window.addEventListener(type, function (event) {
                if (dragHasFiles(event) && !(event.target instanceof Element && event.target.closest('.drop-zone'))) {
                    event.preventDefault();
                    if (type === 'dragover') {
                        event.dataTransfer.dropEffect = 'none';
                    }
                }
            });
        });
    }

    /*
     * Pages for long lists. Every data table, and every list marked data-paginate (its direct
     * children are the items), with more than 5 items gets "Rows per page" (5, 10, 15 ... 50),
     * "Showing 11–20 of 37" and page buttons. The choice is remembered per list in this browser.
     * Skipped: tables with data-no-paging (the audit log, paged by the server) and the report
     * summaries (data-bars). All items stay on the page (and in print); only the view changes.
     */
    var PAGE_SIZES = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50];
    var DEFAULT_PAGE_SIZE = 10;

    function readSavedPageSize(key) {
        try {
            var saved = parseInt(window.localStorage.getItem(key), 10);
            return PAGE_SIZES.indexOf(saved) !== -1 ? saved : DEFAULT_PAGE_SIZE;
        } catch (error) {
            return DEFAULT_PAGE_SIZE;
        }
    }

    function savePageSize(key, size) {
        try {
            window.localStorage.setItem(key, String(size));
        } catch (error) { /* private window: just do not remember it */ }
    }

    function addPager(items, wrapper, listName, storageKey, itemWord) {
        if (items.length <= PAGE_SIZES[0]) {
            return;
        }
        var pageSize = readSavedPageSize(storageKey);
        var page = 1;

        var pager = document.createElement('nav');
        pager.className = 'table-pager';
        pager.setAttribute('aria-label', 'Pages of ' + listName);

        var sizeLabel = document.createElement('label');
        sizeLabel.className = 'pager-size';
        sizeLabel.appendChild(document.createTextNode(itemWord + ' per page '));
        var sizeSelect = document.createElement('select');
        PAGE_SIZES.forEach(function (size) {
            var option = document.createElement('option');
            option.value = String(size);
            option.textContent = String(size);
            sizeSelect.appendChild(option);
        });
        sizeSelect.value = String(pageSize);
        sizeLabel.appendChild(sizeSelect);

        var info = document.createElement('p');
        info.className = 'pager-info';
        info.setAttribute('aria-live', 'polite');

        var pages = document.createElement('div');
        pages.className = 'pager-pages';

        pager.appendChild(sizeLabel);
        pager.appendChild(info);
        pager.appendChild(pages);
        wrapper.insertAdjacentElement('afterend', pager);

        var draw;
        var makeButton = function (text, targetPage, ariaLabel, isCurrent, disabled) {
            var button = document.createElement('button');
            button.type = 'button';
            button.className = 'pager-btn' + (isCurrent ? ' is-current' : '');
            button.textContent = text;
            button.setAttribute('aria-label', ariaLabel);
            if (isCurrent) {
                button.setAttribute('aria-current', 'page');
            }
            button.disabled = !!disabled;
            button.addEventListener('click', function () {
                page = targetPage;
                draw();
                if (wrapper.getBoundingClientRect().top < 0) {
                    wrapper.scrollIntoView({ block: 'start' });
                }
            });
            return button;
        };

        // Page numbers to show: first, last and the ones next to the current page; gaps become "…".
        var pageList = function (total) {
            var list = [];
            for (var n = 1; n <= total; n += 1) {
                if (n === 1 || n === total || Math.abs(n - page) <= 1 || (page <= 3 && n <= 4) || (page >= total - 2 && n >= total - 3)) {
                    list.push(n);
                } else if (list[list.length - 1] !== '…') {
                    list.push('…');
                }
            }
            return list;
        };

        draw = function () {
            var total = Math.max(1, Math.ceil(items.length / pageSize));
            page = Math.min(Math.max(1, page), total);
            var first = (page - 1) * pageSize;
            var last = Math.min(first + pageSize, items.length);
            items.forEach(function (item, index) {
                item.classList.toggle('page-hidden', index < first || index >= last);
            });
            info.textContent = 'Showing ' + (first + 1) + '–' + last + ' of ' + items.length;

            pages.textContent = '';
            pages.appendChild(makeButton('‹ Prev', page - 1, 'Previous page', false, page === 1));
            pageList(total).forEach(function (entry) {
                if (entry === '…') {
                    var gap = document.createElement('span');
                    gap.className = 'pager-gap';
                    gap.setAttribute('aria-hidden', 'true');
                    gap.textContent = '…';
                    pages.appendChild(gap);
                } else {
                    pages.appendChild(makeButton(String(entry), entry, 'Page ' + entry, entry === page, false));
                }
            });
            pages.appendChild(makeButton('Next ›', page + 1, 'Next page', false, page === total));
        };

        sizeSelect.addEventListener('change', function () {
            var firstShown = (page - 1) * pageSize; // keep the first visible item on screen
            pageSize = parseInt(sizeSelect.value, 10) || DEFAULT_PAGE_SIZE;
            savePageSize(storageKey, pageSize);
            page = Math.floor(firstShown / pageSize) + 1;
            draw();
        });

        draw();
    }

    function listNameFor(element) {
        var heading = (element.closest('section, .card') || document).querySelector('h1, h2, h3');
        return heading ? heading.textContent.trim() : 'this list';
    }

    document.querySelectorAll('table').forEach(function (table, index) {
        if (table.hasAttribute('data-no-paging') || table.hasAttribute('data-bars') || !table.tBodies[0]) {
            return;
        }
        var rows = Array.prototype.filter.call(table.tBodies[0].rows, function (row) {
            // A single cell across the whole table is a "nothing here" message, not data.
            return !(row.cells.length === 1 && row.cells[0].colSpan > 1);
        });
        addPager(rows, table.closest('.table-responsive') || table, listNameFor(table),
            'wmsu-page-size:' + window.location.pathname + '#table' + index, 'Rows');
    });

    document.querySelectorAll('[data-paginate]').forEach(function (list, index) {
        addPager(Array.prototype.slice.call(list.children), list, listNameFor(list),
            'wmsu-page-size:' + window.location.pathname + '#list' + index, 'Items');
    });

    // A "Rows per page" box in a list paged by the server (audit log) reloads the list right away.
    document.addEventListener('change', function (event) {
        var select = event.target;
        if (select instanceof HTMLSelectElement && select.hasAttribute('data-autosubmit') && select.form) {
            if (typeof select.form.requestSubmit === 'function') {
                select.form.requestSubmit();
            } else {
                select.form.submit();
            }
        }
    });
})();
