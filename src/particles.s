;;;;;;;;;;;;;;;;;;;;
;;;  DEATH ORBS  ;;;
;;;;;;;;;;;;;;;;;;;;


death_orb_velocity_x:
    .byte 0, 1, 2, 1, 0, $FF, $FE, $FF

death_orb_velocity_y:
    .byte $FE, $FF, 0, 1, 2, 1, 0, $FF


spawn_death_orbs:
    lda #DEATH_ORB_TILE
    sta current_death_orb_tile_index

    lda #0
    sta death_orb_animation_timer

    lda #DEATH_ORB_DURATION
    sta death_orb_timer

    lda player + PLAYER_LOW_X
    sec 
    sbc scroll + SCROLL_X_COPY
    clc
    adc #4 ;centering orb
    sta death_orb_origin_x

    lda player + PLAYER_Y
    clc
    adc #4
    sta death_orb_origin_y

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

        lda #$01 ;later when dash will be added change it so color will depending on is dash available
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


    ldx #$0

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

        jsr draw_death_orbs

        dec death_orb_timer

    @done:
        rts





hide_player_oam:
    ldy #$0
    @loop:
        lda #$ff
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS, y

        tya
        clc
        adc #4
        tay

        cpy #32
        bne @loop
    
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

    lda current_death_orb_tile_index
    cmp #(DEATH_ORB_TILE+DEATH_ORB_ANIMATION_FRAME_COUNT - 1)
    beq @done

    inc current_death_orb_tile_index

    @done:
        rts
