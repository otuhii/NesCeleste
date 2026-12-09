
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
;one byte contains 2 tiles
;one row contains 32 tiles
;one row in collision table occupies 16 bytes
;thus offset with y is y * 16
;and to get x offset we need to x/2 because when index is 0-1 it will be 0 and so on and it fits our representation in bytes
                                                        ;that first byte is 0-1
    tya 
    pha  ;preserve original tile y

    asl
    asl
    asl
    asl ;if our row index is bigger than 15, we would trigger carry bit which means that we need to sample next page of collision table
        ;so we are storing it so later we will use it to determine which page
        ;example index y = 20, multiplying by 16 would give us 320
        ; after shifts we would get 64 in accumulator and carry = 1 thus it means we can sample like this: carry * 256 + accumulator + x value

    php ; saving our carry value
    sta collision_byte_index; y * 16


    txa 
    and #%00011111 ;local tile x (0 31)
    lsr; x / 2 - two tiles per byte

    clc
    adc collision_byte_index
    tay ; we store our y * 16 + int(x / 2) in y register
    plp
    bcs @second_page

    @first_page:
        txa 
        and #%00100000
        bne @first_table1 

        lda current_level
        bne:+
            lda level_collision_info_0_table_0, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #1
        bne:+
            lda level_collision_info_1_table_0, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #2
        bne :+
            lda level_collision_info_2_table_0, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #3
        bne :+
            lda level_collision_info_3_table_0, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        
        @first_table1:
            lda current_level 
            bne:+
                lda level_collision_info_0_table_1, y
                jmp @decode
            :
            cmp #1
            bne:+
                lda level_collision_info_1_table_1, y
                jmp @decode
            :
            cmp #2
            bne :+
                lda level_collision_info_2_table_1, y
                jmp @decode
            :
            cmp #3
            bne :+
                lda level_collision_info_3_table_1, y
                jmp @decode
            :
            

    @second_page:
        txa 
        and #%00100000
        bne @second_table1

        lda current_level
        bne:+ ;lvl 1 collision nametable 2
            lda level_collision_info_0_table_0+256, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #1
        bne:+ ; lvl 2 collision nametable 2
            lda level_collision_info_1_table_0+256, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #2
        bne :+ ; lvl 3 collision nametable 2
            lda level_collision_info_2_table_0+256, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        cmp #3
        bne :+ ; lvl 3 collision nametable 2
            lda level_collision_info_3_table_0+256, y ; adding our y * 16 + int(x/2) offset to our table so we get byte that includes our desired tile
            jmp @decode
        :
        
        @second_table1:
            lda current_level 
            bne:+
                lda level_collision_info_0_table_1+256, y
                jmp @decode
            :
            cmp #1
            bne:+
                lda level_collision_info_1_table_1+256, y
                jmp @decode
            :
            cmp #2
            bne :+
                lda level_collision_info_2_table_1+256, y
                jmp @decode
            :
            cmp #3
            bne :+
                lda level_collision_info_3_table_1+256, y
                jmp @decode
            :
        
    @decode:
        sta collision_packed_byte ;byte contains values for 2 tiles

        ;;;;;;;;;;;;;;;
        ;;;;decoding;;;
        ;;;;;;;;;;;;;;;

        ;;;;;determining tile position within the byte using % division
        ;      tile%2 == tile & 1
        ; https://stackoverflow.com/questions/7876351/why-is-x-3-identical-to-x-mod-4?utm_source=chatgpt.com

        txa ;x contains x position to the thing
        and #%00000001 ;tileX % 2 - gives us local position in that bit with remainder
        tay

        lda collision_packed_byte

        cpy #0
        beq @tile0

        cpy #1
        beq @tile1

        ;our shifts accumulate based on where our values is
        ;for 0 6 shifs, for 1 we skip 2 shifts so we shift 4 times and so on
        @tile0:
            lsr
            lsr
            lsr
            lsr
        @tile1:
            and #%00001111

            sta collision_tile_type

            pla
            tay ;restoring origin y so counter is saved and valid

            lda collision_tile_type
        
        rts
