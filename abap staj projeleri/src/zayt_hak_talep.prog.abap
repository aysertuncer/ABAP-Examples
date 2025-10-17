*&---------------------------------------------------------------------*
*& Report ZAYT_HAK_TALEP
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zayt_hak_talep.

INCLUDE zayt_hak_talep_top.
INCLUDE ZAYT_HAK_TALEP_MID.
INCLUDE zayt_hak_talep_mdl.
INCLUDE zayt_hak_talep_form.

INITIALIZATION.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR s_werks-low.
  PERFORM value_help.

AT SELECTION-SCREEN OUTPUT.
  PERFORM modify_screen.

START-OF-SELECTION.
  IF p_rad2 = 'X' OR p_rad3 = 'X'.
    PERFORM get_data.
  ENDIF.

*  AT SELECTION-SCREEN.
*  CASE sy-ucomm.
*    WHEN 'BTN_POP'.
*      PERFORM pop_up_werks.
*  ENDCASE.

END-OF-SELECTION.




  IF p_rad1 = 'X'.
    gv_screen = 'YENI'.
    PERFORM set_fcat.
    PERFORM set_layout.
    CALL SCREEN 0100.
  ELSEIF p_rad2 = 'X'.
    gv_screen = 'DEGISIKLIK'.
    PERFORM set_fcat.
    PERFORM set_layout.
    CALL SCREEN 0200.
  ELSEIF p_rad3 = 'X'.
    gv_screen = 'RAPOR'.
    PERFORM set_fcat.
    PERFORM set_layout.
    CALL SCREEN 0300.
  ENDIF.
