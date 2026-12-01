extends RefCounted
## Source pixel sockets: joint centers are inside painted caps, not region borders.
const SEGMENTS: Dictionary = {
&"upper_near": {"a": Vector2(81, 26), "b": Vector2(86, 242), "cross_width": 114, "width": 5.5},
&"fore_near": {"a": Vector2(62, 28), "b": Vector2(96.5, 255), "cross_width": 110, "width": 4.5},
&"upper_far": {"a": Vector2(66.5, 26), "b": Vector2(80, 242), "cross_width": 114, "width": 5.5},
&"fore_far": {"a": Vector2(58, 27), "b": Vector2(52.5, 246), "cross_width": 110, "width": 4.5},
&"thigh_near": {"a": Vector2(86.5, 27), "b": Vector2(73, 251), "cross_width": 145, "width": 7},
&"shin_near": {"a": Vector2(78.5, 27), "b": Vector2(76.5, 258), "cross_width": 130, "width": 5.5},
&"thigh_far": {"a": Vector2(92.5, 27), "b": Vector2(97.5, 249), "cross_width": 145, "width": 7},
&"shin_far": {"a": Vector2(70, 27), "b": Vector2(71.5, 256), "cross_width": 130, "width": 5.5},
}
const HANDS: Dictionary = {
&"hand_near": {"wrist": Vector2(54.5, 22), "grip": Vector2(64, 135)},
&"hand_far": {"wrist": Vector2(57.5, 21), "grip": Vector2(61, 129)},
}
const FEET: Dictionary = {
&"foot_near": Vector2(52.5, 36.6667),
&"foot_far": Vector2(56.5, 31.6667),
}
