(function ($) {
  'use strict';

  var storageKey = 'oxford-theme';
  var mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');

  function resolveTheme(preference) {
    return preference === 'system'
      ? (mediaQuery.matches ? 'dark' : 'light')
      : preference;
  }

  function applyTheme(preference) {
    var theme = resolveTheme(preference);

    document.documentElement.dataset.bsTheme = theme;
    document.documentElement.dataset.themePreference = preference;

    $('#theme-toggle').prop('checked', theme === 'dark');
  }

  // Apply the preference immediately, before the page stylesheet is loaded.
  applyTheme(window.localStorage.getItem(storageKey) || 'system');

  $(function () {
    $('#theme-toggle').on('change', function () {
      var preference = $(this).is(':checked') ? 'dark' : 'light';

      window.localStorage.setItem(storageKey, preference);
      applyTheme(preference);
    });

    $(mediaQuery).on('change', function () {
      if ((window.localStorage.getItem(storageKey) || 'system') === 'system') {
        applyTheme('system');
      }
    });
  });
}(window.jQuery));
