// Clean & Minimal ISMT College JavaScript

$(document).ready(function() {
    // Smooth scrolling for anchor links
    $('a[href^="#"]').on('click', function(event) {
        var target = $(this.getAttribute('href'));
        if (target.length) {
            event.preventDefault();
            $('html, body').stop().animate({
                scrollTop: target.offset().top - 80
            }, 1000);
        }
    });

    // Navbar background change on scroll
    $(window).on('scroll', function() {
        if ($(window).scrollTop() > 50) {
            $('.navbar').addClass('scrolled');
        } else {
            $('.navbar').removeClass('scrolled');
        }
    });

    // Active navigation highlighting
    function setActiveNav() {
        var currentPath = window.location.pathname;
        $('.navbar-nav .nav-link').removeClass('active');
        
        if (currentPath === '/' || currentPath === '/Home' || currentPath === '/Home/Index') {
            $('.navbar-nav .nav-link[href*="Index"]').addClass('active');
        } else if (currentPath.includes('/About')) {
            $('.navbar-nav .nav-link[href*="About"]').addClass('active');
        } else if (currentPath.includes('/Courses')) {
            $('.navbar-nav .nav-link[href*="Courses"]').addClass('active');
        } else if (currentPath.includes('/Contact')) {
            $('.navbar-nav .nav-link[href*="Contact"]').addClass('active');
        }
    }
    
    setActiveNav();

    // Form validation enhancement
    $('form').on('submit', function() {
        var $submitBtn = $(this).find('button[type="submit"]');
        var originalText = $submitBtn.html();
        
        $submitBtn.html('Sending...');
        $submitBtn.prop('disabled', true);
        
        // Re-enable button after 3 seconds (in case of no response)
        setTimeout(function() {
            $submitBtn.html(originalText);
            $submitBtn.prop('disabled', false);
        }, 3000);
    });

    // Mobile menu close on link click
    $('.navbar-nav .nav-link').on('click', function() {
        if ($(window).width() < 992) {
            $('.navbar-collapse').collapse('hide');
        }
    });

    // Newsletter form submission
    $('.newsletter-form').on('submit', function(e) {
        e.preventDefault();
        var email = $(this).find('input[type="email"]').val();
        
        if (email) {
            // Show success message
            $(this).html('<div class="alert alert-success">Thank you for subscribing!</div>');
        }
    });
});