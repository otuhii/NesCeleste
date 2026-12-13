;evert snow particles has different initial x defined in the rom data
; which then in this routine transwer into zero page position addresses snow_particle_x and snow_particle_y
initialize_snow:
    lda #0
    sta snow_frame

    ldx #$0

    @loop:
        lda snow_particle_initial_x, x
        sta snow_particle_x, x

        lda snow_particle_initial_y, x
        sta snow_particle_y, x

        inx
        cpx #SNOW_PARTICLE_COUNT
        bne @loop

    rts




;every snow particles has its type defined in rom too, 
;so it is drawn and updated in a different way
draw_snow:
    ldx #0; stores index 0; SNOW_PARTCIELS_COUNT to the particle
    @loop:
        txa
        asl
        asl
        tay ;y stores byte offset in the oam

        lda snow_particle_y, x
        sec
        sbc scroll + SCROLL_Y_COPY ; when viewport scrolls we would see that snow would stay on one place
                                    ;subtracting viewport we counter that snow particles are moving with the viewport
        sta OAM_BUFFER_RAM + OAM_SNOW_PARTICLES_START + 0, y

        lda snow_particle_types, x
        cmp #SNOW_TYPE_BIG
        beq :+
            lda #SMALL_SNOW_TILE
            jmp @store
        :
        lda #BIG_SNOW_TILE
        
        @store:
            sta OAM_BUFFER_RAM + OAM_SNOW_PARTICLES_START+1, y

        lda #%00000011
        sta OAM_BUFFER_RAM + OAM_SNOW_PARTICLES_START + 2, y

        lda snow_particle_x, x
        sec
        sbc scroll + SCROLL_X_COPY
        sta OAM_BUFFER_RAM + OAM_SNOW_PARTICLES_START + 3, y

        inx
        cpx #SNOW_PARTICLE_COUNT
        bne @loop

    @done:
        rts



update_snow:
    ldx #0

    @loop:
        lda snow_particle_types, x
        cmp #SNOW_TYPE_BIG
        beq @big

    @small:
        lda snow_particle_x, x
        sec
        sbc #SNOW_SMALL_PARTICLE_VELOCITY_X
        sta snow_particle_x, x
        jmp @general
    @big:
        lda snow_particle_x, x
        sec
        sbc #SNOW_BIG_PARTICLE_VELOCITY_X
        sta snow_particle_x, x

    @general:
        lda snow_frame
        lsr
        lsr
        lsr ;once every 8 frames 

        clc
        adc snow_particle_phase, x ; doing this so every particles moves kinda asynchronous
        and #%00001111; keep it inside 0;15, if bigger it wraps to 0

        tay
        lda snow_particle_initial_y, x
        clc
        adc snow_wave_y, y
        sta snow_particle_y, x
    @next:
        inx
        cpx #SNOW_PARTICLE_COUNT
        bne @loop

    @done:
        inc snow_frame
        rts




;just as usual every hide routine, iterate over all sprites and change y pos to ff
hide_snow:
    ldy #$0
    @loop:
        lda #$ff
        sta OAM_BUFFER_RAM + OAM_SNOW_PARTICLES_START, y

        tya
        clc
        adc #4
        tay

        cpy #(4*SNOW_PARTICLE_COUNT)
        bne @loop
    
    rts