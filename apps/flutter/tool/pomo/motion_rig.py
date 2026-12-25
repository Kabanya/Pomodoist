"""Add unkeyed controls to the exported Blender 3.0.2 skin.

The remeshed tomato, feet, eyes and crown share one continuous surface. The
authoring controls for these parts do not deform that surface in the GLB.
Split the existing weights between each original joint and an identity child
with the same inverse bind matrix. Neutral controls reproduce every source clip.
"""
import numpy as np


def _ramp(start, end, value):
    u = np.clip((value - start) / (end - start), 0, 1)
    return u * u * (3 - 2 * u)


def add_motion_rig(doc, chunks):
    nodes = doc['nodes']
    skin, = doc['skins']
    joints = skin['joints']
    by_name = {n['name']: i for i, n in enumerate(nodes)}
    assert skin['name'] == 'Pomo rig' and len(joints) == 19
    inverse = doc['accessors'][skin['inverseBindMatrices']]
    view = inverse['bufferView']
    assert inverse['type'] == 'MAT4' and inverse['count'] == len(joints)
    assert len(chunks[view]) == 64 * len(joints)
    controls = []

    def joint(name, parent, wrap=None):
        children = nodes[by_name[parent]]['children']
        node = {'name': 'life.' + name}
        if wrap:
            children.remove(by_name[wrap])
            node['children'] = [by_name[wrap]]
        children.append(len(nodes))
        joints.append(len(nodes))
        nodes.append(node)
        controls.append(node['name'])
        if parent == 'Pomo rig':
            bind = np.eye(4, dtype='<f4').tobytes()
        else:
            offset = 64 * joints.index(by_name[parent])
            bind = chunks[view][offset:offset+64]
        chunks[view].extend(bind)
        doc['bufferViews'][view]['byteLength'] += 64
        inverse['count'] += 1
        return len(joints) - 1

    joint('sway', 'Pomo rig', 'root')
    joint('reach', 'body', 'upper_arm.L')
    crown = joint('crown', 'body')
    eyes = joint('eyes', 'body')
    feet = [joint('foot.' + side, 'body') for side in ('L', 'R')]
    # In Thinking the planted feet follow the root instead of the torso.
    planted = [joint('planted.' + side, 'root') for side in ('L', 'R')]
    body = joints.index(by_name['body'])
    root = joints.index(by_name['root'])
    meshes = {m['name']: m for m in doc['meshes']}

    def attribute(mesh, key, dtype, width):
        primitive, = meshes[mesh]['primitives']
        acc = doc['accessors'][primitive['attributes'][key]]
        index = acc['bufferView']
        assert not acc.get('byteOffset') and 'byteStride' not in doc['bufferViews'][index]
        assert acc['componentType'] == (5121 if dtype == 'u1' else 5126)
        return np.frombuffer(chunks[index], dtype).reshape(acc['count'], width)

    for mesh in ('regular-body', 'thinking-body'):
        x, y, z = attribute(mesh, 'POSITION', '<f4', 3).T
        indices = attribute(mesh, 'JOINTS_0', 'u1', 4)
        weights = attribute(mesh, 'WEIGHTS_0', '<f4', 4)
        assert np.all(weights[:, 2:] == 0)
        assert set(indices[weights > 0]) <= {body, root}
        # Feather the masks across the skin. Left is the character's left.
        gaze = (_ramp(.035, .095, abs(x)) * _ramp(.29, .21, abs(x)) *
                _ramp(-.16, -.07, y) * _ramp(.18, .13, y) * _ramp(.21, .27, z))
        leaves = _ramp(.185, .35, y)
        legs = _ramp(-.31, -.40, y)
        strength = np.maximum.reduce([gaze, leaves, legs])
        target = np.where(gaze > 0, eyes, np.where(leaves > 0, crown,
                          np.where(x > 0, *feet)))
        for slot in (0, 1):
            original = indices[:, slot]
            fraction = np.where(original == body, strength, legs)
            control = np.where(original == body, target, np.where(x > 0, *planted))
            moved = weights[:, slot] * fraction
            indices[:, slot+2] = np.where(moved > 0, control, 0)
            weights[:, slot+2] = moved
            weights[:, slot] -= moved
        assert np.allclose(weights.sum(axis=1), 1, atol=1e-6)

    for side in ('l', 'r'):
        mesh = 'thinking-thinking-brow.' + side
        indices = attribute(mesh, 'JOINTS_0', 'u1', 4)
        indices[indices == body] = eyes

    return controls
