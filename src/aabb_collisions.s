;Two AABBs overlap when:
;   A.left < B.right
;   A.right > B.left
;   A.top < B.bottom
;   A.bottom > B.top
;All four conditions must hold.
;store one aabb for madeline.
;and check it against every aabb with some general routine
; use collision_a and collision_b, store result of collision in accumulator
check_aabb_collision:
    lda collision_a + AABB_MIN_X_HIGH
    cmp collision_b + AABB_MAX_X_HIGH
    bcc @check_right ; smaller than 
    bne @no_collision ;bigger than


    ;handling when equal high bits
    lda collision_a + AABB_MIN_X_LOW
    cmp collision_b + AABB_MAX_X_LOW
    bcs @no_collision

    @check_right:
        lda collision_a + AABB_MAX_X_HIGH
        cmp collision_b + AABB_MIN_X_HIGH
        bcc @no_collision ;small than
        bne @check_vertical ;bigger than

        ;in case equal high bits
        lda collision_a + AABB_MAX_X_LOW
        cmp collision_b + AABB_MIN_X_LOW
        bcc @no_collision
        beq @no_collision
    @check_vertical:
        lda collision_a + AABB_MIN_Y
        cmp collision_b + AABB_MAX_Y
        bcs @no_collision

        lda collision_a + AABB_MAX_Y
        cmp collision_b + AABB_MIN_Y
        bcc @no_collision
        beq @no_collision

        lda #1
        jmp @done

    @no_collision:
        lda #0
    @done:
        rts


;loading player aabb info into collision_a address
load_player_aabb:
    ;minimum x
    clc
    lda player + PLAYER_LOW_X
    adc player + PLAYER_AABB_MIN_X
    sta collision_a + AABB_MIN_X_LOW

    lda player + PLAYER_HIGH_X
    adc #0
    sta collision_a + AABB_MIN_X_HIGH

    ;maximum x
    clc
    lda player + PLAYER_LOW_X
    adc player + PLAYER_AABB_MAX_X
    sta collision_a + AABB_MAX_X_LOW

    lda player + PLAYER_HIGH_X
    adc #0
    sta collision_a + AABB_MAX_X_HIGH

    ;minimum y
    clc
    lda player + PLAYER_Y
    adc player + PLAYER_AABB_MIN_Y
    sta collision_a + AABB_MIN_Y

    ;maximum y
    clc
    lda player + PLAYER_Y
    adc player + PLAYER_AABB_MAX_Y
    sta collision_a + AABB_MAX_Y

    rts



;x register - offset for the strawberry_data
;loading aabb info into address collision_b
load_strawberry_aabb:
    clc
    ;low x
    lda strawberry_data, x
    adc #STRAWBERRY_AABB_OFFSET_X
    sta collision_b + AABB_MIN_X_LOW

    ;high x
    lda strawberry_data + 1, x
    adc #0
    sta collision_b + AABB_MIN_X_HIGH

    clc
    lda strawberry_data, x
    adc #(STRAWBERRY_AABB_OFFSET_X + STRAWBERRY_AABB_WIDTH)
    sta collision_b + AABB_MAX_X_LOW

    lda strawberry_data + 1, x
    adc #0
    sta collision_b + AABB_MAX_X_HIGH

    
    clc
    ;y
    lda strawberry_data + 2, x
    adc #STRAWBERRY_AABB_OFFSET_Y
    clc
    adc strawberry_y_offset
    sta collision_b + AABB_MIN_Y

    clc
    lda strawberry_data + 2, x
    adc #(STRAWBERRY_AABB_OFFSET_Y + STRAWBERRY_AABB_HEIGHT)
    clc
    adc strawberry_y_offset
    sta collision_b + AABB_MAX_Y

    rts


;x register - offset for the shard data
load_shard_aabb:
    clc
    ;low x 
    lda shard_data, x
    adc #SHARD_AABB_OFFSET_X
    sta collision_b + AABB_MIN_X_LOW

    ;high x
    lda shard_data + 1, x
    adc #0
    sta collision_b + AABB_MIN_X_HIGH

    clc
    lda shard_data, x
    adc #(SHARD_AABB_OFFSET_X + SHARD_AABB_WIDTH)
    sta collision_b + AABB_MAX_X_LOW

    lda shard_data + 1, x
    adc #0
    sta collision_b + AABB_MAX_X_HIGH

    ;y
    clc
    lda shard_data + 2, x
    adc #SHARD_AABB_OFFSET_Y
    sta collision_b + AABB_MIN_Y

    clc
    lda shard_data + 2, x
    adc #(SHARD_AABB_OFFSET_Y + SHARD_AABB_HEIGHT)
    sta collision_b + AABB_MAX_Y

    rts