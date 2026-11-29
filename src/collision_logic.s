.include "collision_utilities.s"
;Two AABBs overlap when:
;   A.left < B.right
;   A.right > B.left
;   A.top < B.bottom
;   A.bottom > B.top
;All four conditions must hold.
;store one aabb for madeline.
;and check it against every aabb with some general routine
; use collision_a and collision_b, store result of collision: object type, collided in collision_result
check_aabb_collision:

    rts







check_player_objects_collisions:


    rts





resolve_horizontal_env_collisions:
    ; if zero not execute
    lda player + PLAYER_VELOCITY_X
    ; beq @done - not working because @done label is further than 127 or -128 bytes
    bne :+
    rts
    :

    ;same check as for vertical_collisions but we are checking not top and bottom but left and right
    lda player + PLAYER_Y
    clc
    adc player + PLAYER_AABB_MIN_Y

    jsr world_y_to_tile_y

    sta collision_start_tile_y

    lda player + PLAYER_Y
    clc
    adc player + PLAYER_AABB_MAX_Y
    sec 
    sbc #$1 ; aabb maximumm boundaries are exclusive so that is why subtracting one

    jsr world_y_to_tile_y

    sta collision_end_tile_y


    ;checkign whether moving left or right
    lda player + PLAYER_VELOCITY_X
    bmi @leftmove


    ;rightmove
    lda player + PLAYER_AABB_MAX_X
    sec
    sbc #$1 ; aabb maximumm boundaries are exclusive so that is why subtracting one
    clc
    adc player + PLAYER_LOW_X
    sta collision_world_x_low

    lda player + PLAYER_HIGH_X
    adc #$00
    sta collision_world_x_high


    jsr world_x_to_tile_x
    sta collision_tile_x


    jsr check_solid_tiles_in_column
    cmp #TILE_SOLID
    bne @done

    
    jsr tile_x_to_world_x

    sec
    lda collision_world_x_low
    sbc player + PLAYER_AABB_MAX_X
    sta player + PLAYER_LOW_X

    lda collision_world_x_high
    sbc #$00
    sta player + PLAYER_HIGH_X

    lda #$0
    sta player + PLAYER_VELOCITY_X
    jmp @done

    @leftmove:
        lda player + PLAYER_LOW_X
        clc
        adc player + PLAYER_AABB_MIN_X

        sta collision_world_x_low

        lda player + PLAYER_HIGH_X
        adc #$00
        sta collision_world_x_high

        jsr world_x_to_tile_x
        sta collision_tile_x
       
        jsr check_solid_tiles_in_column
        cmp #TILE_SOLID
        bne @done
        
        lda collision_tile_x
        clc
        adc #1 ; taking next tile
        sta collision_tile_x

        jsr tile_x_to_world_x

        sec
        lda collision_world_x_low
        sbc player + PLAYER_AABB_MIN_X
        sta player + PLAYER_LOW_X

        lda collision_world_x_high
        sbc #$00
        sta player + PLAYER_HIGH_X

        lda #$0
        sta player + PLAYER_VELOCITY_X

    @done:
        rts



resolve_vertical_env_collisions:
    ;before resolving our collisions set up grounded flag to 0
    lda player + PLAYER_FLAGS
    and #%11111101
    sta player + PLAYER_FLAGS

    ;if zero not execute    
    lda player + PLAYER_VELOCITY_Y
    ; beq @done - not working because @done is further than -128; 127 bytes
    bne :+
    rts
    :

    ;checking only two either two on top or two on bottom points
    ;but we need to check every index between those two points
    ;because 
    ;Environment tiles (8 pixels each):
    ;|  Tile 0  |  Tile 1  |  Tile 2  |
    ;      [------ Player ------]
    ;          12 pixels wide
    lda player + PLAYER_LOW_X
    clc
    adc player + PLAYER_AABB_MIN_X
    sta collision_world_x_low

    lda player + PLAYER_HIGH_X
    adc #$00
    sta collision_world_x_high
    

    jsr world_x_to_tile_x
    sta collision_start_tile_x

    lda player + PLAYER_AABB_MAX_X
    sec 
    sbc #$1 ; aabb maximumm boundaries are exclusive so that is why subtracting one

    clc
    adc player + PLAYER_LOW_X
    sta collision_world_x_low

    lda player + PLAYER_HIGH_X
    adc #$00
    sta collision_world_x_high

    jsr world_x_to_tile_x
    sta collision_end_tile_x

    ;;;;;CHECKING WHETHER MOVING UP OR DOWN
    lda player + PLAYER_VELOCITY_Y
    bmi @upmove

    ;downmove
    lda player + PLAYER_Y
    clc
    adc player + PLAYER_AABB_MAX_Y
    sec 
    sbc #$1 ; aabb maximum boundaries are exclusive so that is why subtracting ones

    jsr world_y_to_tile_y
    sta collision_tile_y


    jsr check_solid_tiles_in_row
    cmp #TILE_SOLID
    bne @done

    ;convering tile row to pixel so we can place him 
    ;on top of that platform that was hit
    lda collision_tile_y
    jsr tile_y_to_world_y

    sec
    sbc player + PLAYER_AABB_MAX_Y
    sta player + PLAYER_Y

    lda #$0
    sta player + PLAYER_VELOCITY_Y


    lda player + PLAYER_FLAGS
    ora #%00000010 ;grounded flag
    sta player + PLAYER_FLAGS


    jmp @done

    @upmove:
        lda player + PLAYER_Y
        clc
        adc player + PLAYER_AABB_MIN_Y

        jsr world_y_to_tile_y
        sta collision_tile_y

        jsr check_solid_tiles_in_row
        cmp #TILE_SOLID
        bne @done

        ;convering tile row to pixel so we can place him 
        ;on top of that platform that was hit
        lda collision_tile_y
        clc
        adc #$1

        jsr tile_y_to_world_y

        ;player's local top offset
        sec
        sbc player + PLAYER_AABB_MIN_Y
        sta player + PLAYER_Y

        lda #$0
        sta player + PLAYER_VELOCITY_Y

    @done:
        rts




; takes first xpos from collision_start_tile_x and iterates to last xpos from collision_end_tile_x register
; uses ypos from collision_tile_y register
; stores results in register a
check_solid_tiles_in_row:
    ldx collision_start_tile_x
    @loop:
        ldy collision_tile_y
        ;x = tile xpos
        ;y = tile ypos
        jsr get_collision_tile_type

        cmp #TILE_SOLID
        beq @solid

        ;if we reached last tile and still no collision just return no collision
        cpx collision_end_tile_x
        beq @no_collision

        inx
        jmp @loop

    @solid:
        lda #TILE_SOLID 
        rts
    @no_collision:
        lda #TILE_EMPTY
        rts


; takes first ypos from collision_start_tile_y and iterates to last xpos from collision_end_tile_y register
; uses xpos from collision_tile_x register
; stores results in register a
check_solid_tiles_in_column:
    ldy collision_start_tile_y
    @loop:
        ldx collision_tile_x
        ;x = tile xpos
        ;y = tile ypos
        jsr get_collision_tile_type

        cmp #TILE_SOLID
        beq @solid

        cpy collision_end_tile_y
        beq @no_collision

        iny
        jmp @loop
    @solid:
        lda #TILE_SOLID
        rts
    @no_collision:
        lda #TILE_EMPTY
        rts
