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

    // Phone menu: the "Menu" button opens and closes the links drawer.
    var navToggle = document.querySelector('.nav-toggle');
    var navPanel = document.getElementById('site-nav');
    if (navToggle && navPanel) {
        var setMenuOpen = function (open) {
            navPanel.classList.toggle('is-open', open);
            navToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
        };
        navToggle.addEventListener('click', function () {
            setMenuOpen(navToggle.getAttribute('aria-expanded') !== 'true');
        });
        // Escape closes the menu and puts focus back on the button.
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
        var SESSION_MS = 24 * 60 * 1000;
        var WARN_MS = 21 * 60 * 1000;
        var QUIET_REFRESH_MS = 10 * 60 * 1000;
        var PING_KEY = 'wmsu-session-ping';
        var pingUrl = new URL('help.php', scriptSrc).href;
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

        // Load help.php (no database, no forms). Resolves true if still signed in.
        var refreshSession = function () {
            return window.fetch(pingUrl, { credentials: 'same-origin', cache: 'no-store' })
                .then(function (response) { return response.text(); })
                .then(function (html) {
                    var stillSignedIn = html.indexOf('data-role="' + signedInRole + '"') !== -1;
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
            signOutLink = document.createElement('a');
            signOutLink.className = 'btn btn-secondary';
            signOutLink.href = logoutUrl;
            signOutLink.textContent = 'Sign out now';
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
})();
