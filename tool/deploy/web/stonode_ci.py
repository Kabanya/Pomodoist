"""Deliver the verified Pomodoist Web OCI image through Stonode."""
import argparse
import base64
import hashlib
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from http.client import IncompleteRead
from uuid import UUID

from image_ci import (IMAGE, DIGEST_RE, TransientAPIError, full_sha, is_latest, observe_url,
                      registry_digest, require_validation, save_report)


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


http = urllib.request.build_opener(NoRedirect())


def read_json(url, *, headers=None, body=None, method='GET'):
    request = urllib.request.Request(url, headers=headers or {}, data=body, method=method)
    try:
        with http.open(request, timeout=15) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        message = f'{method} returned HTTP {error.code} from {request.host}'
        if method == 'GET' and error.code in {408, 429, 500, 502, 503, 504}:
            raise TransientAPIError(message) from None
        raise RuntimeError(message) from None


def ghcr_pull_token():
    auth = base64.b64encode(f"{os.environ['GITHUB_ACTOR']}:{os.environ['GH_TOKEN']}".encode()).decode()
    scope = urllib.parse.urlencode({'service': 'ghcr.io', 'scope': f"repository:{IMAGE.removeprefix('ghcr.io/')}:pull"})
    result = read_json('https://ghcr.io/token?' + scope, headers={'Authorization': 'Basic ' + auth})
    if not result.get('token'):
        raise RuntimeError('GHCR returned no scoped pull token')
    return result['token']


class Stonode:
    def __init__(self, base, token):
        url = urllib.parse.urlsplit(base)
        if url.scheme != 'https' or not url.hostname or url.username or url.password or url.query or url.fragment:
            raise ValueError('STONODE_URL must be an HTTPS API origin or organization prefix')
        self.base = base.rstrip('/')
        self.token = token

    def request(self, method, path, body=None, *, identity=None):
        headers = {'Authorization': 'Bearer ' + self.token, 'Accept': 'application/json'}
        if body is not None:
            headers['Content-Type'] = 'application/json'
        if identity:
            headers['Idempotency-Key'] = hashlib.sha256(identity.encode()).hexdigest()
        return read_json(self.base + '/api/v1' + path, headers=headers, method=method,
                         body=None if body is None else json.dumps(body).encode())


def wait_rollout(api, path, wait=300):
    deadline = time.monotonic() + wait
    while True:
        try:
            rollout = api.request('GET', path)
            if rollout['state'] in {'succeeded', 'failed', 'canceled', 'cancelled', 'superseded'}:
                return rollout
            last = f'{rollout["id"]} remains {rollout["state"]}'
        except (OSError, IncompleteRead, TransientAPIError) as error:
            last = type(error).__name__
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise RuntimeError(f'Stonode rollout verification timed out: {last}')
        time.sleep(min(4, remaining))


def verify_release(url, sha, wait=45):
    deadline = time.monotonic() + wait
    while True:
        try:
            if observe_url(url).get('release') == sha:
                return
        except (OSError, ValueError, RuntimeError):
            pass
        if time.monotonic() >= deadline:
            raise RuntimeError('Public health and release SHA did not match the rollout')
        time.sleep(3)


def deploy(api, *, project, application, environment, service, cluster, sha, branch, digest, web_url):
    identity = f'{environment}:{sha}:{digest}:{os.environ["GITHUB_RUN_ID"]}:{os.environ["GITHUB_RUN_ATTEMPT"]}'
    project_path = f'/projects/{project}'
    image = f'{IMAGE}@{digest}'
    observed = api.request('GET', f'/services/{service}')
    current = observed['service']
    if current['env_id'] != environment:
        raise RuntimeError('Stonode service belongs to a different environment')
    if current.get('docker_stopped') or current.get('docker_deleting'):
        raise RuntimeError('Stonode service is stopped or being removed')
    previous = full_sha(observe_url(web_url)['release'])
    report = {'requested_sha': sha, 'digest': digest, 'previous_release': previous}
    actual = observed.get('docker_actual', {})
    components = actual.get('components', [])
    if (previous == sha and actual.get('current') and actual.get('target_id') == cluster
            and actual.get('revision') == current['revision'] and actual.get('readiness') == 'healthy'
            and len(components) == 1 and components[0].get('state') == 'running'
            and components[0].get('image') == image):
        if actual.get('outcome') != 'succeeded':
            raise RuntimeError('The requested image is serving, but its Stonode deployment needs recovery')
        if not is_latest(branch, sha):
            raise RuntimeError('The branch advanced before rollout verification')
        save_report({**report, 'already_active': True, 'released': sha,
                     'observed_outcome': actual.get('outcome'), 'observed_reason': actual.get('reason')})
        return

    artifact = api.request('POST', f'{project_path}/applications/{application}/artifacts', {
        'image': image, 'commit': sha, 'branch': branch,
        'repository_url': f"https://github.com/{os.environ['GITHUB_REPOSITORY']}",
        'run_url': f"https://github.com/{os.environ['GITHUB_REPOSITORY']}/actions/runs/{os.environ['GITHUB_RUN_ID']}",
        'checks': [{'name': 'validate', 'status': 'passed'}, {'name': 'web-smoke', 'status': 'passed'}],
        'registry_token': ghcr_pull_token(),
    }, identity=identity + ':artifact')
    if not is_latest(branch, sha):
        raise RuntimeError('The branch advanced before rollout')
    rollout = api.request('POST', f'{project_path}/rollouts', {
        'application_id': application, 'environment_id': environment, 'artifact_id': artifact['id'],
        'targets': [{'service_id': service, 'cluster_id': cluster, 'expected_revision': current['revision']}],
    }, identity=identity + ':rollout')
    path = f'{project_path}/rollouts/{rollout["id"]}'
    report['rollout'] = rollout['id']
    save_report(report)
    terminal = wait_rollout(api, path)
    if terminal['state'] not in {'failed', 'succeeded'}:
        raise RuntimeError(f'Stonode rollout reached {terminal["state"]}')
    try:
        if terminal['state'] != 'succeeded':
            raise RuntimeError(f'Stonode rollout reached {terminal["state"]}')
        verify_release(web_url, sha)
    except RuntimeError:
        # A failed rollout keeps its lock even if Docker still serves the old image.
        rollback = api.request('POST', path + '/rollback', identity=identity + ':rollback')
        report['rollback'] = rollback['id']
        save_report(report)
        restored = wait_rollout(api, f'{project_path}/rollouts/{rollback["id"]}')
        if restored['state'] != 'succeeded':
            raise RuntimeError('Stonode rollback failed')
        verify_release(web_url, previous)
        raise
    report['released'] = sha
    save_report(report)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sha', required=True)
    parser.add_argument('--branch', required=True)
    parser.add_argument('--digest', required=True)
    args = parser.parse_args()
    sha = full_sha(args.sha)
    require_validation(args.branch, sha)
    if not DIGEST_RE.fullmatch(args.digest) or registry_digest(sha) != args.digest:
        raise RuntimeError('The immutable tag no longer resolves to the tested manifest')
    ids = {key: str(UUID(os.environ[f'STONODE_{key.upper()}_ID'])) for key in
           ('project', 'application', 'environment', 'service', 'cluster')}
    deploy(Stonode(os.environ['STONODE_URL'], os.environ['STONODE_DEPLOY_TOKEN']),
           **ids, sha=sha, branch=args.branch, digest=args.digest, web_url=os.environ['WEB_URL'])


if __name__ == '__main__':
    main()
