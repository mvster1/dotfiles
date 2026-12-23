// No animations. Firefox reads this file at every start.
user_pref("ui.prefersReducedMotion", 1);                     // Firefox itself, and websites that respect it
user_pref("general.smoothScroll", false);                    // scroll without gliding
user_pref("sidebar.animation.enabled", false);
user_pref("browser.history_swipe_animation.disabled", true); // back/forward touchpad swipe
user_pref("mousewheel.default.delta_multiplier_y", 66);       // 2 lines per scroll step instead of 3
