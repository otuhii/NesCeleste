intiialize_shards:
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
        beq @done

        lda shard_data + 3, x
        cmp current_level
        bne @next

        lda shards_collected, y
        bne @next

        jsr load_shard_aabb
        
        jsr check_aabb_collision

        beq @next 

        lda #1
        sta shards_collected, y

        lda physics_flags
        ora #%00000010 ;dash ready flag
        sta physics_flags


        tya 
        pha ;preserve y
        asl
        tay

        lda #>SHARD_RENEWAL_DURATION
        sta shards_renewal_timer, y
        lda #<SHARD_RENEWAL_DURATION
        sta shards_renewal_timer + 1, y

        pla
        tay

        jsr shard_sfx

    @next:
        iny 
        tya
        asl
        asl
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

        lda shards_collected, y
        beq @next

        jsr update_shard_timer 

        ;if timer is zero
        lda shards_renewal_timer, x
        ora shards_renewal_timer+1, x
        bne @next


        lda #0 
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
update_shard_timer:
    lda shards_renewal_timer, x
    ora shards_renewal_timer+1, x ;so basically high or low == 0 then value is 0
    beq @done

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
    bcc @done

    lda #0
    sta shards_anim_timer

    inc shards_anim_frame

    lda shards_anim_frame
    cmp #SHARDS_FRAME_COUNT
    bcc @done

    lda #0
    sta shards_anim_frame

    @done:
        rts



draw_shards:
    lda #OAM_SHARD_POSITION
    sta next_draw_shard_oam_addr

    ldy #OAM_SHARD_POSITION
    lda #$ff

    @hide:
        sta OAM_BUFFER_RAM, y
        
        iny 
        iny
        iny
        iny

        cpy #(OAM_SHARD_POSITION + 16 * SHARDS_MAX_VISIBLE)
        bne @hide


    ldx #0 ;byte offset
    ldy #0 ;index

    @loop:
        cpy #SHARDS_COUNT
        beq @done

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
    sta camera_x_high

    lda next_draw_shard_oam_addr
    cmp #(OAM_SHARD_POSITION + 16 * SHARDS_MAX_VISIBLE)
    bcs @done

    ;screen x = world x - scroll x
    sec
    ;low x
    lda shard_data, x
    sbc scroll + SCROLL_X_COPY

    sta shard_screen_x

    lda shard_data+1, x
    sbc camera_x_high
    bne @done


    lda shard_screen_x
    cmp #241 ;require 16px to fit horizontally
    bcs @done

    ;y
    lda shard_data + 2, x
    cmp #225 ;require shard to be fully visible vertically - useless actually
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

    lda shard_screen_x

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

