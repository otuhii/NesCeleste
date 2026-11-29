
; input - collision_world_x_low and collision_world_x_high
; output - register A - tile index (world 0; 63)
world_x_to_tile_x:
    lda collision_world_x_high
    lsr ;bit 0 will be in carry which tells us that player is in second nametable

    lda collision_world_x_low
    ror ;same as the lsr but this step also puts carry(thus bit 0 from high byte) to the left side of our byte
    lsr
    lsr ;regular /8 completion

    rts


;input a - world y position
;output a - tile y index(0; 29)
world_y_to_tile_y:
    lsr
    lsr
    lsr;three shifts divide by 8 thus we get current index in range 0 29
    rts


tile_x_to_world_x:
    lda collision_tile_x
    and #%00011111 ; not taking into account 'high' bit, just local 0 31
    asl
    asl
    asl ;converting x which is in 0 63 range to normal pixel values

    sta collision_world_x_low

    lda collision_tile_x
    lsr
    lsr
    lsr
    lsr
    lsr ;moving 5th bit into first one so we can just store it into the high byte of position

    sta collision_world_x_high

    rts


;input a - tile y position
;output a - world y psotiion[0,255]
tile_y_to_world_y:
    asl
    asl
    asl

    rts




;writes tile type into a based on x and y register
get_collision_tile_type:
;one byte contains 4 tiles
;one row contains 32 tiles
;one row in collision table occupies 8 bytes
;thus offset with y is y * 8(which will be change to just 3 shifts to left of y value)
;and to get x offset we need to x/4 because when index is 0-3 it will be 0 and so on and it fits our representation in bytes
                                                        ;that first byte is 0-3
    tya 
    pha  ;preserve original tile y
    asl
    asl
    asl
    sta collision_byte_index; y * 8

    txa ; x / 4
    and #%00011111
    lsr
    lsr

    clc
    adc collision_byte_index
    tay ; we store our y * 8 + int(x / 4) in y register


    txa 
    and #%00100000
    bne @table2

    @table1:
        lda collision_table_0, y ; adding our y * 8 + int(x/4) offset to our table so we get byte that includes our desired tile
        jmp @accessing
    
    @table2:
        lda collision_table_1, y
    
    @accessing:
        sta collision_packed_byte ;byte contains values for 4 tiles
    
    ;;;;;;;;;;;;;;;
    ;;;;decoding;;;
    ;;;;;;;;;;;;;;;

    ;;;;;determining tile position within the byte using % division
    ;      tile%4 == tile & 3 
    ; https://stackoverflow.com/questions/7876351/why-is-x-3-identical-to-x-mod-4?utm_source=chatgpt.com

    txa ;x contains x position to the thing
    and #%00000011 ;tileX % 4 - gives us local position in that bit with remainder
    tay

    lda collision_packed_byte

    cpy #0
    beq @tile0

    cpy #1
    beq @tile1

    cpy #2
    beq @tile2

    jmp @tile3

    ;our shifts accumulate based on where our values is
    ;for 0 6 shifs, for 1 we skip 2 shifts so we shift 4 times and so on
    @tile0:
        lsr
        lsr
    @tile1:
        lsr
        lsr
    @tile2:
        lsr
        lsr
    @tile3:
        and #%00000011

        sta collision_tile_type

        pla
        tay ;restoring origin y so counter is saved and valid

        lda collision_tile_type
    
    rts
