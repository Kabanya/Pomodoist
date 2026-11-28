import 'dart:convert';

const _storeUrls = {
  'chrome': String.fromEnvironment('POMODOIST_BROWSER_FOCUS_CHROME_URL'),
  'edge': String.fromEnvironment('POMODOIST_BROWSER_FOCUS_EDGE_URL'),
  'firefox': String.fromEnvironment('POMODOIST_BROWSER_FOCUS_FIREFOX_URL'),
};

/// The invitation stays in the fragment of this local page. Never forward
/// it to a store or include it in a download URL.
String browserSetupPage({required bool russian}) {
  String t(String en, String ru) => russian ? ru : en;
  final instructions = <String, String>{};
  for (final e in _storeUrls.entries) {
    final url = Uri.tryParse(e.value);
    final host = {
      'chrome': 'chromewebstore.google.com',
      'edge': 'microsoftedge.microsoft.com',
      'firefox': 'addons.mozilla.org',
    }[e.key];
    instructions[e.key] =
        url?.scheme == 'https' &&
            url?.host == host &&
            url?.userInfo.isEmpty == true
        ? '<a href="${const HtmlEscape().convert(e.value)}" target="_blank" rel="noopener noreferrer">${t('Install Pomodoist Focus', 'Установить Pomodoist Focus')}</a>'
        : t(
            'The store download is not available for this build yet.',
            'Расширение для этой сборки пока недоступно в магазине.',
          );
  }
  return '''<!doctype html><html lang="${russian ? 'ru' : 'en'}"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><title>Pomodoist Focus</title>
<style>
:root{color-scheme:light dark;font:16px/1.5 system-ui,sans-serif}body{min-height:90vh;display:grid;place-items:center;margin:0;padding:0 24px}main{max-width:32rem;width:100%}h1{font-size:1.65rem;line-height:1.2}a{color:LinkText}select{font:inherit;padding:.35rem}p{margin:.75rem 0}small{color:GrayText}
</style><main><h1>${t('Connect your browser', 'Подключить браузер')}</h1>
<div id="setup"><p>${t('Enable Pomodoist Focus in this browser and grant it access to websites. Keep this tab open while installing.', 'Включите Pomodoist Focus в этом браузере и разрешите доступ к сайтам. Оставьте эту вкладку открытой во время установки.')}</p>
<label>${t('Browser', 'Браузер')} <select id="browser"><option value="chrome">Chrome</option><option value="edge">Edge</option><option value="firefox">Firefox</option><option value="safari">Safari</option></select></label>
${instructions.entries.map((entry) => '<p id="${entry.key}" hidden>${entry.value}</p>').join()}
<p id="safari" hidden>${t('In Safari, open Settings → Extensions → Pomodoist Focus. Enable it and allow website access.', 'В Safari откройте «Настройки → Расширения → Pomodoist Focus». Включите расширение и разрешите доступ к сайтам.')}</p>
<p><small>${t('For another browser profile, open the setup link from Focus in that profile. The link expires in 10 minutes.', 'Для другого профиля откройте в нём ссылку подключения из «Фокуса». Ссылка действует 10 минут.')}</small></p></div>
<p id="result" role="status" hidden>${t('Browser connected. You can close this tab and return to Focus.', 'Браузер подключён. Можно закрыть эту вкладку и вернуться к фокусу.')}</p>
</main><script src="/browser/setup.js"></script></html>''';
}

const browserSetupScript = r'''
const ua = navigator.userAgent;
const browser = document.getElementById('browser');
browser.value = /Edg\//.test(ua) ? 'edge' : /Firefox\//.test(ua) ? 'firefox' :
    /Safari\//.test(ua) && !/Chrome\//.test(ua) ? 'safari' : 'chrome';
function instructions() {
  for (const option of browser.options) document.getElementById(option.value).hidden = option.value !== browser.value;
}
instructions();
browser.addEventListener('change',instructions);
window.addEventListener('message', event => {
  if (event.source !== window || event.origin !== location.origin || event.data?.type !== 'pomodoist-browser-paired') return;
  document.getElementById('setup').hidden = true;
  document.getElementById('result').hidden = false;
});
''';
