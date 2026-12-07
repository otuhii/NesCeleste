update_scroll:
    lda player + PLAYER_LOW_X ; get player pos within nametable
    sec 
    sbc scroll + SCROLL_X_COPY ; - camera.x pos
    cmp #SCROLL_THRESHOLD ; checks if the treshold is hit, if it is, scroll
    beq @end ; if its equal, the player is standing on the threshold, so no scroll, else scroll
        bmi @skip_scroll_right ; if the cmp resul is negative, skip scroll right and go to scroll left, else scroll right
            lda scroll + SCROLL_X_COPY ; loads the camera_x pos
            cmp #255 ; checks if it is touching the last pixel of nametable 1
            beq:+ ; if it is touching, don't scroll
                inc scroll + SCROLL_X_COPY ; else scroll, by inc the camera_x pos
            :
            jmp @end ; skips scroll left goes to the end
        @skip_scroll_right:
        lda scroll + SCROLL_X_COPY ; loads camera x pos
        beq @end ; checks if camera_x in pos 0, if it is, camera does not scroll
            dec scroll + SCROLL_X_COPY ;scroll left
    @end:
        rts 


write_scroll:
    lda $2002 ; resets the ppuscroll latch to 0 so that the x value is written to x
    lda scroll + SCROLL_X_COPY
    sta PPUSCROLL ;stores x and y into ppuscroll and copies it
    lda scroll + SCROLL_Y_COPY
    sta PPUSCROLL 
    rts