*&---------------------------------------------------------------------*
*&  Include           ZAYT_HAK_TALEP_MDL
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS '0100'.
  SET TITLEBAR '0100'.

  PERFORM display_alv.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0100 INPUT.
  CASE sy-ucomm.
    WHEN '&BACK'.
    SET SCREEN 0.
  ENDCASE.
  CASE sy-ucomm.
    WHEN '&HG1'.
      gs_hktlb-ZSDT_HAKTLB_ERDAT = sy-datum.

      CALL SCREEN 0101 STARTING AT 10 5
                       ENDING AT 100 30.
    WHEN OTHERS.
  ENDCASE.
  CASE sy-ucomm.
    WHEN '&KYT'.


    INSERT ZSD_T_HAKTLB_A FROM TABLE gt_hktlp ACCEPTING DUPLICATE KEYS.
    CLEAR gt_hktlb.

    IF sy-subrc = 0.
          MESSAGE 'Kaydedildi' TYPE 'S'.
          CLEAR gt_hktlb.
    ELSE.
         MESSAGE 'Tekrar deneyiniz' TYPE 'E'.


    ENDIF.
    PERFORM display_alv.
  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  STATUS_0101  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0101 OUTPUT.
  SET PF-STATUS '0101'.
  SET TITLEBAR '0101'.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0101  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0101 INPUT.
  CASE sy-ucomm.
    WHEN '&CANCEL'.
      CALL METHOD go_alv->refresh_table_display.
      CLEAR gs_hktlb.
      LEAVE TO SCREEN 0.
    WHEN '&OK'.
      PERFORM create_sozlesme_no.


      APPEND gs_hktlb TO gt_hktlb.
      MOVE-CORRESPONDING gs_hktlb TO gs_hktlp.
      APPEND gs_hktlp TO gt_hktlp.
      CLEAR gs_hktlb.
      CALL METHOD go_alv->refresh_table_display.
    LEAVE TO SCREEN 0.
  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  STATUS_0200  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0200 OUTPUT.
  SET PF-STATUS '0200'.
  SET TITLEBAR '0200'.
  PERFORM display_alv.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0200 INPUT.
  CASE sy-ucomm.
    WHEN '&BACK'.
      SET SCREEN 0.
  ENDCASE.
  CASE sy-ucomm.
    WHEN '&HG2'.
      CALL METHOD go_alv->get_selected_rows
      IMPORTING
        et_index_rows = lt_rows.


      IF lt_rows IS INITIAL.
        MESSAGE 'Lütfen bir satır seçiniz' TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.



      READ TABLE lt_rows INTO ls_row INDEX 1.
      IF sy-subrc = 0.
        READ TABLE gt_hktlb INTO gs_hktlb INDEX ls_row-index.
        IF sy-subrc = 0.
           lv_selected_index = ls_row-index.
          CALL SCREEN 0201 STARTING AT 10 5
                           ENDING AT 100 30.
        ENDIF.
      ENDIF.

  ENDCASE.
  CASE sy-ucomm.
    WHEN '&KYDT'.
      MODIFY zsd_t_haktlb_a FROM TABLE gt_hktlp.
      IF sy-subrc = 0.
         MESSAGE 'Değişiklikler kaydedildi' TYPE 'S'.
      ENDIF.

  PERFORM display_alv.
      CALL METHOD cl_gui_cfw=>flush.
      CALL METHOD go_alv->refresh_table_display.
  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  STATUS_0201  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0201 OUTPUT.
  SET PF-STATUS '0201'.
  SET TITLEBAR '0201'.

    LOOP AT SCREEN.
    CASE screen-name.
      WHEN 'GS_HKTLB-ZSDT_HAKTLB_SOZN' OR
           'GS_HKTLB-ZSDT_HAKTLB_ERDAT'.
        screen-input = 0.
        MODIFY SCREEN.
    ENDCASE.
  ENDLOOP.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0201  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0201 INPUT.
  CASE sy-ucomm.
    WHEN '&CANCEL'.
      CALL METHOD go_alv->refresh_table_display.
      CLEAR gs_hktlb.
      LEAVE TO SCREEN 0.
   WHEN '&OK'.
       IF lv_selected_index > 0.
        MODIFY gt_hktlb FROM gs_hktlb INDEX lv_selected_index.
       ENDIF.
       CLEAR gs_hktlp.
       MOVE-CORRESPONDING gs_hktlb TO gs_hktlp.
       UPDATE zsd_t_haktlb_a FROM gs_hktlp.
      IF sy-subrc = 0.
        MESSAGE 'Kayıt güncellendi' TYPE 'S'.
      ELSE.
        MESSAGE 'Kayıt bulunamadı veya güncellenmedi' TYPE 'E'.
      ENDIF.
      CALL METHOD go_alv->refresh_table_display.
      CLEAR: gs_hktlb, gs_hktlp.
      LEAVE TO SCREEN 0.

  ENDCASE.

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  STATUS_0300  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE status_0300 OUTPUT.
  SET PF-STATUS '0300' .
  SET TITLEBAR '0300'.
  PERFORM display_alv.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_0300 INPUT.
  CASE sy-ucomm.
    WHEN '&BACK'.
      SET SCREEN 0.
  ENDCASE.
ENDMODULE.
