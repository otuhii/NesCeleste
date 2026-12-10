.include "strawberries.s"
.include "shards.s"


initialize_pickups:
    jsr initialize_strawberries
    jsr intiialize_shards
    rts

check_player_pickup_collisions:
    jsr load_player_aabb

    jsr check_strawberry_collision
    jsr check_shard_collision
    
    rts


update_pickups:
    jsr update_strawberries
    jsr update_reset_shard_timer
    jsr update_shard_animation

    rts


draw_pickups:
    jsr draw_strawberries
    jsr draw_shards

    rts