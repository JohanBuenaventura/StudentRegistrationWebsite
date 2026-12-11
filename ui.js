/*
 * WMSU Registrar Portal - small page helpers.
 * Plain JavaScript, no libraries. Loaded on every page by includes/layout.php.
 */
(function () {
    'use strict';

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
})();
