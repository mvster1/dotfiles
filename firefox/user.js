// No animations. Firefox reads this file at every start.
user_pref("ui.prefersReducedMotion", 1);                     // Firefox itself, and websites that respect it
user_pref("general.smoothScroll", true);                     // mouse wheel and keys glide instead of jumping
user_pref("sidebar.animation.enabled", false);
user_pref("browser.history_swipe_animation.disabled", true); // back/forward touchpad swipe
user_pref("mousewheel.default.delta_multiplier_y", 100);
user_pref("apz.gtk.pangesture.pixel_delta_mode_multiplier", "30.0"); // touchpad speed: higher is faster
