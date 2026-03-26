/**
 * HMS Main JavaScript File
 * Handles animations, component toggles, modals, and dynamic data interactions.
 */

document.addEventListener('DOMContentLoaded', () => {
    
    // 1. Sidebar Toggle functionality
    const sidebarToggler = document.getElementById('sidebarToggle');
    if (sidebarToggler) {
        sidebarToggler.addEventListener('click', () => {
            document.querySelector('.sidebar').classList.toggle('collapsed');
            if(document.querySelector('.sidebar').classList.contains('collapsed')) {
                document.querySelector('.sidebar').style.width = '80px';
                document.querySelectorAll('.menu-link span').forEach(el => el.style.display = 'none');
            } else {
                document.querySelector('.sidebar').style.width = '260px';
                document.querySelectorAll('.menu-link span').forEach(el => el.style.display = 'inline');
            }
        });
    }

    // 2. Modal Management System
    window.openModal = function(modalId) {
        const modal = document.getElementById(modalId);
        if (modal) {
            modal.classList.add('active');
        }
    };

    window.closeModal = function(modalId) {
        const modal = document.getElementById(modalId);
        if (modal) {
            modal.classList.remove('active');
        }
    };

    // Close modal when clicking outside
    document.querySelectorAll('.modal-overlay').forEach(overlay => {
        overlay.addEventListener('click', (e) => {
            if (e.target === overlay) {
                overlay.classList.remove('active');
            }
        });
    });

    // Dark Mode Logic
    window.toggleDarkMode = function() {
        const isDark = document.documentElement.getAttribute('data-theme') === 'dark';
        if(isDark) {
            document.documentElement.setAttribute('data-theme', 'light');
            localStorage.setItem('theme', 'light');
        } else {
            document.documentElement.setAttribute('data-theme', 'dark');
            localStorage.setItem('theme', 'dark');
        }
    }

    // Initialize theme on load
    const savedTheme = localStorage.getItem('theme');
    if(savedTheme === 'dark') {
        document.documentElement.setAttribute('data-theme', 'dark');
    } else if (savedTheme === 'light') {
        document.documentElement.setAttribute('data-theme', 'light');
    }

    // Admin Header Dropdown Toggle
    // Works for dropdowns triggered by onclick="toggleDropdown('id')"
    window.toggleDropdown = function(id) {
        const el = document.getElementById(id);
        if (!el) return;
        const isVisible = el.style.display === 'block';
        // Close all dropdowns first
        document.querySelectorAll('.admin-dropdown').forEach(d => d.style.display = 'none');
        // Open the clicked one unless it was already open
        if (!isVisible) {
            el.style.display = 'block';
        }
    };
    // Also support the older inline classList approach used in dashboard.jsp
    document.addEventListener('click', function(e) {
        // Close .admin-dropdown when clicking outside
        if (!e.target.closest('[onclick*="toggleDropdown"]') &&
            !e.target.closest('.admin-dropdown')) {
            document.querySelectorAll('.admin-dropdown').forEach(d => d.style.display = 'none');
        }
        // Close .dropdown-menu .show when clicking outside
        if (!e.target.closest('.dropdown-wrapper')) {
            document.querySelectorAll('.dropdown-menu.show').forEach(d => d.classList.remove('show'));
        }
    });
    // Make .dropdown-menu.show visually show (CSS override)
    const style = document.createElement('style');
    style.textContent = '.dropdown-menu.show { display: block !important; }';
    document.head.appendChild(style);


    const counters = document.querySelectorAll('.counter-anim');
    counters.forEach(counter => {
        counter.innerText = '0';
        const updateCounter = () => {
            const target = +counter.getAttribute('data-target');
            const c = +counter.innerText;
            const increment = target / 50;

            if (c < target) {
                counter.innerText = `${Math.ceil(c + increment)}`;
                setTimeout(updateCounter, 20);
            } else {
                counter.innerText = target;
            }
        };
        updateCounter();
    });

    // 4. Toast Notification System
    window.showToast = function(message, type = 'success') {
        let container = document.getElementById('toast-container');
        if (!container) {
            container = document.createElement('div');
            container.id = 'toast-container';
            document.body.appendChild(container);
        }

        const toast = document.createElement('div');
        toast.className = `toast border-${type}`;
        
        let icon = type === 'success' ? 'fa-check-circle' : 'fa-exclamation-circle';
        
        toast.innerHTML = `
            <i class="fas ${icon}" style="color: var(--${type}); font-size: 1.2rem;"></i>
            <span>${message}</span>
        `;
        
        container.appendChild(toast);

        // Remove after 3 seconds with slide out animation
        setTimeout(() => {
            toast.style.animation = 'slideInRight 0.3s ease-in reverse forwards';
            setTimeout(() => toast.remove(), 300);
        }, 3000);
    };

    // 5. Input floating label / focus effects (simulate micro-interactions)
    const inputs = document.querySelectorAll('.form-control');
    inputs.forEach(input => {
        input.addEventListener('focus', () => {
            input.parentElement.classList.add('focused');
        });
        input.addEventListener('blur', () => {
            input.parentElement.classList.remove('focused');
        });
    });

    // Add staggered entrance animations to cards if they exist
    const cards = document.querySelectorAll('.stagger-container > div');
    cards.forEach((card, index) => {
        card.style.animationDelay = `${index * 0.1}s`;
    });
});
