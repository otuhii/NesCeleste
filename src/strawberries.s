initialize_strawberries:
    lda #0
    sta strawberry_anim_frame
    sta strawberry_anim_timer
    sta strawberry_y_direction
    sta strawberry_y_offset

    ldx #0

    @loop:
        cpx #STRAWBERRY_COUNT
        beq @done

        lda #0
        sta strawberry_collected, x

        inx

        jmp @loop

    @done:
        rts

check_strawberry_collision:
    ;expects player aabb to be loaded to collision_a address

    ldx #0 ; byte offset
    ldy #0 ; strawberry index

    @loop:
        cpy #STRAWBERRY_COUNT
        beq @done

        ;is strawberry on current level?
        lda strawberry_data + 3, x
        cmp current_level
        bne @next

        ;is already collected?
        lda strawberry_collected, y
        bne @next

        jsr load_strawberry_aabb

        jsr check_aabb_collision

        beq @next ; if 0 -> next strawberry

        lda #1
        sta strawberry_collected, y
        jsr strawberry_sfx
        jsr add_score
        jsr score_to_digits
        lda #1
        sta score_redraw_check
    @next:
        iny

        tya 
        asl
        asl
        tax

        jmp @loop
    @done:
        rts


update_strawberries:
    jsr update_strawberry_animation

    inc strawberry_movement_timer

    lda strawberry_movement_timer
    cmp #STRAWBERRY_MOVEMENT_INTERVAL
    bcc @done    

    lda #0
    sta strawberry_movement_timer

    jsr update_strawberries_y_offset

@done:
    rts


update_strawberry_animation:
    inc strawberry_anim_timer

    lda strawberry_anim_timer
    cmp #STRAWBERRY_ANIM_DURATION
    bcc @done

    lda #0
    sta strawberry_anim_timer

    inc strawberry_anim_frame

    lda strawberry_anim_frame
    cmp #STRAWBERRY_FRAME_COUNT
    bcc @done

    lda #0
    sta strawberry_anim_frame

    @done:
        rts


update_strawberries_y_offset:
    lda strawberry_y_direction
    beq @up 

    @down:
        inc strawberry_y_offset

        lda strawberry_y_offset
        cmp #STRAWBERRY_MAX_Y_OFFSET
        bne @done

        lda #0
        sta strawberry_y_direction
        jmp @done

    @up:
        dec strawberry_y_offset

        lda strawberry_y_offset
        cmp #STRAWBERRY_MIN_Y_OFFSET
        bne @done

        lda #1
        sta strawberry_y_direction

    @done:
        rts



draw_strawberries:
    lda #OAM_STRAWBERRY_POSITION
    sta next_drawn_strawberry_oam_addr

    ldy #OAM_STRAWBERRY_POSITION
    lda #$ff

    @hide:
        sta OAM_BUFFER_RAM, y

        iny
        iny
        iny
        iny

        cpy #(OAM_STRAWBERRY_POSITION + STRAWBERRY_MAX_VISIBLE * 16)
        bne @hide


    ldx #0 ;bytes
    ldy #0 ;index


    @loop:
        cpy #STRAWBERRY_COUNT
        beq @done

        ;are on the same level
        lda strawberry_data + 3, x
        cmp current_level
        bne @next

        lda strawberry_collected, y
        bne @next

        jsr draw_single_strawberry

        @next:
            iny

            tya 
            asl
            asl
            tax

            jmp @loop
    @done:
        rts

;x register = byte offset
;y register = index offset
draw_single_strawberry:
    lda ppuctrl_copy
    and #%00000001
    sta camera_x_high

    lda next_drawn_strawberry_oam_addr
    cmp #(OAM_STRAWBERRY_POSITION + STRAWBERRY_MAX_VISIBLE * 16)
    bcs @done

    ;screen x = world x - scroll x
    sec
    ;low x
    lda strawberry_data, x

    sbc scroll + SCROLL_X_COPY
    sta strawberry_screen_x

    ;high x
    lda strawberry_data + 1, x
    sbc camera_x_high

    bne @done ;high byte must be zero to be on a screen

    lda strawberry_screen_x
    cmp #241 ;require 16px to fit horizontally
    bcs @done

    ;y
    lda strawberry_data + 2, x
    cmp #225 ;require strawberry to be fully visible vertically - useless actually

    bcs @done

    jsr write_strawberry_oam

    @done:
        rts



write_strawberry_oam:
;super annoying
    ;preserving index
    tya
    pha

    ldy next_drawn_strawberry_oam_addr


    ;y positions
    lda strawberry_data + 2, x
    clc
    adc strawberry_y_offset

    sec
    sbc #1 ;sprites are rendered on next scanline


    sta OAM_BUFFER_RAM, y
    sta OAM_BUFFER_RAM + 4, y

    clc
    adc #8

    sta OAM_BUFFER_RAM + 8, y
    sta OAM_BUFFER_RAM + 12, y

    lda strawberry_screen_x

    sta OAM_BUFFER_RAM + 3, y
    sta OAM_BUFFER_RAM + 11, y

    clc
    adc #8

    sta OAM_BUFFER_RAM + 7, y
    sta OAM_BUFFER_RAM + 15, y


    lda strawberry_anim_frame
    asl
    asl ; * 4
    tax 

    lda strawberry_animation_frames, x
    sta OAM_BUFFER_RAM + 1, y

    lda strawberry_animation_frames + 1, x
    sta OAM_BUFFER_RAM + 5, y

    lda strawberry_animation_frames + 2, x
    sta OAM_BUFFER_RAM + 9, y

    lda strawberry_animation_frames + 3, x
    sta OAM_BUFFER_RAM + 13, y

    lda #STRAWBERRY_OAM_ATTRIBUTE

    sta OAM_BUFFER_RAM + 2, y
    sta OAM_BUFFER_RAM + 6, y
    sta OAM_BUFFER_RAM + 10, y
    sta OAM_BUFFER_RAM + 14, y

    tya
    clc
    adc #16
    sta next_drawn_strawberry_oam_addr

    pla
    tay

    rts
