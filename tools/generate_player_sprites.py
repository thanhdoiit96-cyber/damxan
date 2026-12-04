"""Assemble the player SpriteFrames resource."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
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

add_atlas_clip('idle', 'idle_atlas', 0, 5.0, (2.0, 1.0, 2.0, 1.0))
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
for clip in ('dash', 'dead', 'fall', 'hurt', 'jump', 'land', 'mantle', 'run', 'wall_climb', 'wall_grip'):
    right = next(animation for animation in animations if f'&"{clip}_right"' in animation)
    animations.append(right.replace(f'&"{clip}_right"', f'&"{clip}"'))
(root/'data/player/player_frames.tres').write_text('[gd_resource type="SpriteFrames" load_steps='+str(len(resources)+len(atlas_frames)+1)+' format=3]\n'+'\n'.join(resources)+'\n\n'+'\n'.join(atlas_frames)+'\n[resource]\nanimations = ['+',\n'.join(animations)+']\n', encoding='utf-8')
print('Assembled', len(animations), 'animations with', len(resources), 'atlases and', len(atlas_frames), 'pixel frames.')
