initial_game_info:
    .byte $60, $50 ; spawn position x and y

palette_data:
	.byte $2F, $30, $21, $11 	;background palettes
    .byte $0F, $30, $3d, $2d 	
    .byte $0f, $39, $29, $19 	
    .byte $0f, $37, $16, $06 	

	.byte $3E, $14, $37, $2C	;sprite palettes
    .byte $0F, $36, $16, $06	
    .byte $00, $12, $21, $11	
    .byte $0F, $30, $29, $09 	


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;           ANIMATION           ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.include "pattern_indices.s" 
idle_frames:
    .byte TILE_IDLE_0_TL, TILE_IDLE_0_TR
    .byte TILE_IDLE_0_BL, TILE_IDLE_0_BR
    
    .byte TILE_IDLE_1_TL, TILE_IDLE_1_TR
    .byte TILE_IDLE_1_BL, TILE_IDLE_1_BR

run_frames:
    .byte TILE_RUN_0_TL, TILE_RUN_0_TR
    .byte TILE_RUN_0_BL, TILE_RUN_0_BR

    .byte TILE_RUN_1_TL, TILE_RUN_1_TR
    .byte TILE_RUN_1_BL, TILE_RUN_1_BR

    .byte TILE_RUN_2_TL, TILE_RUN_2_TR
    .byte TILE_RUN_2_BL, TILE_RUN_2_BR

    .byte TILE_RUN_3_TL, TILE_RUN_3_TR
    .byte TILE_RUN_3_BL, TILE_RUN_3_BR

jump_frames:
    .byte TILE_JUMP_TL, TILE_JUMP_TR
    .byte TILE_JUMP_BL, TILE_JUMP_BR

fall_frames:
    .byte TILE_FALL_TL, TILE_FALL_TR
    .byte TILE_FALL_BL, TILE_FALL_BR

dash_frames:
    .byte TILE_DASH_TL, TILE_DASH_TR
    .byte TILE_DASH_BL, TILE_DASH_BR

crouch_frames:
    .byte TILE_CROUCH_0_TL, TILE_CROUCH_0_TR
    .byte TILE_CROUCH_0_BL, TILE_CROUCH_0_BR

    .byte TILE_CROUCH_1_TL, TILE_CROUCH_1_TR
    .byte TILE_CROUCH_1_BL, TILE_CROUCH_1_BR

    .byte TILE_CROUCH_2_TL, TILE_CROUCH_2_TR
    .byte TILE_CROUCH_2_BL, TILE_CROUCH_2_BR

    .byte TILE_CROUCH_3_TL, TILE_CROUCH_3_TR
    .byte TILE_CROUCH_3_BL, TILE_CROUCH_3_BR

    .byte TILE_CROUCH_4_TL, TILE_CROUCH_4_TR
    .byte TILE_CROUCH_4_BL, TILE_CROUCH_4_BR

idle_frame_count:
    .byte 2
idle_frame_duration:
    .byte 20

run_frame_count:
    .byte 4
run_frame_duration:
    .byte 10

crouch_frame_count:
    .byte 5
crouch_frame_duration:
    .byte 4




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;       HAIR            ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
idle_hair_frames:
    .byte TILE_HAIR_IDLE_TL, TILE_HAIR_IDLE_TR
    .byte TILE_HAIR_IDLE_BL, TILE_HAIR_IDLE_BR

fall_hair_frames:
    .byte TILE_HAIR_FALL_TL, TILE_HAIR_FALL_TR
    .byte TILE_HAIR_FALL_BL, TILE_HAIR_FALL_BR

dash_hair_frames:
    .byte TILE_HAIR_DASH_TL, TILE_HAIR_DASH_TR
    .byte TILE_HAIR_DASH_BL, TILE_HAIR_DASH_BR

;;more offset may be added as i will use other animation states
idle_hair_offsets:
    .byte 0, 0      ;idle frame 0 
    .byte 0, 1   ;idle frame 1, y in two's complement so 255 is -1

run_hair_offsets:
    .byte 255, 255
    .byte 255, 254
    .byte 255, 0
    .byte 255, 254

crouch_hair_offsets:
    .byte 1, 0
    .byte 1, 0
    .byte 0, 0
    .byte 1, 0
    .byte 0, 0



;defining some default 0 0 so states that should not have any 
;offset does not use some garbage ones from previous states
;need to be careful not to assign this to any state that has 
;animation because it needs to be able to only access one frame
default_hair_offsets:
    .byte 0, 0

snow_particle_initial_x:
    .byte 12, 55, 90, 134, 178
    .byte 205, 238, 30, 112, 162

snow_particle_initial_y:
    .byte 18, 58, 100, 144, 191
    .byte 216, 35, 173, 85, 210

snow_particle_types:
    .byte SNOW_TYPE_SMALL, SNOW_TYPE_BIG, SNOW_TYPE_BIG, SNOW_TYPE_SMALL, SNOW_TYPE_SMALL
    .byte SNOW_TYPE_BIG, SNOW_TYPE_SMALL, SNOW_TYPE_SMALL, SNOW_TYPE_BIG, SNOW_TYPE_SMALL

snow_wave_y:
    .byte 0, 1, 1, 2, 3, 3, 2, 1
    .byte 0, $FF, $FF, $FE, $FD, $FD, $FE, $FF

snow_particle_phase:
    .byte 0, 3, 7, 10, 1
    .byte 5, 12, 8, 2, 14

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;;       COLLISION DATA          ;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

