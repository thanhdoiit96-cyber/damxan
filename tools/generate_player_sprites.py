"""Generate original vector prototype sprites; no external asset inputs."""
from pathlib import Path
from math import sin, cos, pi
root = Path(__file__).resolve().parents[1]
folder = root / 'assets/sprites/player'
folder.mkdir(parents=True, exist_ok=True)
clips = {'idle': (4, 5, True), 'run': (6, 10, True), 'jump': (2, 6, True), 'fall': (2, 6, True), 'air_jump': (4, 16, False), 'wall_grip': (2, 3, True), 'wall_climb': (4, 8, True), 'ledge_hang': (2, 3, True), 'mantle': (4, 10, False), 'wall_jump': (2, 10, False), 'dash': (2, 12, True), 'attack': (3, 9, False), 'parry': (2, 8, True), 'hurt': (2, 8, False), 'dead': (3, 6, False), 'land': (2, 12, False)}
resources = []
animations = []
for name, (count, fps, loop) in clips.items():
    frames = []
    for frame in range(count):
        phase = frame / count * 2 * pi
        stride = sin(phase) * 8 if name == 'run' else 0
        bob = sin(phase) if name in ['idle', 'run', 'wall_climb'] else cos(phase) * 0.6
        head_y = 25 + bob
        hips_y = 60 + bob
        left_hand, right_hand = (19, 55 + stride * .5), (44, 55 - stride * .5)
        left_foot, right_foot = (26 + stride, 77 - max(0, cos(phase)) * 6 if name == 'run' else 77), (38 - stride, 77 - max(0, -cos(phase)) * 6 if name == 'run' else 77)
        if name in ['jump', 'air_jump', 'wall_jump']:
            left_foot, right_foot = (20, 67), (43, 71)
            left_hand, right_hand = (18, 42), (46, 35)
        if name == 'fall':
            left_hand, right_hand = (16, 35), (49, 35)
        if name in ['wall_grip', 'wall_climb', 'ledge_hang']:
            reach = (frame % 2) * 7 if name == 'wall_climb' else 0
            left_hand, right_hand = (47, 29 + reach), (51, 25 - reach)
            left_foot, right_foot = (43, 70), (48, 63 + reach)
        if name == 'mantle':
            left_hand, right_hand = (44, 24), (51, 30)
            left_foot, right_foot = (22 + frame * 4, 65 + frame * 4), (43, 63 + frame * 4)
        if name == 'dash':
            left_hand, right_hand = (13, 48), (49, 45)
            left_foot, right_foot = (18, 72), (43, 65)
        if name == 'parry':
            left_hand, right_hand = (42, 36), (48, 33)
        if name == 'attack':
            right_hand = [(43, 31), (53, 48), (42, 61)][frame]
        if name == 'hurt':
            left_hand, right_hand = (16, 45), (43, 39)
        if name == 'land':
            head_y += 7 - frame * 5
            hips_y += 5 - frame * 3
        rotation = frame * 90 if name == 'air_jump' else (-14 if name == 'dash' else 0)
        if name == 'dead':
            rotation = min(90, frame * 45)
        limb = lambda start, end, color, width: f'<path d="M{start[0]},{start[1]} L{end[0]},{end[1]}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>'
        svg = '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="80" viewBox="0 0 64 80">'
        svg += f'<g transform="rotate({rotation} 32 48)">'
        svg += f'<path d="M24,37 L18,{65 + cos(phase) * 3} L37,61 L39,38 Z" fill="#173f4c"/>'
        svg += limb((29, hips_y), left_foot, '#26343e', 7) + limb((36, hips_y), right_foot, '#364851', 7)
        svg += limb(left_foot, (left_foot[0]+4,left_foot[1]), '#e6c49b', 5) + limb(right_foot, (right_foot[0]+5,right_foot[1]), '#e6c49b', 5)
        svg += f'<path d="M24,36 L40,36 L42,{hips_y} L24,{hips_y} Z" fill="#de8b43" stroke="#2a3840" stroke-width="2"/>'
        svg += f'<path d="M25,43 L40,54 M24,59 L42,59" stroke="#f1d08b" stroke-width="4"/>'
        svg += limb((26,40),left_hand,'#ac6940',5) + limb((39,40),right_hand,'#e9b07c',5)
        svg += f'<circle cx="33" cy="{head_y}" r="9" fill="#e9b07c"/><path d="M23,{head_y} Q23,{head_y-13} 36,{head_y-10} L42,{head_y-2} L30,{head_y-4} Z" fill="#26343e"/>'
        svg += f'<circle cx="38" cy="{head_y}" r="1.5" fill="#172c32"/>'
        if name in ['attack', 'parry']:
            x,y = right_hand
            svg += limb((x,y),(min(63,x+9),max(2,y-20)),'#b7e3df',3)
        svg += '</g></svg>'
        path = folder / f'{name}_{frame}.svg'
        path.write_text(svg, encoding='utf-8')
        resource_id = f'f{len(resources)}'
        resources.append(f'[ext_resource type="Texture2D" path="res://assets/sprites/player/{path.name}" id="{resource_id}"]')
        frames.append('{"duration": 1.0, "texture": ExtResource("'+resource_id+'")}')
    animations.append('{"frames": [' + ', '.join(frames) + '], "loop": '+str(loop).lower()+', "name": &"'+name+'", "speed": '+str(float(fps))+'}')
(root/'data/player/player_frames.tres').write_text('[gd_resource type="SpriteFrames" load_steps='+str(len(resources)+1)+' format=3]\n'+'\n'.join(resources)+'\n[resource]\nanimations = ['+',\n'.join(animations)+']\n', encoding='utf-8')
print('Generated', len(resources), 'original SVG frames across', len(clips), 'animations.')
