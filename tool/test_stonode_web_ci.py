import os
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).parent / 'deploy/web'))
import stonode_ci


class StonodeDeliveryTest(unittest.TestCase):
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
