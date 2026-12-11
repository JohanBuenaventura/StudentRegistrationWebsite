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
})();