level_collision_info_0_table_0:
    .incbin "visual_data/level_info/collisions_level_1.bin", 0, 480

level_collision_info_0_table_1:
    .incbin "visual_data/level_info/collisions_level_1.bin", 480, 480

level_collision_info_1_table_0:
    .incbin "visual_data/level_info/collisions_level_2.bin", 0, 480

level_collision_info_1_table_1:
    .incbin "visual_data/level_info/collisions_level_2.bin", 480, 480

level_collision_info_2_table_0:
    .incbin "visual_data/level_info/collisions_level_3.bin", 0, 480

level_collision_info_2_table_1:
    .incbin "visual_data/level_info/collisions_level_3.bin", 480, 480

level_collision_info_3_table_0:
    .incbin "visual_data/level_info/collisions_level_4.bin", 0, 480

level_collision_info_3_table_1:
    .incbin "visual_data/level_info/collisions_level_4.bin", 480, 480

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;           NAMETABLES               ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
   
title_screen_nametable_info:
    .incbin "visual_data/title_screen_nametables.bin"
        
level_nametable_info_0:
    .incbin "visual_data/level_info/nametables_level_1.bin"

level_nametable_info_1:
    .incbin "visual_data/level_info/nametables_level_2.bin"

level_nametable_info_2:
    .incbin "visual_data/level_info/nametables_level_3.bin"

level_nametable_info_3:
    .incbin "visual_data/level_info/nametables_level_4.bin"
    
endScreen_nametable_info:
    .incbin "visual_data/level_info/nametables_endScreen.bin"




;;;;;;;;;;;;;;;;;;;;
;;;  DEATH ORBS  ;;;
;;;;;;;;;;;;;;;;;;;;

death_orb_velocity_x:
    .byte 0, 1, 2, 1, 0, $FF, $FE, $FF ;velocity for each orb to be able to reach the orbit 

death_orb_velocity_y:
    .byte $FE, $FF, 0, 1, 2, 1, 0, $FF ;velocity for each orb to be able to reach the orbit

;positions that are used in order to set them to create notion of circling
death_orb_circle_pos_x:
    .byte $00,$03,$06,$09,$0B,$0D,$0F,$10
    .byte $10,$10,$0F,$0D,$0B,$09,$06,$03
    .byte $00,$FD,$FA,$F7,$F5,$F3,$F1,$F0
    .byte $F0,$F0,$F1,$F3,$F5,$F7,$FA,$FD

death_orb_circle_pos_y:
    .byte $F0,$F0,$F1,$F3,$F5,$F7,$FA,$FD
    .byte $00,$03,$06,$09,$0B,$0D,$0F,$10
    .byte $10,$10,$0F,$0D,$0B,$09,$06,$03
    .byte $00,$FD,$FA,$F7,$F5,$F3,$F1,$F0




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;         STRAWBERRIES            ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
.include "macros.s"

;expands to .byte $lowX, $highX, $Y, $level_info
strawberry_data:
    STRAWBERRY $01A5, $50, 0
    STRAWBERRY $0156, $28, 1
    STRAWBERRY $0029, $19, 2 ; enable after the fix for third strawberry
    STRAWBERRY $0018, $C8, 3 ; enable after the fix for strawberries

strawberry_animation_frames:
    .byte TILE_STRAWBERRY_0_TL, TILE_STRAWBERRY_0_TR
    .byte TILE_STRAWBERRY_0_BL, TILE_STRAWBERRY_0_BR

    .byte TILE_STRAWBERRY_1_TL, TILE_STRAWBERRY_1_TR
    .byte TILE_STRAWBERRY_1_BL, TILE_STRAWBERRY_1_BR

    .byte TILE_STRAWBERRY_2_TL, TILE_STRAWBERRY_2_TR
    .byte TILE_STRAWBERRY_2_BL, TILE_STRAWBERRY_2_BR

    .byte TILE_STRAWBERRY_3_TL, TILE_STRAWBERRY_3_TR
    .byte TILE_STRAWBERRY_3_BL, TILE_STRAWBERRY_3_BR



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;         DASH SHARDS              ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

shard_data:
    SHARD $00C2, $7A, 1
    SHARD $012F, $28, 1
    SHARD $0080, $16, 2
    SHARD $0159, $22, 2
    SHARD $018F, $22, 2
    SHARD $0150, $21, 3
    SHARD $0183, $57, 3
    SHARD $008B, $9E, 3
    SHARD $005E, $B4, 3 


shard_animation_frames:
    .byte TILE_SHARD_0_TL, TILE_SHARD_0_TR
    .byte TILE_SHARD_0_BL, TILE_SHARD_0_BR

    .byte TILE_SHARD_1_TL, TILE_SHARD_1_TR
    .byte TILE_SHARD_1_BL, TILE_SHARD_1_BR

    .byte TILE_SHARD_2_TL, TILE_SHARD_2_TR
    .byte TILE_SHARD_2_BL, TILE_SHARD_2_BR
    
    .byte TILE_SHARD_3_TL, TILE_SHARD_3_TR
    .byte TILE_SHARD_3_BL, TILE_SHARD_3_BR




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    SCREEN SHAKE       ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
shake_x_offsets:
    .byte $04, $FC, $03, $FD, $02, $FE, $01, $FF, $00       ;4, -4, 3, -3, 2, -2, 1, -1, 0
shake_y_offsets:
    .byte $FE, $02, $01, $FE, $FF, $01, $00, $00, $00       ;-2, 2, 1, -2, -1, 1, 0, 0, 0
