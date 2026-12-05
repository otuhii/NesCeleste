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
    lda #WALL_NONE
    sta player_wall_contact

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
    cmp #TILE_DEATH_HIT
    
    bne :+ ;player dead is not available for regular branching because it exceeds -128;127 range
        jsr player_dead
        rts
    :

    cmp #TILE_SOLID
    bne @done

    lda #WALL_RIGHT
    sta player_wall_contact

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
        cmp #TILE_DEATH_HIT
        bne :+ ;player dead is not available for regular branching because it exceeds -128;127 range
            jsr player_dead
            rts
        :

        cmp #TILE_SOLID
        bne @done

        lda #WALL_LEFT
        sta player_wall_contact
        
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
    cmp #TILE_DEATH_HIT
    bne :+ ;player dead is not available for regular branching because it exceeds -128;127 range
        jsr player_dead
        rts
    :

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
        cmp #TILE_DEATH_HIT
        bne :+ ;player dead is not available for regular branching because it exceeds -128;127 range
            jsr player_dead
            rts
        :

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
        jsr check_collision_tile

        cmp #TILE_SOLID
        beq @solid

        cmp #TILE_DEATH_HIT
        beq @dead

        ;if we reached last tile and still no collision just return no collision
        cpx collision_end_tile_x
        beq @no_collision

        inx
        jmp @loop

    @solid:
        lda #TILE_SOLID 
        rts
    @dead:
        lda #TILE_DEATH_HIT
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
        
        jsr check_collision_tile

        cmp #TILE_SOLID
        beq @solid

        cmp #TILE_DEATH_HIT
        beq @dead

        cpy collision_end_tile_y
        beq @no_collision

        iny
        jmp @loop
    @solid:
        lda #TILE_SOLID
        rts
    @dead:
        lda #TILE_DEATH_HIT
        rts
    @no_collision:
        lda #TILE_EMPTY
        rts




;input - 
; X = tile index X(0;63)
; Y = tile index Y(0; 29)
;output -
; A = TILE_EMPTY
; A = TILE_SOLID
; A = TILE_DEATH_HIT
check_collision_tile:
    jsr get_collision_tile_type

    cmp #TILE_SOLID
    beq @done

    cmp #TILE_EMPTY
    beq @done

    jsr check_spike_contact
    beq @empty

    lda #TILE_DEATH_HIT
    rts

    @empty:
        lda #TILE_EMPTY

    @done:
        rts




;NAMES SIGNIFY FACING DIRECTION THUS TILE_SPIKE_UP - spikes are facing up direction 
;function that accounts for spikes having smaller hitbox than full tiles
;input 
; A = tile collision type
; X = tile X (0; 63)
; Y = tile Y (0; 29)

;output 
;  a = 1 if player actually touches spikes
;  a = 0 otherwise
check_spike_contact:
    cmp #TILE_SPIKE_UP
    beq @up

    cmp #TILE_SPIKE_DOWN
    beq @down

    cmp #TILE_SPIKE_LEFT
    beq @left

    cmp #TILE_SPIKE_RIGHT
    beq @right

    jmp @miss

    @up:
        ;hit if player bottom > tileTop + SPIKE_INSET
        tya
        jsr tile_y_to_world_y

        clc
        adc #SPIKE_INSET
        sta collision_spike_boundary

        lda player + PLAYER_Y
        clc
        adc player + PLAYER_AABB_MAX_Y

        cmp collision_spike_boundary
        bcc @miss ; if player bottom is smaller than boundary
        beq @miss ; if position is equal boundary
        jmp @hit
    @down:
        ;hit if player top < tile_bottom - SPIKE_INSET
        tya
        jsr tile_y_to_world_y
        clc
        adc #(8-SPIKE_INSET)
        sta collision_spike_boundary

        lda player + PLAYER_Y
        clc
        adc player + PLAYER_AABB_MIN_Y

        cmp collision_spike_boundary
        bcc @miss
        jmp @hit

    @left:
        ;hit if player right > tileLeft + SPIKE_INSET
        stx collision_tile_x
        jsr tile_x_to_world_x

        clc
        lda collision_world_x_low
        adc #SPIKE_INSET
        sta collision_world_x_low

        lda collision_world_x_high
        adc #0
        sta collision_world_x_high

        clc
        lda player + PLAYER_LOW_X
        adc player + PLAYER_AABB_MAX_X
        sta collision_player_edge_low

        lda player + PLAYER_HIGH_X
        adc #0

        cmp collision_world_x_high
        bcc @miss ; means that high byte for player is 0 and tile is 1 thus they are in different tables thus imposible to hit => miss
        bne @hit ;means that high byte for player is bigger than tile high byte(which is not really possible but just a guard)

        ;low byte comparison if high bytes are equal
        lda collision_player_edge_low
        cmp collision_world_x_low
        bcc @miss
        beq @miss

        jmp @hit

    @right:
        ;hit if player left < tileRight - SPIKE_INSET
        stx collision_tile_x
        jsr tile_x_to_world_x

        clc
        lda collision_world_x_low
        adc #(8 - SPIKE_INSET)
        sta collision_world_x_low

        lda collision_world_x_high
        adc #0
        sta collision_world_x_high


        clc
        lda player + PLAYER_LOW_X
        adc player + PLAYER_AABB_MIN_X
        sta collision_player_edge_low

        lda player + PLAYER_HIGH_X
        adc #0

        cmp collision_world_x_high
        bcc @hit ;same as for left check but reversed
        bne @miss

        lda collision_player_edge_low
        cmp collision_world_x_low
        bcc @hit


    @miss:
        lda #0
        rts
    @hit:
        lda #1
        rts
