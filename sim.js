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
})();
