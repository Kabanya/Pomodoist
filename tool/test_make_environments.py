"""Check Make's platform and environment selection without running builds."""
from pathlib import Path
import re
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[1]


class MakeEnvironmentsTest(unittest.TestCase):
    def dry_run(self, target, *variables):
        return subprocess.check_output(
            ['make', '--no-print-directory', '-n', target, 'DART=true',
             'POMODOIST_RELEASE=test', 'ASC_KEY_ID=test', 'ASC_ISSUER_ID=test',
             *variables],
            cwd=ROOT, text=True, stderr=subprocess.STDOUT)

    def test_desktop_shortcuts(self):
        for shortcut, target in [('linux', 'linux-debug'), ('windows', 'windows-debug'),
                                 ('macos', 'macos-staging-debug')]:
            with self.subTest(shortcut=shortcut):
                self.assertEqual(self.dry_run(shortcut), self.dry_run(target))

    def test_build_and_run_follow_the_host(self):
        hosts = {
            'linux': ['OS=', 'UNAME_S=Linux'],
            'macos': ['OS=', 'UNAME_S=Darwin'],
            'windows': ['OS=', 'UNAME_S=MINGW64_NT-10.0'],
        }
        for platform, host in hosts.items():
            with self.subTest(platform=platform):
                for mode in ['debug', 'profile', 'release', 'staging-debug']:
                    self.assertEqual(self.dry_run(mode, *host),
                                     self.dry_run(f'{platform}-{mode}', *host))
                self.assertEqual(self.dry_run('build', *host),
                                 self.dry_run(f'{platform}-debug', *host))
                self.assertIn(f'run -d "{platform}"', self.dry_run('run', *host))

    def test_native_windows_takes_precedence_over_uname(self):
        host = ['OS=Windows_NT', 'UNAME_S=Linux']
        self.assertEqual(self.dry_run('debug', *host), self.dry_run('windows-debug', *host))
        self.assertIn('run -d "windows"', self.dry_run('run', *host))

    def test_explicit_run_device(self):
        self.assertIn('run -d "emulator-5554"', self.dry_run('run', 'DEVICE=emulator-5554'))
        self.assertNotIn('run -d ', self.dry_run('run', 'DEVICE='))
        self.assertIn('run -d "linux"', self.dry_run('run-linux', 'PLATFORM=macos'))

    def test_unknown_host_only_blocks_implicit_builds(self):
        host = ['OS=', 'UNAME_S=FreeBSD']
        with self.assertRaises(subprocess.CalledProcessError) as error:
            self.dry_run('debug', *host)
        self.assertIn('PLATFORM=', error.exception.output)
        self.assertEqual(self.dry_run('debug', *host, 'PLATFORM=linux'),
                         self.dry_run('linux', *host))

    def test_environment_precedes_mode(self):
        for platform in ['macos', 'linux', 'windows', 'web', 'android', 'ios', 'ipad']:
            modes = ['debug'] if platform == 'android' else ['debug', 'profile']
            if platform in ['macos', 'linux', 'windows', 'web']:
                modes.append('release')
            for environment in ['development', 'staging', 'production']:
                for mode in modes:
                    with self.subTest(platform=platform, environment=environment, mode=mode):
                        command = self.dry_run(f'{platform}-{environment}-{mode}')
                        entry = 'lib/main.dart' if environment == 'production' else f'lib/main_{environment}.dart'
                        self.assertIn(entry, command)
                        if platform != 'web':
                            self.assertRegex(command, rf'(?:--flavor |[^\w]-Flavor )"?{environment}')
                        if platform in ['ios', 'ipad']:
                            self.assertIn('--debug', command)

    def test_explicit_watch_and_testflight(self):
        for environment in ['development', 'staging', 'production']:
            for mode in ['debug', 'profile']:
                command = self.dry_run(f'watch-{environment}-{mode}')
                configuration = mode.title() + ('' if environment == 'production' else f'-{environment.title()}')
                self.assertIn(f'-configuration "{configuration}"', command)
                suffix = {'development': '.dev', 'staging': '.stg', 'production': ''}[environment]
                self.assertIn(f'com.finchforge.pomodoist{suffix}.watchkitapp', command)
        for environment in ['staging', 'production']:
            for platform in ['ios', 'macos', 'all']:
                command = self.dry_run(f'{platform}-{environment}-testflight')
                self.assertIn(f'--flavor "{environment}"', command)

    def test_telegram_update_is_scoped_to_telegram(self):
        for target in ['telegram-update', 'telegram-update-check']:
            command = self.dry_run(target)
            self.assertIn('web-companions.mjs telegram release', command)
            self.assertIn('telegram-update.mjs --deploy-config ".env.deploy"', command)
            self.assertEqual('--apply' in command, target == 'telegram-update')
            self.assertNotIn('telegram-configure', command)
            self.assertNotIn('--key RUNNER', command)

    def test_help_inventory_and_removed_spellings(self):
        database = subprocess.run(['make', '-qp', 'DART=true'], cwd=ROOT, capture_output=True, text=True).stdout
        targets = set(re.findall(r'^([^\s:#=]+):', database, re.M))
        help_text = subprocess.check_output(['make', 'help', 'DART=true'], cwd=ROOT, text=True)
        for command in re.findall(r'make ([\w-]+)', help_text):
            self.assertIn(command, targets)
        self.assertFalse(any(re.match(r'(?:macos|linux|windows|android|web)-(?:debug|profile|release|appimage|install|installer|dmg|provision)-(?:development|staging|production)$', target) for target in targets))
        for target in ['chrome-staging-debug', 'chrome-staging-run', 'chrome-production-release',
                       'telegram-staging-debug', 'telegram-staging-local', 'telegram-production-release',
                       'telegram-staging-deploy', 'telegram-production-deploy']:
            self.assertIn(target, targets)


if __name__ == '__main__':
    unittest.main()
