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
    jsr load_player_aabb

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

    @next:
        iny 
        tya
        asl
        asl
        tax
        jmp @loop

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

        lda shards_collected, y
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

    lda shard_animation_frames, x
    sta OAM_BUFFER_RAM + 1, y

    lda shard_animation_frames + 1, x
    sta OAM_BUFFER_RAM + 5, y

    lda shard_animation_frames + 2, x
    sta OAM_BUFFER_RAM + 9, y

    lda shard_animation_frames + 3, x
    sta OAM_BUFFER_RAM + 13, y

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

