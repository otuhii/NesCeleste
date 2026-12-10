add_score: ; adds a 1000 to the score
    clc

    lda score
    adc #$E8
    sta score

    lda score+1
    adc #$03
    sta score+1

    lda score+2
    adc #$00
    sta score+2

    rts

score_to_digits:

    ; Copy score into score_temp
    lda score
    sta score_temp

    lda score+1
    sta score_temp+1

    lda score+2
    sta score_temp+2

    ldy #0 ; subtraction counter

@digit0: ; compare to 100000
    lda score_temp+2
    cmp #$01
    bcc @digit0_done
    bne @digit0_sub

    lda score_temp+1
    cmp #$86
    bcc @digit0_done
    bne @digit0_sub

    lda score_temp
    cmp #$A0
    bcc @digit0_done

@digit0_sub: ; subtract 100000 from score
    sec
    lda score_temp
    sbc #$A0
    sta score_temp

    lda score_temp+1
    sbc #$86
    sta score_temp+1

    lda score_temp+2
    sbc #$01
    sta score_temp+2

    iny ; count how many times subtracted
    jmp @digit0

@digit0_done:
    sty score_digits

    ldy #0 ; subtraction counter reset

@digit1: ; compare to 10000
    lda score_temp+2
    bne @digit1_sub

    lda score_temp+1
    cmp #$27
    bcc @digit1_done
    bne @digit1_sub

    lda score_temp
    cmp #$10
    bcc @digit1_done

@digit1_sub: ; subtract 10000 from score
    sec
    lda score_temp
    sbc #$10
    sta score_temp

    lda score_temp+1
    sbc #$27
    sta score_temp+1

    lda score_temp+2
    sbc #$00
    sta score_temp+2

    iny
    jmp @digit1

@digit1_done:
    sty score_digits+1

    ldy #0

@digit2: ; compare to 1000
    lda score_temp+2
    bne @digit2_sub

    lda score_temp+1
    cmp #$03
    bcc @digit2_done
    bne @digit2_sub

    lda score_temp
    cmp #$E8
    bcc @digit2_done

@digit2_sub: ; subtract 1000 from score
    sec
    lda score_temp
    sbc #$E8
    sta score_temp

    lda score_temp+1
    sbc #$03
    sta score_temp+1

    lda score_temp+2
    sbc #$00
    sta score_temp+2

    iny
    jmp @digit2

@digit2_done:
    sty score_digits+2

    ldy #0

@digit3: ; compare to 100
    lda score_temp+1
    bne @digit3_sub

    lda score_temp
    cmp #$64
    bcc @digit3_done

@digit3_sub: ; subtract 100 from score
    sec
    lda score_temp
    sbc #$64
    sta score_temp

    lda score_temp+1
    sbc #$00
    sta score_temp+1

    lda score_temp+2
    sbc #$00
    sta score_temp+2

    iny
    jmp @digit3

@digit3_done:
    sty score_digits+3

    ldy #0

@digit4: ; compare to 10
    lda score_temp+2
    bne @digit4_sub

    lda score_temp+1
    bne @digit4_sub

    lda score_temp
    cmp #$0A
    bcc @digit4_done

@digit4_sub: ; subtract 10 from score
    sec
    lda score_temp
    sbc #$0A
    sta score_temp

    lda score_temp+1
    sbc #$00
    sta score_temp+1

    lda score_temp+2
    sbc #$00
    sta score_temp+2

    iny
    jmp @digit4

@digit4_done:
    sty score_digits+4

    lda score_temp
    sta score_digits+5 ; store the last digit

    rts

draw_score_sprites:
    ldx #OAM_SCORE_START
    ldy #0

    lda #SCORE_X_POS
    sta text_x
    lda #SCORE_Y_POS
    sta text_y

    lda current_level
    cmp #4
    bne @loop
    lda #144
    sta text_x
    lda #152
    sta text_y

    @loop:
        ; y position
        lda #SCORE_Y_POS
        sta OAM_BUFFER_RAM, x
        inx

        ; get digit and convert it to its tile ID
        lda score_digits, y
        clc
        adc #$A0
        sta OAM_BUFFER_RAM, x
        inx

       ; sprite attributes
        lda #%00000011
        sta OAM_BUFFER_RAM, x
        inx

        ; x position
        lda text_x
        sta OAM_BUFFER_RAM, x
        inx

        ; move to next digit
        lda text_x
        clc
        adc #5
        sta text_x

        iny
        cpy #6
        bne @loop

    rts