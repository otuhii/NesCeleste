update_scroll: ; very cool new version of scroller 
    lda player + PLAYER_HIGH_X ; takes the high byte of x pos to determine if the player is in nametable 1 or 2
    bne:+ ; if not equal skip this part(basically if high byte aint 0, skip)
        lda player + PLAYER_LOW_X ; load the position of player within the nametable
        cmp #SCROLL_THRESHOLD ; compare with the set threshold (128) (distance between player and threshold)
        bcc @at_complete_left ; if carry clear, that means a < m, player_x < therhsold, so the camera is set to #0
        sec 
        sbc #SCROLL_THRESHOLD  ; the distance between player and threshold - the thershold.x gives the camera .x coordinate
        sta scroll + SCROLL_X_COPY ; store the new camera position (it is positive, because of the bcc check erlier)
        jmp @end
    : ; if the high byte is not 0, then the player is in nametable 2
        lda player + PLAYER_LOW_X ; load the players location within nametable 2
        cmp #SCROLL_THRESHOLD ; compare with threshold(128)
        bcs @at_complete_right ; if carry set, then that means that the player is at most 128, pixels away from right side, 128*2 gives 256. Which means the camera must stop moving so that it does not get out of bounds
        clc 
        adc #255 ; add 255 to distance because this is the 2 nametable, so everything is 255 pixels offseted to the right
        sec 
        sbc #SCROLL_THRESHOLD ; take the distance between player and threshold and subtract with the threshold.x to get the camera.x pos
        sta scroll + SCROLL_X_COPY ; store the camera position
        jmp @end


    @at_complete_left:
        lda #0
        sta scroll + SCROLL_X_COPY ; sets camera position to 0 which is all the way to the left
        jmp @end

    @at_complete_right:
        lda #255
        sta scroll + SCROLL_X_COPY ; sets the camera position to 255 which is all the way to the right
        jmp @end

    @end:
    rts 

write_scroll:
    lda $2002 ; resets the ppuscroll latch to 0 so that the x value is written to x
    lda scroll + SCROLL_X_COPY
    sta PPUSCROLL ;stores x and y into ppuscroll and copies it
    lda scroll + SCROLL_Y_COPY
    sta PPUSCROLL 
    rts