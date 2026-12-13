spawn_death_orbs:
    lda #DEATH_ORB_TILE ;defined one tile index because every orb uses one index
    sta current_death_orb_tile_index


    ;reset everything for the animation and stuff
    lda #0
    sta death_orb_animation_timer 
    sta death_orb_age
    sta death_orb_angle


    lda #DEATH_ORB_DURATION
    sta death_orb_timer

    ;defined start position from player world position to the screen position
    ;world - scroll
    lda player + PLAYER_LOW_X
    sec 
    sbc scroll + SCROLL_X_COPY
    clc
    adc #4 ;centering orb
    ;offset 4 because we are centering 8 by 8 orb inside 16 by 16 
    ;player sprite thus it needs to have 4 pixel offset
    sta death_orb_origin_x

    lda player + PLAYER_Y
    clc
    ;same as for x
    adc #4
    sta death_orb_origin_y


    ;just looping and defining origins x and y for 8 orbs
    ldx #$0
    @loop:
        lda death_orb_origin_x
        sta death_orb_x, x

        lda death_orb_origin_y
        sta death_orb_y, x

        inx
        cpx #DEATH_ORB_COUNT
        bne @loop

    jsr draw_death_orbs
    rts



draw_death_orbs:
    ldx #$0
    ;x will store "logical index" - 0;7
    @loop:
        txa ;multiply index by 4 by shifting as each sprite occupies 4 bytes
        asl
        asl
        tay;y will store "physical index" in bytes

        lda death_orb_y, x
        sta OAM_BUFFER_RAM + OAM_DEATH_ORB_START + 0, y

        lda current_death_orb_tile_index
        sta OAM_BUFFER_RAM + OAM_DEATH_ORB_START + 1, y
        
        lda physics_flags 
        and #%00000010
        beq @blue

        @normal:
            lda #$01
            jmp :+
        @blue:
            lda #$02
        :
        
        sta OAM_BUFFER_RAM + OAM_DEATH_ORB_START + 2, y

        lda death_orb_x, x
        sta OAM_BUFFER_RAM + OAM_DEATH_ORB_START + 3, y

        inx 

        cpx #DEATH_ORB_COUNT
        bne @loop

    rts


update_death_orbs:
    lda death_orb_timer
    beq @done
    
    jsr update_orb_animation

    inc death_orb_age

    lda death_orb_age
    cmp #(FRAME_COUNT_MOVE_TO_ORBIT+1)
    ;if frames that it needs to move to orbit passed, we start circling on the orbit
    ;does not depend on the distance from the object, just frame based because it is easier
    bcs @circle_orbit

    @move_to_orbit:
        jsr move_death_orbs_to_orbit ;use velocity from rom to updat the x and y for each orb
        jmp @draw
    @circle_orbit:
        ;rotate every 4 frames
        lda death_orb_age
        and #3  ; % 4
        bne @move_orbs
        
        inc death_orb_angle
    @move_orbs:
        jsr move_death_orbs_on_orbit
    @draw:
        jsr draw_death_orbs ;i should move it outside the update, dumb
        dec death_orb_timer

    @done:
        rts


hide_death_orbs_oam:
    ldy #0
    @loop:
        lda #$ff
        sta OAM_BUFFER_RAM + OAM_DEATH_ORB_START, y

        tya
        clc
        adc #4
        tay

        cpy #32
        bne @loop
    
    rts



update_orb_animation:
    inc death_orb_animation_timer

    lda death_orb_animation_timer
    cmp #DEATH_ORB_FRAME_DURATION
    bcc @done

    lda #0
    sta death_orb_animation_timer

    lda current_death_orb_tile_index ; orb tiles are stores consecutively in the chr
                                    ; table so we can iterate over indecies without any probelms 
                                    ;but need to be careful with chr and DEATH_ORB_ANIMATION_FRAME_COUNT value
    cmp #(DEATH_ORB_TILE+DEATH_ORB_ANIMATION_FRAME_COUNT - 1)
    beq @done ; we are not looping like with other animations

    inc current_death_orb_tile_index

    @done:
        rts


move_death_orbs_to_orbit:
    ldx #0
    @loop:
        lda death_orb_x, x
        clc
        adc death_orb_velocity_x, x
        sta death_orb_x, x

        lda death_orb_y, x
        clc
        adc death_orb_velocity_y, x
        sta death_orb_y, x

        inx
        cpx #DEATH_ORB_COUNT
        bne @loop

    rts


move_death_orbs_on_orbit:
    ;x will store "logical index" - 0;7
    ldx #0

    @loop: 
        ;each orb is positioned 4 positions away from next and previous orb
        txa
        asl
        asl
        clc
        adc death_orb_angle

        and #%00011111 ;wrapping around 32 entry lut in rom with positions
        tay ;y will store "physical index" in bytes

        ;x = origin x + position on the circle x(which is offset)
        ;so those positions are in like object space
        lda death_orb_origin_x
        clc
        adc death_orb_circle_pos_x, y
        sta death_orb_x, x

        ;y = origin y + position on the circle y(which is offset)
        lda death_orb_origin_y
        clc
        adc death_orb_circle_pos_y, y
        sta death_orb_y, x

        inx
        cpx #DEATH_ORB_COUNT
        bne @loop


    rts
