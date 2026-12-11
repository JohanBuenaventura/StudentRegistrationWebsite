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
})();
