initialize_shards:
    ;resetting all the needed variables
    lda #0
    sta shards_anim_timer
    sta shards_anim_frame

    ldx #0

    @loop:
        cpx #SHARDS_COUNT
        beq @done

        lda #0
        sta shards_collected, x

        inx
        jmp @loop
    @done:
        rts


check_shard_collision:
    ;expects player aabb to be loaded to collision_a address

    ldx #0 ;byte offset
    ldy #0 ; index 

    @loop:
        cpy #SHARDS_COUNT
        bcs @done ;if >= SHARDS_COUNT

        ;is shard_data on current level?
        lda shard_data + 3, x
        cmp current_level
        bne @next

        ;is already collected?
        lda shards_collected, y
        bne @next

        jsr load_shard_aabb ;collision_b contains the shard aabb
        
        jsr check_aabb_collision;checks the collision between player and shard

        beq @next 

        lda #1
        sta shards_collected, y

        ;restoring dash
        lda physics_flags
        ora #%00000010 ;dash ready flag
        sta physics_flags

        tya
        pha
        asl
        tay

        lda #>SHARD_RENEWAL_DURATION
        sta shards_renewal_timer, y
        lda #<SHARD_RENEWAL_DURATION
        sta shards_renewal_timer + 1, y


        ;shard_sfx is not safe for y, introduced very interesting bug
        ;in the future need to think about calling conventions more because it is really unsafe
        jsr shard_sfx

        pla
        tay
    @next:
        iny 

        tya;y is main counter and we correct correct x depending on it
        asl
        asl;one strawberry is 4 bytes thus we need to 4 * index or two timer shift left
        tax

        jmp @loop

    @done:
        rts


update_reset_shard_timer:

    ldy #0 ;index
    ldx #0 ;byte 

    @loop:
        cpy #SHARDS_COUNT
        beq @done

        ;if shard is collected, dont do anything
        lda shards_collected, y
        beq @next

        jsr update_shard_timer 

        ;i am using 16 bit integer for timer thus i need to check both bytes(low and high)
        ;high OR low would result in zero if timer is 0 in general
        ;if timer is zero
        lda shards_renewal_timer, x
        ora shards_renewal_timer+1, x
        bne @next


        lda #0 ;updating shard availability
        sta shards_collected, y

    @next:
        iny
        tya
        asl ;2 byte offset needed for the timers
        tax
        jmp @loop

    @done:
        rts



;y stores index offset value
;x stores byte offset value 
;update 16bit integer timer
update_shard_timer:
    ;if timer is 0, just return
    lda shards_renewal_timer, x
    ora shards_renewal_timer+1, x ;so basically high or low == 0 then value is 0
    beq @done

    ;otherwise we check if low byte is 0
    ;if it is not zero we just decrement
    ;if it is zero we need to borrow from high byte
    lda shards_renewal_timer+1, x
    bne @dec_low

    dec shards_renewal_timer, x;borrowing from the high byte and then low wraps

    @dec_low:
        dec shards_renewal_timer+1, x

    @done:
        rts





update_shard_animation:
    inc shards_anim_timer

    lda shards_anim_timer
    cmp #SHARDS_ANIM_DURATION
    bcc @done;if timer < duration

    lda #0;if timer >= duration we reset the timer
    sta shards_anim_timer

    inc shards_anim_frame

    lda shards_anim_frame
    cmp #SHARDS_FRAME_COUNT
    bcc @done;if frame < max frame count

    lda #0; if frame >= max frame count we reset the frame index
    sta shards_anim_frame

    @done:
        rts



draw_shards:
    lda #OAM_SHARD_POSITION
    ;it is boundary where we put our next shard, 
    ;as long as we didn't reach the end of oam for the shards, we update it with +16 bytes
    ;i am doing this in this way so i am reusing place in oam for different shards
    sta next_draw_shard_oam_addr

    ldy #OAM_SHARD_POSITION
    lda #$ff

    @hide:;hide previous shards
        sta OAM_BUFFER_RAM, y
        
        iny 
        iny
        iny
        iny;accessing y pos for each tile of the shards

        cpy #(OAM_SHARD_POSITION + 16 * SHARDS_MAX_VISIBLE)
        ;one shard takes up 4 sprites and 1 sprites takes up 4 bytes thus 16 * SHARDS_MAX_VISIBLE our max boundary 
        bne @hide


    ldx #0 ;byte offset
    ldy #0 ;index

    @loop:
        cpy #SHARDS_COUNT
        beq @done

        ;are on the same level?
        lda shard_data + 3, x
        cmp current_level
        bne @next

        jsr draw_single_shard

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
draw_single_shard:
    lda ppuctrl_copy
    and #%00000001
    sta camera_x_high;checking in which nametables currently we are

    lda next_draw_shard_oam_addr
    cmp #(OAM_SHARD_POSITION + 16 * SHARDS_MAX_VISIBLE)
    bcs @done;if addr >= oam shard boundary

    ;screen x = world x - scroll x
    sec
    ;low x
    lda shard_data, x
    sbc scroll + SCROLL_X_COPY
    sta shard_screen_x; storing correct screen space x so we can use it later
                        ;no need to do this for y because y does not need correction 

    lda shard_data+1, x
    sbc camera_x_high
    bne @done;high byte must be zero to be on a screen


    lda shard_screen_x
    cmp #241 ;require 16px to fit horizontally because otherwise
               ; it would wrap and would be partially visible on the other side of the screen
    bcs @done

    lda shards_collected, y
    sta is_current_shard_collected

    jsr write_shard_oam

    @done:
        rts



write_shard_oam:
    tya
    pha
    ldy next_draw_shard_oam_addr


    ;y positions
    lda shard_data + 2, x
    sec
    sbc #1 ;sprites are rendered on next scanline


    sta OAM_BUFFER_RAM, y
    sta OAM_BUFFER_RAM + 4, y

    clc
    adc #8

    sta OAM_BUFFER_RAM + 8, y
    sta OAM_BUFFER_RAM + 12, y

    lda shard_screen_x;screen space x

    sta OAM_BUFFER_RAM + 3, y
    sta OAM_BUFFER_RAM + 11, y

    clc
    adc #8

    sta OAM_BUFFER_RAM + 7, y
    sta OAM_BUFFER_RAM + 15, y


    lda shards_anim_frame
    asl
    asl ; * 4
    tax 

    lda is_current_shard_collected
    beq @not_collected

    lda #SHARD_EMPTY_TL
    sta OAM_BUFFER_RAM + 1, y
    lda #SHARD_EMPTY_TR
    sta OAM_BUFFER_RAM + 5, y
    lda #SHARD_EMPTY_BL
    sta OAM_BUFFER_RAM + 9, y
    lda #SHARD_EMPTY_BR
    sta OAM_BUFFER_RAM + 13, y
    jmp @oam

    @not_collected:
        lda shard_animation_frames, x
        sta OAM_BUFFER_RAM + 1, y

        lda shard_animation_frames + 1, x
        sta OAM_BUFFER_RAM + 5, y

        lda shard_animation_frames + 2, x
        sta OAM_BUFFER_RAM + 9, y

        lda shard_animation_frames + 3, x
        sta OAM_BUFFER_RAM + 13, y


    @oam:
        lda #SHARD_OAM_ATTRIBUTE

        sta OAM_BUFFER_RAM + 2, y
        sta OAM_BUFFER_RAM + 6, y
        sta OAM_BUFFER_RAM + 10, y
        sta OAM_BUFFER_RAM + 14, y

    tya
    clc
    adc #16
    sta next_draw_shard_oam_addr

    pla
    tay

    rts

