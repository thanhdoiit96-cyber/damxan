"""Generate prototype sprites and assemble the player SpriteFrames resource."""
from pathlib import Path
from math import sin, cos, pi
root = Path(__file__).resolve().parents[1]
folder = root / 'assets/sprites/player'
folder.mkdir(parents=True, exist_ok=True)
clips = {'idle': (4, 5, True), 'run': (6, 10, True), 'jump': (2, 6, True), 'fall': (2, 6, True), 'air_jump': (4, 16, False), 'wall_grip': (2, 3, True), 'wall_climb': (4, 8, True), 'ledge_hang': (2, 3, True), 'mantle': (4, 10, False), 'wall_jump': (2, 10, False), 'dash': (2, 12, True), 'attack': (3, 9, False), 'parry': (2, 8, True), 'hurt': (2, 8, False), 'dead': (3, 6, False), 'land': (2, 12, False)}
resources = ['[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-idle-v04.png" id="idle_atlas"]']
atlas_frames = []
animations = []

def add_atlas_clip(clip, atlas, row, fps, durations, width=64, start=0, loop=True):
    frames = []
    for frame, duration in enumerate(durations):
        frame_id = f'{clip}_{frame}'
        atlas_frames.append(
            f'[sub_resource type="AtlasTexture" id="{frame_id}"]\n'
            f'atlas = ExtResource("{atlas}")\n'
            f'region = Rect2({width * (start + frame)}, {80 * row}, {width}, 80)\n'
            'filter_clip = true\n'
        )
        frames.append(f'{{"duration": {duration}, "texture": SubResource("{frame_id}")}}')
    animations.append('{"frames": [' + ', '.join(frames) + f'], "loop": {str(loop).lower()}, "name": &"{clip}", "speed": {fps}}}')

for name, (count, fps, loop) in clips.items():
    if name == 'idle':
        add_atlas_clip(name, 'idle_atlas', 0, 5.0, (2.0, 1.0, 2.0, 1.0))
        continue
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
        resource_id = f'f{len(resources) - 1 + len(atlas_frames)}'
        resources.append(f'[ext_resource type="Texture2D" path="res://assets/sprites/player/{path.name}" id="{resource_id}"]')
        frames.append('{"duration": 1.0, "texture": ExtResource("'+resource_id+'")}')
    animations.append('{"frames": [' + ', '.join(frames) + '], "loop": '+str(loop).lower()+', "name": &"'+name+'", "speed": '+str(float(fps))+'}')
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-walk-v03.png" id="walk_atlas"]')
add_atlas_clip('walk_right', 'walk_atlas', 0, 5.0, (1.0,) * 4)
add_atlas_clip('walk_left', 'walk_atlas', 1, 5.0, (1.0,) * 4)
add_atlas_clip('idle_left', 'idle_atlas', 1, 5.0, (2.0, 1.0, 2.0, 1.0))
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-run-v02.png" id="run_atlas"]')
add_atlas_clip('run_right', 'run_atlas', 0, 9.0, (1.0,) * 4, width=80)
add_atlas_clip('run_left', 'run_atlas', 1, 9.0, (1.0,) * 4, width=80)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-jump-v03.png" id="jump_atlas"]')
for row, direction in enumerate(('right', 'left')):
    add_atlas_clip(f'jump_{direction}', 'jump_atlas', row, 12.0, (1.0,) * 3, width=96, loop=False)
    add_atlas_clip(f'fall_{direction}', 'jump_atlas', row, 10.0, (1.0,), width=96, start=3)
    add_atlas_clip(f'air_jump_{direction}', 'jump_atlas', row, 18.75, (1.0,) * 6, width=96, start=6, loop=False)
    add_atlas_clip(f'land_{direction}', 'jump_atlas', row, 10.0, (1.2, 0.6), width=96, start=4, loop=False)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-climb-v02.png" id="climb_atlas"]')
for row, direction in enumerate(('right', 'left')):
    for clip, start, count in (
        ('stow', 0, 2), ('stored', 2, 1),
        ('ledge_hang', 6, 1), ('mantle', 7, 4),
    ):
        add_atlas_clip(f'{clip}_{direction}', 'climb_atlas', row, 6.0, (1.0,) * count, width=96, start=start)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-wall-climb-v04.png" id="wall_atlas"]')
for row, direction in enumerate(('right', 'left')):
    add_atlas_clip(f'wall_grip_{direction}', 'wall_atlas', row, 5.0, (1.0,), width=96)
    add_atlas_clip(f'wall_climb_{direction}', 'wall_atlas', row, 5.0, (1.0, 1.0), width=96)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-stored-land-v02.png" id="stored_land_atlas"]')
for row, direction in enumerate(('right', 'left')):
    add_atlas_clip(f'stored_land_{direction}', 'stored_land_atlas', row, 13.6364, (1.0,) * 3, width=96, loop=False)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-stored-air-v02.png" id="stored_air_atlas"]')
for row, direction in enumerate(('right', 'left')):
    add_atlas_clip(f'stored_jump_{direction}', 'stored_air_atlas', row, 12.0, (1.0, 1.0), width=96, loop=False)
    add_atlas_clip(f'stored_fall_{direction}', 'stored_air_atlas', row, 10.0, (1.0,), width=96, start=2)
    add_atlas_clip(f'stored_air_jump_{direction}', 'stored_air_atlas', row, 18.75, (1.0,) * 6, width=96, start=3, loop=False)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-combat-v02.png" id="combat_atlas"]')
for row, direction in enumerate(('right', 'left')):
    for strike in range(3):
        add_atlas_clip(f'attack_{strike + 1}_{direction}', 'combat_atlas', row, 10.0, (1.0,) * 3, width=128, start=3 * strike, loop=False)
    add_atlas_clip(f'guard_{direction}', 'combat_atlas', row, 10.0, (1.0,), width=128, start=9)
    add_atlas_clip(f'parry_{direction}', 'combat_atlas', row, 10.0, (1.0,), width=128, start=10)
resources.append('[ext_resource type="Texture2D" path="res://assets/sprites/player/dam-san-reaction-v01.png" id="reaction_atlas"]')
for row, direction in enumerate(('right', 'left')):
    for col, clip in enumerate(('dash', 'hurt', 'dead', 'stored_hurt', 'stored_dead')):
        add_atlas_clip(f'{clip}_{direction}', 'reaction_atlas', row, 8.0, (1.0,), width=128, start=col, loop=not clip.endswith('dead'))
(root/'data/player/player_frames.tres').write_text('[gd_resource type="SpriteFrames" load_steps='+str(len(resources)+len(atlas_frames)+1)+' format=3]\n'+'\n'.join(resources)+'\n\n'+'\n'.join(atlas_frames)+'\n[resource]\nanimations = ['+',\n'.join(animations)+']\n', encoding='utf-8')
print('Assembled', len(animations), 'animations with', len(resources) - 10, 'SVG frames and', len(atlas_frames), 'pixel frames.')
