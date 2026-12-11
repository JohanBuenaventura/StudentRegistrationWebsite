/*
 * DEMO BUTTONS (simulation) - WMSU Registrar Portal
 * ---------------------------------------------------------------
 * Everything in this file is FAKE. It stands in for server features
 * that do not exist yet, so the pages can be tried and QA-tested.
 *
 *  - Nothing here talks to the server or the database.
 *  - Demo data is saved only in this browser (localStorage, keys "wmsu-demo:*").
 *  - Every fake control shows a small "Demo" tag.
 *
 * TO REMOVE ALL DEMO BUTTONS (when the backend is ready):
 *   1. delete sim.js and sim.css
 *   2. delete the "DEMO BUTTONS" block in includes/layout.php
 * Every demo feature is listed in ForBackendDev.md ("Demo buttons").
 */
(function () {
    'use strict';

    var PREFIX = 'wmsu-demo:';

    var Demo = {
        /* Who is signed in: "student", "registrar", "admin" or "" */
        role: document.body.getAttribute('data-role') || '',

        /* Name shown in the top bar (first line of the user pill) */
        userName: function () {
            var pill = document.querySelector('.user-pill');
            return pill && pill.firstChild ? pill.firstChild.textContent.trim() : '';
        },

        /* True when the current address ends with the given path, e.g. "/student/dashboard.php" */
        onPage: function (path) {
            return window.location.pathname.slice(-path.length) === path;
        },

        get: function (key, fallback) {
            try {
                var raw = window.localStorage.getItem(PREFIX + key);
                return raw === null ? fallback : JSON.parse(raw);
            } catch (err) {
                return fallback;
            }
        },

        set: function (key, value) {
            try {
                window.localStorage.setItem(PREFIX + key, JSON.stringify(value));
            } catch (err) {
                /* storage full or blocked: demo simply does not remember */
            }
        },

        clearAll: function () {
            try {
                Object.keys(window.localStorage).forEach(function (key) {
                    if (key.indexOf(PREFIX) === 0) {
                        window.localStorage.removeItem(key);
                    }
                });
            } catch (err) {
                /* ignore */
            }
        },

        /* Build an element: Demo.el('p', {className: 'x'}, ['text', otherNode]) */
        el: function (tag, props, children) {
            var node = document.createElement(tag);
            Object.keys(props || {}).forEach(function (name) {
                if (name === 'className') {
                    node.className = props[name];
                } else if (name === 'text') {
                    node.textContent = props[name];
                } else if (name.indexOf('on') === 0 && typeof props[name] === 'function') {
                    node.addEventListener(name.slice(2), props[name]);
                } else {
                    node.setAttribute(name, props[name]);
                }
            });
            (children || []).forEach(function (child) {
                if (child === null || child === undefined) {
                    return;
                }
                node.appendChild(typeof child === 'string' ? document.createTextNode(child) : child);
            });
            return node;
        },

        /* The small "Demo" tag placed next to every fake control */
        tag: function () {
            return Demo.el('span', {
                className: 'demo-tag',
                title: 'Demo only: this is not saved on the server yet'
            }, ['Demo']);
        },

        /* Short message in the bottom-right corner, read out by screen readers */
        toast: function (message) {
            var box = document.getElementById('demo-toasts');
            if (!box) {
                box = Demo.el('div', { id: 'demo-toasts', className: 'demo-toasts', role: 'status', 'aria-live': 'polite' });
                document.body.appendChild(box);
            }
            var item = Demo.el('div', { className: 'demo-toast' }, [Demo.tag(), ' ', message]);
            box.appendChild(item);
            while (box.children.length > 3) {
                box.removeChild(box.firstChild); // keep at most 3 messages on screen
            }
            window.setTimeout(function () {
                item.classList.add('is-leaving');
                window.setTimeout(function () { item.remove(); }, 300);
            }, 4200);
        },

        /*
         * A pop-up window built on <dialog> (keyboard friendly, Esc closes it).
         * Demo.dialog('Title', [nodes...], [{label, primary, onClick(close)}...])
         */
        dialog: function (title, bodyNodes, actions) {
            var dlg = Demo.el('dialog', { className: 'demo-dialog', 'aria-labelledby': 'demo-dialog-title' });
            var close = function () {
                if (dlg.open) {
                    dlg.close();
                }
                dlg.remove();
            };
            var buttons = (actions || [{ label: 'Close' }]).map(function (action) {
                return Demo.el('button', {
                    type: 'button',
                    className: 'btn ' + (action.primary ? 'btn-primary' : 'btn-secondary'),
                    onclick: function () {
                        if (action.onClick) {
                            action.onClick(close);
                        } else {
                            close();
                        }
                    }
                }, [action.label]);
            });
            dlg.appendChild(Demo.el('div', { className: 'demo-dialog-head' }, [
                Demo.el('h2', { id: 'demo-dialog-title', text: title }),
                Demo.tag()
            ]));
            dlg.appendChild(Demo.el('div', { className: 'demo-dialog-body' }, bodyNodes));
            dlg.appendChild(Demo.el('div', { className: 'demo-dialog-actions' }, buttons));
            dlg.addEventListener('close', function () { dlg.remove(); });
            document.body.appendChild(dlg);
            if (typeof dlg.showModal === 'function') {
                dlg.showModal();
            } else {
                dlg.setAttribute('open', '');
            }
            return { element: dlg, close: close };
        }
    };

    window.WMSUDemo = Demo;

    /* "Demo buttons on" bar with the "Reset demo data" button (bottom-left) */
    var bar = Demo.el('div', { className: 'demo-bar no-print' }, [
        Demo.tag(),
        Demo.el('span', { className: 'demo-bar-text', text: 'Demo buttons on' }),
        Demo.el('button', {
            type: 'button',
            className: 'demo-bar-reset',
            onclick: function () {
                if (window.confirm('Clear all demo data saved in this browser? Real records are not touched.')) {
                    Demo.clearAll();
                    window.location.reload();
                }
            }
        }, ['Reset demo data'])
    ]);
    document.body.appendChild(bar);

    /* ================================================================
     * DEMO FEATURES
     * Each feature below is one self-contained block.
     * ================================================================ */

    /* ---------------------------------------------------------------
     * DEMO: "Remove" an uploaded document (student/requirements.php)
     * Real version needs: a POST that deletes the student's own Pending or
     * Rejected document (row + file). See ForBackendDev.md B12.
     * Demo: only hides the row in this browser. The registrar still sees it.
     * --------------------------------------------------------------- */
    if (Demo.role === 'student' && Demo.onPage('/student/requirements.php')) {
        var removedDocs = Demo.get('removed-docs', []);
        var docRows = [];

        document.querySelectorAll('tbody tr').forEach(function (row) {
            var link = row.querySelector('a[href*="download_document.php?id="]');
            var badge = row.querySelector('.badge');
            var actions = row.querySelector('.actions-cell');
            if (!link || !badge || !actions) {
                return;
            }
            var match = /[?&]id=(\d+)/.exec(link.getAttribute('href'));
            var status = badge.textContent.trim();
            if (!match || (status !== 'Pending' && status !== 'Rejected')) {
                return;
            }
            var docId = match[1];
            var docName = row.cells[0] ? row.cells[0].textContent.trim() : 'this document';
            docRows.push({ id: docId, row: row });

            actions.appendChild(Demo.el('button', {
                type: 'button',
                className: 'btn btn-danger btn-sm',
                onclick: function () {
                    Demo.dialog('Remove this file?', [
                        Demo.el('p', {}, ['"' + docName + '" will be removed from your list.']),
                        Demo.el('p', { className: 'demo-note' }, ['Demo only: the file is just hidden in this browser. The registrar still sees it until the real feature is built.'])
                    ], [
                        { label: 'Cancel' },
                        {
                            label: 'Remove',
                            primary: true,
                            onClick: function (close) {
                                removedDocs.push(docId);
                                Demo.set('removed-docs', removedDocs);
                                close();
                                applyRemoved();
                                Demo.toast('"' + docName + '" removed from your list.');
                            }
                        }
                    ]);
                }
            }, ['Remove']));
            actions.appendChild(Demo.tag());
        });

        var hiddenNote = Demo.el('p', { className: 'demo-note demo-removed-note', hidden: 'hidden' });
        var applyRemoved = function () {
            var hiddenCount = 0;
            docRows.forEach(function (item) {
                var isRemoved = removedDocs.indexOf(item.id) !== -1;
                item.row.hidden = isRemoved;
                if (isRemoved) {
                    hiddenCount += 1;
                }
            });
            hiddenNote.textContent = '';
            hiddenNote.hidden = hiddenCount === 0;
            if (hiddenCount > 0) {
                hiddenNote.appendChild(Demo.tag());
                hiddenNote.appendChild(document.createTextNode(' ' + hiddenCount + ' removed file' + (hiddenCount === 1 ? '' : 's') + ' hidden. '));
                hiddenNote.appendChild(Demo.el('button', {
                    type: 'button',
                    className: 'demo-link-button',
                    onclick: function () {
                        removedDocs = removedDocs.filter(function (id) {
                            return !docRows.some(function (item) { return item.id === id; });
                        });
                        Demo.set('removed-docs', removedDocs);
                        applyRemoved();
                        Demo.toast('Removed files are shown again.');
                    }
                }, ['Undo']));
            }
        };
        if (docRows.length > 0) {
            var docTable = docRows[0].row.closest('.table-responsive');
            if (docTable) {
                docTable.parentNode.insertBefore(hiddenNote, docTable);
            }
            applyRemoved();
        }
    }

    /* ---------------------------------------------------------------
     * DEMO: passwords
     *  - "Forgot password?" on login.php
     *  - "Change password" for staff (registrar dashboard)
     *  - "Reset password" for each account in admin/users.php,
     *    plus the list of "forgot password" requests made in this browser
     * Real version needs: password_reset tokens + email, a change-password
     * POST for staff, and an admin reset action. See ForBackendDev.md B8.
     * Demo: no password is ever saved, sent or stored. Only the
     * "forgot password" request (username or email + time) is kept in this browser.
     * --------------------------------------------------------------- */
    var demoField = function (id, labelText, type) {
        return Demo.el('div', { className: 'form-group' }, [
            Demo.el('label', { 'for': id }, [labelText]),
            Demo.el('input', { type: type || 'text', id: id, autocomplete: 'off' })
        ]);
    };
    var demoError = function () {
        return Demo.el('p', { className: 'demo-error', role: 'alert', hidden: 'hidden' });
    };
    var showDemoError = function (box, message) {
        box.textContent = message;
        box.hidden = false;
    };

    if (!Demo.role && Demo.onPage('/login.php')) {
        var loginCard = document.querySelector('form[action="login.php"]');
        if (loginCard) {
            var forgotLine = Demo.el('p', { className: 'helper-note demo-forgot' }, [
                Demo.el('button', {
                    type: 'button',
                    className: 'demo-link-button',
                    onclick: function () {
                        var errorBox = demoError();
                        var dialog = Demo.dialog('Forgot your password?', [
                            Demo.el('p', {}, ['Type your username or the email on your account. We will send you a link to set a new password.']),
                            demoField('demo-forgot-who', 'Username or email'),
                            errorBox,
                            Demo.el('p', { className: 'demo-note' }, ['Demo only: no email is sent yet. Until then, ask the Office of the University Registrar.'])
                        ], [
                            { label: 'Cancel' },
                            {
                                label: 'Send reset link',
                                primary: true,
                                onClick: function (close) {
                                    var who = document.getElementById('demo-forgot-who').value.trim();
                                    if (who === '') {
                                        showDemoError(errorBox, 'Please type your username or email.');
                                        return;
                                    }
                                    var requests = Demo.get('reset-requests', []);
                                    requests.push({ who: who.slice(0, 100), at: new Date().toISOString() });
                                    Demo.set('reset-requests', requests);
                                    close();
                                    Demo.toast('If an account matches, a reset link would be emailed now. (No email was sent.)');
                                }
                            }
                        ]);
                        var whoInput = dialog.element.querySelector('#demo-forgot-who');
                        if (whoInput) {
                            whoInput.focus();
                        }
                    }
                }, ['Forgot password?']),
                ' ',
                Demo.tag()
            ]);
            loginCard.parentNode.insertBefore(forgotLine, loginCard.nextSibling);
        }
    }

    if ((Demo.role === 'registrar' || Demo.role === 'admin') && Demo.onPage('/registrar/dashboard.php')) {
        var mainArea = document.getElementById('main');
        if (mainArea) {
            mainArea.appendChild(Demo.el('section', { className: 'card demo-panel demo-account', 'aria-label': 'My account' }, [
                Demo.el('div', { className: 'card-header' }, [
                    Demo.el('div', {}, [
                        Demo.el('h2', {}, ['My account ', Demo.tag()]),
                        Demo.el('p', { className: 'subtitle' }, ['Change the password you use to sign in.'])
                    ]),
                    Demo.el('button', {
                        type: 'button',
                        className: 'btn btn-secondary btn-sm',
                        onclick: function () {
                            var errorBox = demoError();
                            var dialog = Demo.dialog('Change my password', [
                                demoField('demo-pw-current', 'Current password', 'password'),
                                demoField('demo-pw-new', 'New password (min. 8 characters)', 'password'),
                                demoField('demo-pw-confirm', 'Type the new password again', 'password'),
                                errorBox,
                                Demo.el('p', { className: 'demo-note' }, ['Demo only: nothing is saved and your old password keeps working. Please do not type a real password here.'])
                            ], [
                                { label: 'Cancel' },
                                {
                                    label: 'Change password',
                                    primary: true,
                                    onClick: function (close) {
                                        var current = document.getElementById('demo-pw-current').value;
                                        var next = document.getElementById('demo-pw-new').value;
                                        var again = document.getElementById('demo-pw-confirm').value;
                                        if (!current || !next || !again) {
                                            showDemoError(errorBox, 'Please fill in all three boxes.');
                                        } else if (next.length < 8) {
                                            showDemoError(errorBox, 'The new password must have at least 8 characters.');
                                        } else if (next !== again) {
                                            showDemoError(errorBox, 'The two new passwords do not match.');
                                        } else if (next === current) {
                                            showDemoError(errorBox, 'The new password must be different from the current one.');
                                        } else {
                                            close();
                                            Demo.toast('Password changed. (Demo: nothing was saved.)');
                                        }
                                    }
                                }
                            ]);
                            var first = dialog.element.querySelector('#demo-pw-current');
                            if (first) {
                                first.focus();
                            }
                        }
                    }, ['Change password'])
                ])
            ]));
        }
    }

    if (Demo.role === 'admin' && Demo.onPage('/admin/users.php')) {
        var accountsTable = document.querySelector('.table-responsive table');
        if (accountsTable) {
            accountsTable.querySelectorAll('tbody tr').forEach(function (row) {
                var lastCell = row.cells[row.cells.length - 1];
                var userCode = row.querySelector('td code');
                var nameEl = row.querySelector('td strong');
                var emailEl = row.querySelector('td small');
                if (!lastCell || !userCode) {
                    return;
                }
                var username = userCode.textContent.trim();
                var fullName = nameEl ? nameEl.textContent.trim() : username;
                var email = emailEl ? emailEl.textContent.trim() : '';
                lastCell.appendChild(Demo.el('div', { className: 'demo-row-actions' }, [
                    Demo.el('button', {
                        type: 'button',
                        className: 'btn btn-secondary btn-sm',
                        onclick: function () {
                            Demo.dialog('Reset password?', [
                                Demo.el('p', {}, [fullName + ' (@' + username + ') will get a one-time link to set a new password.']),
                                Demo.el('p', {}, [email
                                    ? 'The link goes to ' + email + '.'
                                    : 'This account has no email yet, so add one first.']),
                                Demo.el('p', { className: 'demo-note' }, ['Demo only: no email is sent and the password does not change.'])
                            ], [
                                { label: 'Cancel' },
                                {
                                    label: 'Send reset link',
                                    primary: true,
                                    onClick: function (close) {
                                        close();
                                        Demo.toast('Reset link sent to ' + fullName + '. (Demo: nothing was sent.)');
                                    }
                                }
                            ]);
                        }
                    }, ['Reset password']),
                    Demo.tag()
                ]));
            });

            // "Forgot password?" requests made on the sign in page in this browser
            var requests = Demo.get('reset-requests', []);
            var listCard = accountsTable.closest('.card');
            if (listCard && requests.length > 0) {
                var list = Demo.el('ul', { className: 'demo-request-list' });
                var drawRequests = function () {
                    list.textContent = '';
                    requests.forEach(function (request, index) {
                        list.appendChild(Demo.el('li', {}, [
                            Demo.el('span', {}, [request.who + ' · ' + new Date(request.at).toLocaleString()]),
                            Demo.el('button', {
                                type: 'button',
                                className: 'demo-link-button',
                                onclick: function () {
                                    requests.splice(index, 1);
                                    Demo.set('reset-requests', requests);
                                    drawRequests();
                                    Demo.toast('Request marked as done.');
                                }
                            }, ['Mark done'])
                        ]));
                    });
                    requestBox.hidden = requests.length === 0;
                };
                var requestBox = Demo.el('div', { className: 'demo-requests' }, [
                    Demo.el('h3', {}, ['Forgot-password requests ', Demo.tag()]),
                    list
                ]);
                listCard.appendChild(requestBox);
                drawRequests();
            }
        }
    }

    /* ---------------------------------------------------------------
     * DEMO: "Claim" an application (registrar/applications.php and
     * registrar/review_application.php), so two staff do not review the same one.
     * Real version needs: applications.claimed_by + claimed_at, a claim/release
     * POST, and the queue showing who claimed what.
     * Demo: claims are kept in this browser only (wmsu-demo:claims).
     * --------------------------------------------------------------- */
    if ((Demo.role === 'registrar' || Demo.role === 'admin')
        && (Demo.onPage('/registrar/applications.php') || Demo.onPage('/registrar/review_application.php'))) {
        var claims = Demo.get('claims', {});
        var me = Demo.userName() || 'You';
        var claimableStatuses = ['Submitted', 'Under Review', 'Requires Correction'];

        var drawClaim = function (box, appId, ref, compact) {
            box.textContent = '';
            var claim = claims[appId];
            if (!claim) {
                box.appendChild(Demo.el('button', {
                    type: 'button',
                    className: 'btn btn-secondary btn-sm',
                    onclick: function () {
                        claims[appId] = { by: me, at: new Date().toISOString() };
                        Demo.set('claims', claims);
                        drawClaim(box, appId, ref, compact);
                        Demo.toast('You claimed ' + ref + '. Other staff would see that it is yours.');
                    }
                }, ['Claim']));
            } else {
                var mine = claim.by === me;
                box.appendChild(Demo.el('span', { className: 'demo-claimed' + (mine ? ' is-mine' : '') }, [
                    mine ? 'Claimed by you' : 'Claimed by ' + claim.by
                ]));
                if (mine) {
                    box.appendChild(Demo.el('button', {
                        type: 'button',
                        className: 'demo-link-button',
                        onclick: function () {
                            delete claims[appId];
                            Demo.set('claims', claims);
                            drawClaim(box, appId, ref, compact);
                            Demo.toast('You released ' + ref + '.');
                        }
                    }, ['Release']));
                }
            }
            box.appendChild(Demo.tag());
        };

        if (Demo.onPage('/registrar/applications.php')) {
            document.querySelectorAll('tbody tr').forEach(function (row) {
                var review = row.querySelector('a[href*="review_application.php?id="]');
                var badge = row.querySelector('.badge');
                var code = row.querySelector('code');
                if (!review || !badge) {
                    return;
                }
                var match = /[?&]id=(\d+)/.exec(review.getAttribute('href'));
                if (!match || claimableStatuses.indexOf(badge.textContent.trim()) === -1) {
                    return;
                }
                var box = Demo.el('div', { className: 'demo-claim' });
                review.parentNode.appendChild(box);
                drawClaim(box, match[1], code ? code.textContent.trim() : 'this application', true);
            });
        } else {
            var idMatch = /[?&]id=(\d+)/.exec(window.location.search);
            var headerActions = document.querySelector('.card-header .header-actions');
            var statusBadge = headerActions ? headerActions.querySelector('.badge') : null;
            var refCode = document.querySelector('h1 code');
            if (idMatch && headerActions && statusBadge && claimableStatuses.indexOf(statusBadge.textContent.trim()) !== -1) {
                var reviewBox = Demo.el('div', { className: 'demo-claim' });
                headerActions.insertBefore(reviewBox, statusBadge.nextSibling);
                drawClaim(reviewBox, idMatch[1], refCode ? refCode.textContent.trim() : 'this application', false);
            }
        }
    }

    /* ---------------------------------------------------------------
     * DEMO: registration period (open/closed + dates)
     *  - admin/settings.php: a "Registration period" card to set it
     *  - student/dashboard.php and student/apply.php: a banner with the countdown
     * Real version needs: school_years.registration_open plus opens_on/closes_on,
     * a settings form, and apply.php refusing new submissions when closed (B4).
     * Demo: saved in this browser only (wmsu-demo:registration). It never blocks
     * the real Submit button.
     * --------------------------------------------------------------- */
    var parseDay = function (value, endOfDay) {
        var parts = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value || '');
        if (!parts) {
            return null;
        }
        return endOfDay
            ? new Date(+parts[1], +parts[2] - 1, +parts[3], 23, 59, 59)
            : new Date(+parts[1], +parts[2] - 1, +parts[3], 0, 0, 0);
    };
    var longDate = function (date) {
        return date.toLocaleDateString('en-US', { month: 'long', day: 'numeric', year: 'numeric' });
    };
    // Whole calendar days from today to that date (0 = today, 1 = tomorrow).
    var daysFrom = function (later) {
        var today = new Date();
        var start = new Date(today.getFullYear(), today.getMonth(), today.getDate());
        var end = new Date(later.getFullYear(), later.getMonth(), later.getDate());
        return Math.round((end - start) / 86400000);
    };

    // Describe the period in one sentence; tone is "open", "soon" or "closed".
    var describePeriod = function (period) {
        var opens = parseDay(period.opensOn, false);
        var closes = parseDay(period.closesOn, true);
        var now = new Date();
        if (!period.open) {
            return { tone: 'closed', text: 'Registration is closed.' + (opens && opens > now ? ' It opens on ' + longDate(opens) + '.' : '') };
        }
        if (opens && now < opens) {
            var until = daysFrom(opens);
            return { tone: 'soon', text: 'Registration opens on ' + longDate(opens) + ' (in ' + until + ' day' + (until === 1 ? '' : 's') + ').' };
        }
        if (closes && now > closes) {
            return { tone: 'closed', text: 'Registration closed on ' + longDate(closes) + '.' };
        }
        if (closes) {
            var left = daysFrom(closes);
            return {
                tone: left <= 3 ? 'soon' : 'open',
                text: left === 0
                    ? 'Registration is open and closes today at 11:59 PM. Submit your application now.'
                    : left === 1
                        ? 'Registration is open and closes tomorrow, ' + longDate(closes) + '.'
                        : 'Registration is open until ' + longDate(closes) + ' (' + left + ' days left).'
            };
        }
        return { tone: 'open', text: 'Registration is open.' };
    };

    if (Demo.role === 'admin' && Demo.onPage('/admin/settings.php')) {
        var period = Demo.get('registration', { open: true, opensOn: '', closesOn: '' });
        var settingsLayout = document.querySelector('#main .split-layout');
        if (settingsLayout) {
            var stateSelect = Demo.el('select', { id: 'demo-reg-open' }, [
                Demo.el('option', { value: 'open' }, ['Open']),
                Demo.el('option', { value: 'closed' }, ['Closed'])
            ]);
            stateSelect.value = period.open ? 'open' : 'closed';
            var opensInput = Demo.el('input', { type: 'date', id: 'demo-reg-opens' });
            var closesInput = Demo.el('input', { type: 'date', id: 'demo-reg-closes' });
            opensInput.value = period.opensOn || '';
            closesInput.value = period.closesOn || '';
            var periodError = demoError();
            var periodSummary = Demo.el('p', { className: 'demo-period-summary' });
            var showSummary = function () {
                var described = describePeriod(period);
                periodSummary.className = 'demo-period-summary is-' + described.tone;
                periodSummary.textContent = 'Students see: "' + described.text + '"';
            };

            var periodCard = Demo.el('section', { className: 'card demo-panel demo-period' }, [
                Demo.el('div', { className: 'card-header' }, [
                    Demo.el('div', {}, [
                        Demo.el('h2', {}, ['Registration period ', Demo.tag()]),
                        Demo.el('p', { className: 'subtitle' }, ['Open or close online registration, and set the dates students see.'])
                    ])
                ]),
                Demo.el('div', { className: 'form-grid demo-period-grid' }, [
                    Demo.el('div', { className: 'form-group' }, [Demo.el('label', { 'for': 'demo-reg-open' }, ['Registration is']), stateSelect]),
                    Demo.el('div', { className: 'form-group' }, [Demo.el('label', { 'for': 'demo-reg-opens' }, ['Opens on']), opensInput]),
                    Demo.el('div', { className: 'form-group' }, [Demo.el('label', { 'for': 'demo-reg-closes' }, ['Closes on (end of day)']), closesInput]),
                    Demo.el('div', { className: 'form-actions demo-period-actions' }, [
                        Demo.el('button', {
                            type: 'button',
                            className: 'btn btn-primary btn-sm',
                            onclick: function () {
                                var opens = parseDay(opensInput.value, false);
                                var closes = parseDay(closesInput.value, true);
                                if (opens && closes && closes < opens) {
                                    showDemoError(periodError, 'The closing date must be on or after the opening date.');
                                    return;
                                }
                                periodError.hidden = true;
                                period = { open: stateSelect.value === 'open', opensOn: opensInput.value, closesOn: closesInput.value };
                                Demo.set('registration', period);
                                showSummary();
                                Demo.toast('Registration period saved. Students in this browser see the new banner.');
                            }
                        }, ['Save period'])
                    ])
                ]),
                periodError,
                periodSummary,
                Demo.el('p', { className: 'demo-note' }, ['Demo only: saved in this browser, and the server still accepts applications at any time.'])
            ]);
            settingsLayout.parentNode.insertBefore(periodCard, settingsLayout);
            showSummary();
        }
    }

    if (Demo.role === 'student' && (Demo.onPage('/student/dashboard.php') || Demo.onPage('/student/apply.php'))) {
        var savedPeriod = Demo.get('registration', null);
        var studentMain = document.getElementById('main');
        if (savedPeriod && studentMain) {
            var described = describePeriod(savedPeriod);
            var banner = Demo.el('div', { className: 'demo-banner is-' + described.tone, role: 'status' }, [
                Demo.tag(),
                Demo.el('strong', {}, [described.text]),
                described.tone === 'closed'
                    ? Demo.el('span', { className: 'demo-banner-note' }, ['(Demo: the server does not check this yet, so you can still submit.)'])
                    : null
            ]);
            var firstAlert = studentMain.querySelector(':scope > .alert');
            studentMain.insertBefore(banner, firstAlert ? firstAlert.nextSibling : studentMain.firstChild);
        }
    }

    /* ---------------------------------------------------------------
     * DEMO: announcements
     *  - admin/settings.php: post and delete announcements for students
     *  - student/dashboard.php: newest announcements at the top
     * Real version needs: an announcements table (title, body, posted_by,
     * posted_at, optional expires_at), admin POST/delete, and a query on the
     * student dashboard. Show the text with e() only.
     * Demo: saved in this browser only (wmsu-demo:announcements).
     * --------------------------------------------------------------- */
    var formatPosted = function (iso) {
        var date = new Date(iso);
        return isNaN(date) ? '' : date.toLocaleString('en-US', { month: 'short', day: 'numeric', year: 'numeric', hour: 'numeric', minute: '2-digit' });
    };

    if (Demo.role === 'admin' && Demo.onPage('/admin/settings.php')) {
        var settingsGrid = document.querySelector('#main .split-layout');
        if (settingsGrid) {
            var news = Demo.get('announcements', []);
            var titleInput = Demo.el('input', { type: 'text', id: 'demo-news-title', maxlength: '100', placeholder: 'e.g. Enrollment for 2nd Semester is open' });
            var bodyInput = Demo.el('textarea', { id: 'demo-news-body', maxlength: '500', rows: '3', placeholder: 'What students need to know (up to 500 characters)' });
            var newsError = demoError();
            var newsList = Demo.el('ul', { className: 'demo-news-list' });

            var drawAdminNews = function () {
                newsList.textContent = '';
                if (news.length === 0) {
                    newsList.appendChild(Demo.el('li', { className: 'demo-note' }, ['No announcements yet.']));
                    return;
                }
                news.forEach(function (item) {
                    newsList.appendChild(Demo.el('li', {}, [
                        Demo.el('div', {}, [
                            Demo.el('strong', {}, [item.title]),
                            Demo.el('small', { className: 'demo-news-date' }, [' · ' + formatPosted(item.at)]),
                            Demo.el('p', {}, [item.body])
                        ]),
                        Demo.el('button', {
                            type: 'button',
                            className: 'btn btn-danger btn-sm',
                            onclick: function () {
                                if (!window.confirm('Delete the announcement "' + item.title + '"?')) {
                                    return;
                                }
                                news = news.filter(function (other) { return other.id !== item.id; });
                                Demo.set('announcements', news);
                                drawAdminNews();
                                Demo.toast('Announcement deleted.');
                            }
                        }, ['Delete'])
                    ]));
                });
            };

            var newsCard = Demo.el('section', { className: 'card demo-panel demo-news-admin' }, [
                Demo.el('div', { className: 'card-header' }, [
                    Demo.el('div', {}, [
                        Demo.el('h2', {}, ['Announcements for students ', Demo.tag()]),
                        Demo.el('p', { className: 'subtitle' }, ['Shown at the top of every student dashboard, newest first.'])
                    ])
                ]),
                Demo.el('div', { className: 'form-group' }, [Demo.el('label', { 'for': 'demo-news-title' }, ['Title']), titleInput]),
                Demo.el('div', { className: 'form-group' }, [Demo.el('label', { 'for': 'demo-news-body' }, ['Message']), bodyInput]),
                newsError,
                Demo.el('div', { className: 'form-actions' }, [
                    Demo.el('button', {
                        type: 'button',
                        className: 'btn btn-primary btn-sm',
                        onclick: function () {
                            var title = titleInput.value.trim();
                            var body = bodyInput.value.trim();
                            if (!title || !body) {
                                showDemoError(newsError, 'Please write both a title and a message.');
                                return;
                            }
                            newsError.hidden = true;
                            news.unshift({ id: String(Date.now()), title: title.slice(0, 100), body: body.slice(0, 500), at: new Date().toISOString() });
                            Demo.set('announcements', news);
                            titleInput.value = '';
                            bodyInput.value = '';
                            drawAdminNews();
                            Demo.toast('Announcement posted. Students in this browser see it on their dashboard.');
                        }
                    }, ['Post announcement'])
                ]),
                Demo.el('h3', { className: 'demo-news-heading' }, ['Posted']),
                newsList
            ]);
            settingsGrid.parentNode.insertBefore(newsCard, settingsGrid);
            drawAdminNews();
        }
    }

    if (Demo.role === 'student' && Demo.onPage('/student/dashboard.php')) {
        var studentNews = Demo.get('announcements', []);
        var dashboardMain = document.getElementById('main');
        var statsRow = dashboardMain ? dashboardMain.querySelector('.stats-grid') : null;
        if (studentNews.length > 0 && statsRow) {
            var shownNews = studentNews.slice(0, 3);
            dashboardMain.insertBefore(Demo.el('section', { className: 'card demo-panel demo-news', 'aria-labelledby': 'demo-news-title-heading' }, [
                Demo.el('h2', { id: 'demo-news-title-heading', className: 'section-subtitle' }, ['Announcements ', Demo.tag()]),
                Demo.el('ul', { className: 'demo-news-list' }, shownNews.map(function (item) {
                    return Demo.el('li', {}, [
                        Demo.el('div', {}, [
                            Demo.el('strong', {}, [item.title]),
                            Demo.el('small', { className: 'demo-news-date' }, [' · ' + formatPosted(item.at)]),
                            Demo.el('p', {}, [item.body])
                        ])
                    ]);
                })),
                studentNews.length > shownNews.length
                    ? Demo.el('p', { className: 'demo-note' }, ['Showing the 3 newest of ' + studentNews.length + ' announcements.'])
                    : null
            ]), statsRow);
        }
    }
})();
