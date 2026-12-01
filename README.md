# Symmetrical Shadowcasting for godot

Line of sight algorithm by Albert Ford made in godot.
https://www.albertford.com/shadowcasting/

This algorithm can be used for calculating line of sight in turn based games or traditional roguelikes. There are two implementations in this repository: gdextention cpp and gdscript. Gdextension cpp is ~5-8 times faster.

Symmetric shadowcasting algorithm satisfies these properties:
* Symmetry
* Expansive walls
* Expanding pillar shadows
* No blind corners
* No artifacts
* Efficiency

Seeing through diagonal walls can be toggled by "diag_block" flag.

To install extract "symmetric_shadowcasting_cpp" folder into your "res://addons" folder.

See example project for the implementation.  
