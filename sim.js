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
})();
