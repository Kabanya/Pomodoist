import http.client
import os
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent / 'deploy/web'))
import stonode_ci


class StonodeDeliveryTest(unittest.TestCase):
    def test_rollout_poll_recovers_from_transient_read_failures(self):
        terminal = {'id': 'rollout-id', 'state': 'succeeded'}
        failures = [TimeoutError(), http.client.IncompleteRead(b''), terminal]
        with patch.object(stonode_ci.Stonode, 'request', side_effect=failures) as request, \
                patch.object(stonode_ci.time, 'sleep'):
            api = stonode_ci.Stonode('https://migration-panel.stonode.dev', 'test-token')
            self.assertEqual(stonode_ci.wait_rollout(api, '/rollouts/rollout-id'), terminal)
        self.assertEqual(request.call_count, 3)

    def test_retry_accepts_the_exact_healthy_image_without_creating_a_rollout(self):
        sha = 'a' * 40
        digest = 'sha256:' + 'c' * 64
        service = {'service': {'env_id': 'staging', 'revision': 7}, 'docker_actual': {
            'current': True, 'target_id': 'docker', 'revision': 7, 'readiness': 'healthy',
            'outcome': 'succeeded',
            'components': [{'state': 'running', 'image': f'{stonode_ci.IMAGE}@{digest}'}],
        }}
        with patch.dict(os.environ, {'GITHUB_RUN_ID': '3', 'GITHUB_RUN_ATTEMPT': '2'}), \
                patch.object(stonode_ci.Stonode, 'request', return_value=service) as request, \
                patch.object(stonode_ci, 'is_latest', return_value=True), \
                patch.object(stonode_ci, 'observe_url', return_value={'release': sha}), \
                patch.object(stonode_ci, 'save_report') as save:
            api = stonode_ci.Stonode('https://migration-panel.stonode.dev', 'test-token')
            stonode_ci.deploy(api, project='project', application='app', environment='staging',
                              service='web', cluster='docker', sha=sha, branch='develop', digest=digest,
                              web_url='https://app-test.pomodoist.com')
        request.assert_called_once_with('GET', '/services/web')
        self.assertEqual(save.call_args.args[0]['released'], sha)

    def test_failed_rollout_is_rolled_back_even_if_the_previous_image_remains_public(self):
        sha, previous, digest = 'a' * 40, 'b' * 40, 'sha256:' + 'c' * 64
        initial = {'service': {'env_id': 'staging', 'revision': 7}}
        failed = {'id': 'failed-id', 'state': 'failed'}
        rollback = {'id': 'rollback-id', 'state': 'succeeded'}
        with patch.dict(os.environ, {'GITHUB_REPOSITORY': 'Kabanya/Pomodoist', 'GITHUB_RUN_ID': '3',
                                      'GITHUB_RUN_ATTEMPT': '1'}), \
                patch.object(stonode_ci.Stonode, 'request',
                             side_effect=[initial, {'id': 'artifact-id'}, failed, rollback]) as request, \
                patch.object(stonode_ci, 'ghcr_pull_token', return_value='scoped-token'), \
                patch.object(stonode_ci, 'is_latest', return_value=True), \
                patch.object(stonode_ci, 'observe_url', return_value={'release': previous}), \
                patch.object(stonode_ci, 'wait_rollout', side_effect=[failed, rollback]), \
                patch.object(stonode_ci, 'save_report') as save:
            api = stonode_ci.Stonode('https://migration-panel.stonode.dev', 'test-token')
            with self.assertRaisesRegex(RuntimeError, 'rollout reached failed'):
                stonode_ci.deploy(api, project='project', application='app', environment='staging',
                                  service='web', cluster='docker', sha=sha, branch='develop', digest=digest,
                                  web_url='https://app-test.pomodoist.com')
        self.assertEqual(request.call_args.args, ('POST', '/projects/project/rollouts/failed-id/rollback'))
        self.assertEqual(save.call_args.args[0]['rollback'], 'rollback-id')

    def test_retry_rejects_an_application_that_is_being_stopped_or_removed(self):
        for flag in ('docker_stopped', 'docker_deleting'):
            with self.subTest(flag=flag), \
                    patch.dict(os.environ, {'GITHUB_RUN_ID': '3', 'GITHUB_RUN_ATTEMPT': '2'}), \
                    patch.object(stonode_ci.Stonode, 'request',
                                 return_value={'service': {'env_id': 'staging', flag: True}}) as request:
                api = stonode_ci.Stonode('https://migration-panel.stonode.dev', 'test-token')
                with self.assertRaisesRegex(RuntimeError, 'is stopped or being removed'):
                    stonode_ci.deploy(api, project='project', application='app', environment='staging',
                                      service='web', cluster='docker', sha='a' * 40, branch='develop',
                                      digest='sha256:' + 'c' * 64, web_url='https://app-test.pomodoist.com')
                request.assert_called_once_with('GET', '/services/web')

    def test_rollout_uses_verified_artifact_and_live_service_revision(self):
        class API:
            writes = []

            def request(self, method, path, body=None, *, identity=None):
                if method == 'POST':
                    self.writes.append((path, body, identity))
                if path.endswith('/artifacts'):
                    return {'id': 'artifact-id'}
                if path == '/services/web':
                    return {'service': {'env_id': 'staging', 'revision': 7},
                            'docker_actual': {'readiness': 'healthy'}}
                if method == 'POST':
                    return {'id': 'rollout-id'}
                return {'id': 'rollout-id', 'state': 'succeeded'}

        new, old = 'a' * 40, 'b' * 40
        digest = 'sha256:' + 'c' * 64
        api = API()
        with patch.dict(os.environ, {'GITHUB_REPOSITORY': 'Kabanya/Pomodoist', 'GITHUB_RUN_ID': '3',
                                      'GITHUB_RUN_ATTEMPT': '1'}), \
                patch.object(stonode_ci, 'ghcr_pull_token', return_value='scoped-token'), \
                patch.object(stonode_ci, 'is_latest', return_value=True), \
                patch.object(stonode_ci, 'observe_url', side_effect=[{'release': old}, {'release': new}]), \
                patch.object(stonode_ci, 'save_report'):
            stonode_ci.deploy(api, project='project', application='app', environment='staging',
                              service='web', cluster='docker', sha=new, branch='develop', digest=digest,
                              web_url='https://app-test.pomodoist.com')
        artifact, rollout = api.writes
        self.assertEqual(artifact[1]['image'], f'ghcr.io/kabanya/pomodoist-web@{digest}')
        self.assertEqual(rollout[1]['artifact_id'], 'artifact-id')
        self.assertEqual(rollout[1]['targets'], [
            {'service_id': 'web', 'cluster_id': 'docker', 'expected_revision': 7},
        ])
        self.assertNotEqual(artifact[2], rollout[2])


if __name__ == '__main__':
    unittest.main()
