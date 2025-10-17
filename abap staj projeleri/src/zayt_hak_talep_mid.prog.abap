*&---------------------------------------------------------------------*
*&  Include           ZAYT_HAK_TALEP_MID
*&---------------------------------------------------------------------*


CLASS cl_event_receiver DEFINITION.
  PUBLIC SECTION.

  METHODS handle_toolbar
   FOR EVENT toolbar OF cl_gui_alv_grid
     IMPORTING
       e_object
       e_interactive.
  METHODS handle_user_command
   FOR EVENT user_command OF cl_gui_alv_grid
     IMPORTING
       e_ucomm.

 ENDCLASS.

 CLASS cl_event_receiver IMPLEMENTATION.

   METHOD handle_toolbar.
     DATA ls_toolbar TYPE stb_button.
     CLEAR: ls_toolbar.
     ls_toolbar-FUNCTION = 'ZPDF'.
     ls_toolbar-TEXT = 'ÇIKTI AL'.
     ls_toolbar-ICON = icon_print.
     APPEND ls_toolbar TO e_object->MT_TOOLBAR.

    ls_toolbar-FUNCTION = 'ZMAIL'.
    ls_toolbar-TEXT = 'E-Mail Gönder'.
    ls_toolbar-ICON = icon_mail.
    APPEND ls_toolbar TO e_object->MT_TOOLBAR.
   ENDMETHOD.

   METHOD handle_user_command.


     CASE e_ucomm.
     	WHEN 'ZPDF'.
         PERFORM print_adobe_form.
     ENDCASE.
     CASE e_ucomm.
      WHEN 'ZMAIL'.
        PERFORM send_email.
     ENDCASE.
   ENDMETHOD.
  ENDCLASS.
