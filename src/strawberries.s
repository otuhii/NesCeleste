initialize_strawberries:
    ;resetting all the needed variables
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

        jsr load_strawberry_aabb ;collision_b contains the strawberry aabb

        jsr check_aabb_collision ;checks the collision between player and strawberry

        beq @next ; if 0 -> next strawberry

        lda #1
        sta strawberry_collected, y
        
        tya
        pha ;preserving y because there is chance that strawberry sfx also not preserving y

        jsr strawberry_sfx

        jsr add_score
        jsr score_to_digits

        lda #1
        sta score_redraw_check

        pla
        tay
    @next:
        iny

        tya ;y is main counter and we correct correct x depending on it
        asl
        asl ;one strawberry is 4 bytes thus we need to 4 * index or two timer shift left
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
    bcc @done ;if timer < duration

    lda #0 ;if timer >= duration we reset the timer
    sta strawberry_anim_timer

    inc strawberry_anim_frame

    lda strawberry_anim_frame
    cmp #STRAWBERRY_FRAME_COUNT
    bcc @done;if frame < max frame count

    lda #0; if frame >= max frame count we reset the frame index
    sta strawberry_anim_frame

    @done:
        rts


update_strawberries_y_offset:
;if strawberry_y_direction is 0 we move up 
;if strawberry_y_direction is 1 we move down
;subroutine works in a way that it increment or decrements the offset depending which direction we have now
;and we reach limit in any of the sides we just flip the direction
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
    ;it is boundary where we put our next strawberry, 
    ;as long as we didn't reach the end of oam for the strawberries, we update it with +16 bytes
    ;i am doing this in this way so i am reusing place in oam for different strawberries
    sta next_drawn_strawberry_oam_addr

    ldy #OAM_STRAWBERRY_POSITION
    lda #$ff

    @hide: ;hide previous strawberries
        sta OAM_BUFFER_RAM, y

        iny
        iny
        iny
        iny;accessing y pos for each tile of the strawberry

        cpy #(OAM_STRAWBERRY_POSITION + STRAWBERRY_MAX_VISIBLE * 16)
        ;one strawberry takes up 4 sprites and 1 sprites takes up 4 bytes thus 16 * STRAWBERRY_MAX_VISIBLE our max boundary 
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
    sta camera_x_high;checking in which nametables currently we are


    lda next_drawn_strawberry_oam_addr
    cmp #(OAM_STRAWBERRY_POSITION + STRAWBERRY_MAX_VISIBLE * 16)
    bcs @done ;if addr >= oam strawberry boundary

    ;screen x = world x - scroll x
    sec
    ;low x
    lda strawberry_data, x

    sbc scroll + SCROLL_X_COPY
    sta strawberry_screen_x ; storing correct screen space x so we can use it later
                            ;no need to do this for y because y does not need correction 

    ;high x
    lda strawberry_data + 1, x
    sbc camera_x_high

    bne @done ;high byte must be zero to be on a screen

    lda strawberry_screen_x
    cmp #241 ;require 16px to fit horizontally because otherwise
               ; it would wrap and would be partially visible on the other side of the screen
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

    lda strawberry_screen_x ; screen space x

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
