;intitial game data
;should remain constant over time, used for level reseting after player death
game_info: 
    .res 3

;SOME GENERAL STUFF
dash_elapsed_frames:;to calculate the time for the dash
    .res 1

jump_elapsed_frames:
    .res 1

walk_elapsed_frames:
    .res 1
    
physics_flags:; first bit for non idle dash , second bit for dash availability
;third gravity appliment flag, fourth bit for jump availability
;sixth bit for being on the wall
;seventh and eighth are counter to see if you are on the ground or not
    .res 1
new_frame_starts:
    .res 1
player: 
    .res 17

score:
    .res 3
score_temp:   
    .res 3
score_redraw_check: 
    .res 1
score_digits:
    .res 6

;;;;INPUT
previous_frame_controller:
    .res 1
current_frame_controller:
    .res 1
;;;;ANIMATIONS
selected_animation: ; 16 bit address to rom predefined animation oam layouts
    .res 2
selected_hair_animation:
    .res 2
selected_hair_offsets:
    .res 2


;;COLLISIONS


;;;;;;;;;;;;;;;;;;;;;;;;
;aabb object collisions;
;;;;;;;;;;;;;;;;;;;;;;;;
collision_a: 
    .res AABB_SIZE
collision_b: 
    .res AABB_SIZE
;;;;;;;;;;;;;;;;;;;;;;;;



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;environment index collisions with collision table;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
collision_world_x_low:
    .res 1
collision_world_x_high:
    .res 1

;vertical collision when y is fixed and we have range of x so we check all tiles spanned by player aabb
collision_start_tile_x: ;left corner x in tile indices range
    .res 1
collision_end_tile_x: ;right corner x in tile indices range
    .res 1
collision_tile_y: ;corner y that picks either top or bottom of aabb
    .res 1

;horizontal collision when x is fixed and we have range of y so we check all tiles spanned by player aabb
collision_start_tile_y: ;top corner y in tile indices range
    .res 1
collision_end_tile_y: ;bottom curner y in tile indices range
    .res 1
collision_tile_x: ; ;x value that picks either right or left of aabb
    .res 1

collision_byte_index: ; offset for collisition_table to get to byte that includes desired tile
                                    ;(because info for one tile is only 2 bit)
    .res 1
collision_packed_byte:
    .res 1
collision_tile_type:
    .res 1

collision_table: ; depending in which nametables our player is, we will apply some offset to the collision look up
    .res 1

collision_spike_boundary:
    .res 1
collision_player_edge_low:
    .res 1



;crouching
player_wall_contact:
    .res 1
wall_jump_lock:
    .res 1
last_wall_side:
    .res 1
wall_memory_frames:
    .res 1


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

nametable_read_ptr:
    .res 2 ;absolute memory address to help me read/write 1024 bytes of nametable



;;;;;;;;;;;;;;;;;;;;;;;;
;;     SCROLLING     ;;;
;;;;;;;;;;;;;;;;;;;;;;;;
scroll:
    .res 2
;;;;;;;;;;;;;;;;;;;;;;;;
;;     Levels        ;;;
;;;;;;;;;;;;;;;;;;;;;;;;
current_level:
    .res 1

;;;;;;;;;;;;;;;;;;;;;;;;
;;;PPU REGISTER COPIES;;
;;;;;;;;;;;;;;;;;;;;;;;;
ppuctrl_copy:
    .res 1
ppumask_copy:
    .res 1
;;;;;;;;;;;;;;;;;;;;;;;;
;;;     PARTICLES   ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;

;;death
death_orb_x: 
    .res DEATH_ORB_COUNT
death_orb_y:
    .res DEATH_ORB_COUNT
death_orb_timer: ; lifetime_count to 0
    .res 1
death_orb_age: ;0 to lifetime_count
    .res 1
death_orb_angle:   
    .res 1
death_orb_origin_x:
    .res 1
death_orb_origin_y:
    .res 1
current_death_orb_tile_index:
    .res 1
death_orb_animation_timer:
    .res 1



;;snow
snow_particle_x:
    .res SNOW_PARTICLE_COUNT
snow_particle_y:
    .res SNOW_PARTICLE_COUNT
snow_frame:
    .res 1

;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    STRAWBERRIES   ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;
camera_x_high: ;maybe should not be here
    .res 1


strawberry_collected:
    .res STRAWBERRY_COUNT
next_drawn_strawberry_oam_addr:
    .res 1
strawberry_screen_x:
    .res 1

strawberry_anim_frame:
    .res 1
strawberry_anim_timer:
    .res 1

strawberry_y_offset:
    .res 1
strawberry_y_direction: ;moving up or down
    .res 1
strawberry_movement_timer:
    .res 1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    DASH SHARDS        ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
shards_collected:
    .res SHARDS_COUNT
shards_renewal_timer: ; 0 is high byte and 1 is low byte
    .res (SHARDS_COUNT*2) ;16 bit counter for every shard
next_draw_shard_oam_addr:
    .res 1
shard_screen_x:
    .res 1
shards_anim_frame:
    .res 1
shards_anim_timer:
    .res 1
is_current_shard_collected:
    .res 1




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    SCREEN SHAKE       ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
shake_mode:
    .res 1
shake_offset_switch_timer:
    .res 1
current_offset_index: ;index to the rom values
    .res 1
current_x_offset:
    .res 1
current_y_offset:
    .res 1





    


;;pause menu
pause_menu:
    .res 5
text_ptr:
    .res 2
text_x:
    .res 1
text_y:
    .res 1
text_attribute:
    .res 1
flicker:
    .res 1
same_scanline:
    .res 1