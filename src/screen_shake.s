initialize_screen_shake:
   lda #0
   ;reseting all the screen shake variables

   sta shake_mode
   sta current_offset_index
   sta current_x_offset
   sta current_y_offset

   rts


start_horizontal_shake:
   lda #SHAKE_FREQUENCY
   sta shake_offset_switch_timer

   lda #0
   sta current_offset_index

   lda #SHAKE_HORIZONTAL
   sta shake_mode
   
   rts


start_general_shake:
   lda #SHAKE_FREQUENCY
   sta shake_offset_switch_timer

   lda #0
   sta current_offset_index

   lda #SHAKE_GENERAL
   sta shake_mode

   rts


update_shake:
   lda shake_mode
   beq @no_shake

   dec shake_offset_switch_timer ; decrementing timer
   beq @increment_offset_index ;if it is zero we need to increment index 
                               ;that we use to access defined offsets in rom
   jmp @check_shake_type

   @increment_offset_index:
      inc current_offset_index
      ;in case any of the offsets indixes would be equal to 
      ;SHAKE_OFFSET_COUNT we are reseting shake because we iterated over all the offsets
      lda current_offset_index
      cmp #SHAKE_OFFSET_COUNT ;so if we iterated over all offsets we finished shake
      beq @no_shake


      lda #SHAKE_FREQUENCY ;if we didn't iterate over all offsets we reset shake 
                           ;timer with shake_frequency and again wait till it reaches 0
      sta shake_offset_switch_timer


   @check_shake_type:
      lda shake_mode
      cmp #SHAKE_HORIZONTAL
      beq @store_shake_horizontal ; in case of horizontal shake we ignore y offsets

      cmp #SHAKE_GENERAL
      beq @store_shake_general ; in case of general we use x and y offsets by indexing the with the same offset_index


   @store_shake_general:
      ;applying x offset with current x index
      lda current_offset_index
      tay

      lda shake_x_offsets, y
      sta current_x_offset

      ;applyying y offset with current y index
      lda shake_y_offsets, y
      sta current_y_offset

      jmp @done

   @store_shake_horizontal:
      lda #0
      sta current_y_offset

      lda current_offset_index
      tay

      lda shake_x_offsets, y
      sta current_x_offset

      jmp @done


   @no_shake:
      lda #0
      sta current_x_offset
      sta current_y_offset

      lda #NO_SHAKE
      sta shake_mode

      jmp @done

   @done:
      rts