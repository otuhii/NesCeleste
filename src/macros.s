;https://cc65.github.io/doc/ca65.html#s12
.macro STRAWBERRY world_x, world_y, level
        ;low        high
    .byte <world_x, >world_x, world_y, level
.endmacro

.macro SHARD world_x, world_y, level
    .byte <world_x, >world_x, world_y, level
.endmacro
