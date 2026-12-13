update_scroll: ; very cool new version of scroller 
    lda player + PLAYER_HIGH_X ; takes the high byte of x pos to determine if the player is in nametable 1 or 2
    bne:+ ; if not equal skip this part(basically if high byte aint 0, skip)
        lda player + PLAYER_LOW_X ; load the position of player within the nametable
        cmp #SCROLL_THRESHOLD ; compare with the set threshold (128) (distance between player and threshold)
        bcc @at_complete_left ; if carry clear, that means a < m, player_x < therhsold, so the camera is set to #0
        sec 
        sbc #SCROLL_THRESHOLD  ; player_x - scroll_threshold = camera.x
        sta scroll + SCROLL_X_COPY ; store the new camera position
        jmp @end
    : ; if the high byte is not 0, then the player is in nametable 2
        lda player + PLAYER_LOW_X ; load the players location within nametable 2
        cmp #SCROLL_THRESHOLD ; compare with threshold(128)
        bcs @at_complete_right ; if carry set, then that means that the player is at most 128, pixels away from right side, 128*2 gives 256. Which means the camera must stop moving so that it does not get out of bounds
        clc 
        adc #255 ; add 255 to distance because this is the 2 nametable, so everything is 255 pixels offseted to the right
        sec 
        sbc #SCROLL_THRESHOLD ; player_x + 255 - threshold = camera_x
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

    ;screen shake overflows and underflows so we need 
    ;to clamp the values for scroll after we add shake offsets
    ;horizontall scroll
    lda current_x_offset ; load the offset for x
    bmi @negative_x_shake ; check if the offset is negative, if so , branch to negative shake
    clc
    adc scroll + SCROLL_X_COPY ; add the offset to the current camera_x
    bcc @write_x ;if didn't overflow and the carry is clear go straight to write

    lda #255 ;if the carry is set which means that the camera_x overflower, we just clamp it to 255
    jmp @write_x
    
    @negative_x_shake: ; if the x offset is negative, basically highest bit is 1
        clc
        adc scroll + SCROLL_X_COPY ; add to the current camera_x position
        bcs @write_x ;if the camera_x did not overflow, that means that the camera_x is 0 or close to 0

        lda #0 ; if 0 or close to 0, just clamp to 0

    @write_x:
        sta PPUSCROLL ; store into ppuscroll
        
    lda current_y_offset ; loads the y_offset
    bmi @negative_y ; checks if negative, highetsst bit = 1

    clc
    adc scroll + SCROLL_Y_COPY ; adds to camera_y pos
    bcs @clamp_y_max ;addition overflowed past 255 thus we can't just check if it is smaller than 240

    cmp #240 ;check if overflow, y is in range 0;239 thus check against 240
    bcc @write_y ; if the y pos + offset is less than 240 then branch

    @clamp_y_max: ; if camera_y + offset >=240, clamp to 239
        lda #239 
        jmp @write_y

    @negative_y: ; if negative
        clc
        adc scroll + SCROLL_Y_COPY ; add to camera_x
        bcs @write_y ; if it didnt overflow, that means y 0 or close so just clamp to 0

        lda #0 ;clamp to 0 if did


    @write_y:  
        sta PPUSCROLL ; write to ppu scroll

    rts