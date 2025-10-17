*&---------------------------------------------------------------------*
*&  Include           ZAYT_HAK_TALEP_FORM
*&---------------------------------------------------------------------*


FORM modify_screen.
  LOOP AT SCREEN.
    IF p_rad1 = 'X'
      AND screen-group1 = 'S1'.
      screen-input = 0.
      MODIFY SCREEN.
      CONTINUE.

    ELSEIF p_rad2 = 'X' AND
       screen-group1 = 'S1'.
      screen-input = 1.
      MODIFY SCREEN.

    ELSEIF p_rad3 = 'X' AND
        screen-group1 = 'S1'.
      screen-input = 1.
      MODIFY SCREEN.

    ENDIF.
  ENDLOOP.
ENDFORM.

*FORM pop_up_werks.
*  IF gt_prod IS INITIAL.
*    SELECT * FROM t001w INTO TABLE gt_prod.
*  ENDIF.
*
*  CLEAR lt_return.
*  REFRESH lt_return.
*
*  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
*    EXPORTING
**     DDIC_STRUCTURE  = ' '
*      retfield        = 'WERKS'
**     PVALKEY         = ' '
*      dynpprog        = sy-repid
*      dynpnr          = sy-dynnr
**     DYNPROFIELD     = ' '
**     STEPL           = 0
*      window_title    = 'ÜRETİM YERİ SEÇİMİ'
**     VALUE           = ' '
*      value_org       = 'S'
*      multiple_choice = 'X'
**     DISPLAY         = ' '
**     CALLBACK_PROGRAM       = ' '
**     CALLBACK_FORM   = ' '
**     CALLBACK_METHOD =
**     MARK_TAB        =
**   IMPORTING
**     USER_RESET      =
*    TABLES
*      value_tab       = gt_prod
**     FIELD_TAB       =
*      return_tab      = lt_return
**     DYNPFLD_MAPPING =
*    EXCEPTIONS
*      parameter_error = 1
*      no_values_found = 2
*      OTHERS          = 3.
*  IF sy-subrc <> 0.
*    MESSAGE 'Üretim yeri seçiminde hata oluştu' TYPE 'E'.
*  ENDIF.
*
*  CLEAR gt_sel_werks.
*  LOOP AT lt_return INTO ls_return.
*    READ TABLE gt_prod INTO gs_prod WITH KEY werks = ls_return-fieldval.
*    IF sy-subrc = 0.
*      APPEND gs_prod-werks TO gt_sel_werks.
*    ELSE.
*      MESSAGE |{ ls_return-fieldval } geçerli bir üretim yeri değil!| TYPE 'E'.
*    ENDIF.
*  ENDLOOP.
*
*  READ TABLE gt_sel_werks INDEX 1 INTO s_werks.
*
*  IF gt_sel_werks IS NOT INITIAL.
*    READ TABLE gt_sel_werks INTO gv_it_uretim_yeri INDEX 1.
*  ELSE.
*    gv_it_uretim_yeri = s_werks.
*  ENDIF.
*
*ENDFORM.

FORM value_help.

  SELECT DISTINCT vbak~vbeln
    INTO TABLE lt_vbeln
    FROM vbak
    INNER JOIN vbap
      ON vbak~vbeln = vbap~vbeln
    WHERE vbap~werks IN s_werks.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
*     DDIC_STRUCTURE  = ' '
      retfield        = 'VBELN'
*     PVALKEY         = ' '
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      dynprofield     = 'S_VBELN-LOW'
    TABLES
      value_tab       = lt_vbeln
*     FIELD_TAB       =
      return_tab      = lt_return
*     DYNPFLD_MAPPING =
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.
ENDFORM.



FORM create_sozlesme_no.

  SELECT SINGLE ps_psp_pnr
  INTO lv_proje
  FROM vbak
 WHERE vbeln EQ gs_hktlb-zsdt_haktlb_sozn .


  CALL FUNCTION 'NUMBER_GET_NEXT'
    EXPORTING
      nr_range_nr             = '01'
      object                  = 'ZSOZ_NO'
      quantity                = 1
*     toyear                  = sy-datum(4)
      ignore_buffer           = 'X'
    IMPORTING
      number                  = lv_number
    EXCEPTIONS
      interval_not_found      = 1
      number_range_not_intern = 2
      object_not_found        = 3
      quantity_is_0           = 4
      quantity_is_not_1       = 5
      interval_overflow       = 6
      buffer_overflow         = 7
      OTHERS                  = 8.
  IF sy-subrc = 0.
    CONCATENATE lv_proje sy-datum lv_number
        INTO lv_sozlesme
        SEPARATED BY '-'.
    gs_hktlb-zsdt_haktlb_sozn = lv_sozlesme.

*    DATA(lv_number_str) = lv_number.
*    gs_hktlb-zsdt_haktlb_sozn = |A{ sy-datum }-{ lv_number_str }|.

  ENDIF.
*    lv_number+0(1)  = 'A'.
*  lv_number+1(4)  = sy-datum.


ENDFORM.

FORM get_data.
  REFRESH gt_hktlb.
  IF s_vbeln[] IS INITIAL.
    SELECT * FROM zsd_t_haktlb_a
    INTO CORRESPONDING FIELDS OF TABLE gt_hktlb
    WHERE zsdt_haktlb_werks IN s_werks.
  ELSE.
    SELECT * FROM zsd_t_haktlb_a
      INTO CORRESPONDING FIELDS OF TABLE gt_hktlb
      WHERE zsdt_haktlb_werks IN s_werks
        AND zsdt_haktlb_sozn IN s_vbeln.
  ENDIF.
  IF sy-subrc <> 0.
    MESSAGE 'Seçtiğiniz kriterlere uygun kayıt bulunamadı' TYPE 'I'.
  ENDIF.
ENDFORM.


FORM set_sort.

  CLEAR: gs_sort.
  gs_sort-spos = 1.
  gs_sort-fieldname = 'ZSDT_HAKTLB_WERKS'.
  gs_sort-up = 'X'.
  gs_sort-down  = 'X'.
  gs_sort-subtot = 'X'.

  APPEND gs_sort TO gt_sort.

  CLEAR gs_sort.
  gs_sort-spos = 2.
  gs_sort-fieldname = 'ZSDT_HAKTLB_ONFYT'.
  gs_sort-down    = 'X'.
  APPEND gs_sort TO gt_sort.
ENDFORM.


FORM set_fcat.
  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
*     I_BUFFER_ACTIVE  =
      i_structure_name = 'ZAYT_HAK_TALEP_STRUCTURE'
*     I_CLIENT_NEVER_DISPLAY = 'X'
*     I_BYPASSING_BUFFER     =
*     I_INTERNAL_TABNAME     =
    CHANGING
      ct_fieldcat      = gt_fcat
    EXCEPTIONS
      OTHERS           = 1.
  IF sy-subrc <> 0.
    MESSAGE 'Alan kataloğu oluşturulamadı' TYPE 'E'.
  ENDIF.
  LOOP AT gt_fcat ASSIGNING FIELD-SYMBOL(<fs_fcat>).
    CASE <fs_fcat>-fieldname.
      WHEN 'ZSDT_HAKTLB_WERKS'.
        <fs_fcat>-no_sum = 'X'.

      WHEN 'ZSDT_HAKTLB_ONFYT'.
        <fs_fcat>-do_sum = 'X'.
      WHEN 'DURUM'.
        IF gv_screen <> 'RAPOR'.
          <fs_fcat>-no_out = 'X'.

        ENDIF.
*
*      WHEN 'ICON'.
*        <fs_fcat>-scrtext_s = 'Durum'.
*        <fs_fcat>-col_pos = 1.
    ENDCASE.
  ENDLOOP.


ENDFORM.

FORM set_layout .
  CLEAR: gs_layout.
  gs_layout-cwidth_opt = abap_true.
  gs_layout-zebra = abap_true.
  gs_layout-cwidth_opt = 'X'.
  gs_layout-sel_mode = 'A'.
*  gs_layout-subtot = 'X'.
  gs_layout-box_fname = 'SEL'.
*  gs_layout-excp_fname = 'DURUM'.
ENDFORM.

FORM display_alv.
  IF go_alv IS INITIAL.

     CREATE OBJECT go_cont
      EXPORTING
        container_name = 'CC_ALV'.

    CREATE OBJECT go_alv
      EXPORTING
*       i_shellstyle      = 0
*       i_lifetime        =
        i_parent = go_cont.


    PERFORM set_sort.
    PERFORM icon.

    CREATE OBJECT go_event_receiver.

    SET HANDLER go_event_receiver->handle_toolbar      FOR go_alv.
    SET HANDLER go_event_receiver->handle_user_command FOR go_alv.

    CALL METHOD go_alv->set_table_for_first_display
      EXPORTING
        is_layout       = gs_layout
*       is_print        =
*       it_special_groups             =
*       it_toolbar_excluding          = VALUE #( ( cl_gui_alv_grid=>mc_fc_detail ) )
      CHANGING
        it_outtab       = gt_hktlb
        it_fieldcatalog = gt_fcat
        it_sort         = gt_sort.

    CALL METHOD go_alv->register_edit_event
      EXPORTING
        i_event_id = cl_gui_alv_grid=>mc_evt_modified.

  ELSE.
    CALL METHOD go_alv->refresh_table_display.

    IF sy-subrc <> 0.
* MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF..


  ENDIF.
ENDFORM.

FORM icon.

  CLEAR: lv_ttl_sum, lv_line, lv_avr.

  LOOP AT gt_hktlb INTO gs_hktlb .
    lv_ttl_sum = lv_ttl_sum + gs_hktlb-zsdt_haktlb_onfyt.

  ENDLOOP.

  DESCRIBE TABLE gt_hktlb LINES lv_line.
  IF lv_line > 0.
    lv_avr = lv_ttl_sum / lv_line.
  ENDIF.

  LOOP AT gt_hktlb ASSIGNING <gfs_hktlb>.
    IF <gfs_hktlb>-zsdt_haktlb_onfyt  > lv_avr.
      <gfs_hktlb>-durum = '@0A@'.
    ELSEIF <gfs_hktlb>-zsdt_haktlb_onfyt  < lv_avr.
      <gfs_hktlb>-durum = '@08@'.
    ELSE.
      <gfs_hktlb>-durum = '@09@'.

    ENDIF.

  ENDLOOP.
ENDFORM.

FORM get_selected_rows.
  CLEAR: lt_rows.
  CALL METHOD go_alv->get_selected_rows
    IMPORTING
      et_index_rows = lt_rows
      et_row_no     = lt_row_no.

ENDFORM.

FORM prepare_selected_data.
  CLEAR: gv_it_hktlb.
  PERFORM get_selected_rows.


  IF lt_rows IS INITIAL.
    MESSAGE 'Lütfen en az bir satır seçiniz' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

*  IF gv_werks IS NOT INITIAL.
*    gv_it_uretim_yeri = gv_werks.
*  ENDIF.

  LOOP AT lt_rows INTO ls_row.
    READ TABLE gt_hktlb INTO gs_hktlb INDEX ls_row-index.
    IF sy-subrc = 0.
      APPEND INITIAL LINE TO gv_it_hktlb ASSIGNING FIELD-SYMBOL(<fs_hktlb>).
      MOVE-CORRESPONDING gs_hktlb TO <fs_hktlb>.
    ENDIF.


  ENDLOOP.

  CLEAR gv_it_toplam.
  LOOP AT gv_it_hktlb ASSIGNING <fs_hktlb>.
     IF <fs_hktlb>-zsdt_haktlb_sozn IS NOT INITIAL.
    gv_it_toplam = gv_it_toplam + <fs_hktlb>-zsdt_haktlb_onfyt.
    ENDIF.
  ENDLOOP.

ENDFORM.

FORM print_adobe_form.

  PERFORM prepare_selected_data.
  IF gv_it_hktlb IS INITIAL.
    RETURN.
  ENDIF.
  gs_outputparams-nodialog = 'X'.
  gs_outputparams-preview = 'X'.
  gs_outputparams-dest = 'LP01'.

  gs_docparams-langu   = sy-langu.


  CALL FUNCTION 'FP_JOB_OPEN'
    CHANGING
      ie_outputparams = gs_outputparams
    EXCEPTIONS
      cancel          = 1
      usage_error     = 2
      system_error    = 3
      internal_error  = 4
      OTHERS          = 5.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_OPEN Hatası' TYPE 'E'.
  ENDIF.

  gv_name = 'ZAYT_ADOBE_FORM'.
  CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
    EXPORTING
      i_name     = gv_name
    IMPORTING
      e_funcname = gv_funcname.


  CALL FUNCTION gv_funcname
    EXPORTING
      /1bcdwb/docparams  = gs_docparams
      it_toplam          = gv_it_toplam
      it_hktlb           = gv_it_hktlb
      it_uretim_yeri     = gv_it_uretim_yeri
    IMPORTING
      /1bcdwb/formoutput = gs_formoutput
    EXCEPTIONS
      usage_error        = 1
      system_error       = 2
      internal_error     = 3
      OTHERS             = 4.
  IF sy-subrc <> 0.
    MESSAGE 'PDF Oluşturma Hatası' TYPE 'E'.
  ENDIF.

  CALL FUNCTION 'FP_JOB_CLOSE'
* IMPORTING
*   E_RESULT             =
    EXCEPTIONS
      usage_error    = 1
      system_error   = 2
      internal_error = 3
      OTHERS         = 4.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_CLOSE Hatası' TYPE 'E'.
  ENDIF.

ENDFORM.

FORM send_email.
  DATA: lv_email TYPE ad_smtpadr.

  PERFORM prepare_selected_data.

  IF gv_it_hktlb IS INITIAL.
    RETURN.
  ENDIF.

*  PERFORM get_email_address CHANGING lv_email.
*  IF lv_email IS INITIAL.
*    RETURN.
*  ENDIF.

  PERFORM create_email_pdf.

*  PERFORM send_email_with_attachment USING lv_email.
ENDFORM.

FORM get_email_address CHANGING cv_email TYPE  ad_smtpadr.
  DATA: lv_answer     TYPE c,
        lv_email_char TYPE spop-varvalue1.

  CALL FUNCTION 'POPUP_TO_GET_ONE_VALUE'
    EXPORTING
      textline1      = 'E-posta adresini girin:'
      titel          = 'E-posta Gönder'
      valuelength    = 40
    IMPORTING
      answer         = lv_answer
      value1         = lv_email_char
    EXCEPTIONS
      titel_too_long = 1
      OTHERS         = 2.

  IF lv_answer = 'J' AND lv_email_char IS NOT INITIAL.
    cv_email = lv_email_char.
  ELSE.
    CLEAR cv_email.
    MESSAGE 'E-posta adresi girilmedi' TYPE 'W'.
  ENDIF.

ENDFORM.

FORM create_email_pdf.

  PERFORM get_email_address CHANGING lv_email.
  IF lv_email IS INITIAL.
    RETURN.
  ENDIF.
* PERFORM print_adobe_form.
   PERFORM prepare_selected_data.
  IF gv_it_hktlb IS INITIAL.
    RETURN.
  ENDIF.
  gs_outputparams-nodialog = 'X'.
  gs_outputparams-preview = ''.
  gs_outputparams-dest = 'LP01'.
  gs_outputparams-getpdf   = 'X'.

  gs_docparams-langu   = sy-langu.


  CALL FUNCTION 'FP_JOB_OPEN'
    CHANGING
      ie_outputparams = gs_outputparams
    EXCEPTIONS
      cancel          = 1
      usage_error     = 2
      system_error    = 3
      internal_error  = 4
      OTHERS          = 5.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_OPEN Hatası' TYPE 'E'.
  ENDIF.

  gv_name = 'ZAYT_ADOBE_FORM'.
  CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
    EXPORTING
      i_name     = gv_name
    IMPORTING
      e_funcname = gv_funcname.


  CALL FUNCTION gv_funcname
    EXPORTING
      /1bcdwb/docparams  = gs_docparams
      it_toplam          = gv_it_toplam
      it_hktlb           = gv_it_hktlb
      it_uretim_yeri     = gv_it_uretim_yeri
    IMPORTING
      /1bcdwb/formoutput = gs_formoutput
    EXCEPTIONS
      usage_error        = 1
      system_error       = 2
      internal_error     = 3
      OTHERS             = 4.
  IF sy-subrc <> 0.
    MESSAGE 'PDF Oluşturma Hatası' TYPE 'E'.
  ENDIF.

  CALL FUNCTION 'FP_JOB_CLOSE'
* IMPORTING
*   E_RESULT             =
    EXCEPTIONS
      usage_error    = 1
      system_error   = 2
      internal_error = 3
      OTHERS         = 4.
  IF sy-subrc <> 0.
    MESSAGE 'FP_JOB_CLOSE Hatası' TYPE 'E'.
  ENDIF.


 TRY.
   lo_send_request = cl_bcs=>create_persistent( ).
   PERFORM prepare_html_content CHANGING lt_contents.
   lv_subject = 'Hak Talep Raporu ve Detay Tablosu'.
    lo_document = cl_document_bcs=>create_document(
        i_type    = 'HTM'
        i_text    = lt_contents
        i_subject = lv_subject ).


  CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      BUFFER                = gs_formoutput-PDF
*     APPEND_TO_TABLE       = ' '
*   IMPORTING
*     OUTPUT_LENGTH         = GV_OUTPUT_LENGTH
    TABLES
      BINARY_TAB            = lt_pdf_binary
            .

lv_pdf_length = xstrlen( gs_formoutput-pdf ).
      CLEAR lt_att_head.
      lv_text_line = '&SO_FILENAME=hak_talebi_raporu.pdf'.
      APPEND lv_text_line TO lt_att_head.

      CALL METHOD lo_document->add_attachment
        EXPORTING
          i_attachment_type    = 'PDF'
          i_attachment_subject = 'Hak Talep Raporu'
          i_attachment_size    = lv_pdf_length
          i_att_content_hex    = lt_pdf_binary
          i_attachment_header  = lt_att_head.

      CLEAR: lt_att_head, lv_text_line.

      PERFORM create_excel_attachment
        USING lo_document.

       CALL METHOD lo_send_request->set_document( lo_document ).
       lo_recipient = cl_cam_address_bcs=>create_internet_address( lv_email ).

        CALL METHOD lo_send_request->add_recipient
        EXPORTING
          i_recipient = lo_recipient
          i_express   = 'X'.

       CALL METHOD lo_send_request->send(
        EXPORTING
          i_with_error_screen = 'X'
        RECEIVING
          result              = lv_sent_to_all ).

      IF lv_sent_to_all = 'X'.
        MESSAGE 'E-posta başarıyla gönderildi (PDF + Excel eklendi)' TYPE 'S'.
        COMMIT WORK.
      ELSE.
        MESSAGE 'E-posta gönderilemedi' TYPE 'E'.
      ENDIF.

   CATCH cx_bcs INTO bcs_exception.
  MESSAGE bcs_exception->get_text( ) TYPE 'E'.
  ENDTRY.

ENDFORM.

FORM create_excel_attachment
  USING io_document TYPE REF TO cl_document_bcs.
 PERFORM get_fieldcat CHANGING lt_fcat.
 GET REFERENCE OF gv_it_hktlb INTO lo_data.
  lo_result_data = cl_salv_ex_util=>factory_result_data_table(
    r_data         = lo_data
    t_fieldcatalog = lt_fcat ).

  lv_version = cl_salv_bs_a_xml_base=>get_version( ).
  lv_file_type = if_salv_bs_xml=>c_type_xlsx.
  lv_flavour = if_salv_bs_c_tt=>c_tt_xml_flavour_export.

   CALL METHOD cl_salv_bs_tt_util=>if_salv_bs_tt_util~transform
    EXPORTING
      xml_type      = lv_file_type
      xml_version   = lv_version
      r_result_data = lo_result_data
      xml_flavour   = lv_flavour
      gui_type      = if_salv_bs_xml=>c_gui_type_gui
    IMPORTING
      xml           = lv_contents_line.

   CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
    EXPORTING
      buffer        = lv_contents_line
    IMPORTING
      output_length = lv_count1
    TABLES
      binary_tab    = lt_binary_content.

  lv_filename = 'hak_talebi_detay.xlsx'.
  CONCATENATE '&SO_FILENAME=' lv_filename INTO lv_text_line.
  APPEND lv_text_line TO lt_att_head.

  lv_length = xstrlen( lv_contents_line ).

   CALL METHOD io_document->add_attachment
    EXPORTING
      i_attachment_type    = 'XLS'
      i_attachment_subject = 'Hak Talep Detay Tablosu'
      i_attachment_size    = lv_length
      i_att_content_hex    = lt_binary_content
      i_attachment_header  = lt_att_head.

  ENDFORM.

FORM prepare_html_content CHANGING ct_content TYPE table.
     WRITE sy-datum TO lv_date DD/MM/YYYY.
     WRITE sy-uzeit TO lv_time USING EDIT MASK '__:__:__'.

  DESCRIBE TABLE gv_it_hktlb LINES lv_row_count.
*  LOOP AT gv_it_hktlb ASSIGNING FIELD-SYMBOL(<fs_data>).
*    lv_total = lv_total + <fs_data>-zsdt_haktlb_onfyt.
*  ENDLOOP.

   ls_content-line = '<!DOCTYPE html>'. APPEND ls_content TO ct_content.
  ls_content-line = '<html>'. APPEND ls_content TO ct_content.
  ls_content-line = '<head>'. APPEND ls_content TO ct_content.
  ls_content-line = '<meta charset="utf-8">'. APPEND ls_content TO ct_content.
  ls_content-line = '<title>Hak Talep Raporu</title>'. APPEND ls_content TO ct_content.
  ls_content-line = '<style>'. APPEND ls_content TO ct_content.
  ls_content-line = 'body { font-family: Arial, sans-serif; margin: 20px; color: #333; }'. APPEND ls_content TO ct_content.
  ls_content-line = 'h1 { color: #0056b3; border-bottom: 2px solid #0056b3; padding-bottom: 10px; }'. APPEND ls_content TO ct_content.
  ls_content-line = '.info { background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin-bottom: 20px; border-left: 4px solid #0056b3; }'. APPEND ls_content TO ct_content.
  ls_content-line = '.summary { font-weight: bold; margin-top: 15px; color: #28a745; }'. APPEND ls_content TO ct_content.
  ls_content-line = '.attachment { background-color: #e9ecef; padding: 10px; border-radius: 3px; margin: 5px 0; }'. APPEND ls_content TO ct_content.
  ls_content-line = '</style>'. APPEND ls_content TO ct_content.
  ls_content-line = '</head>'. APPEND ls_content TO ct_content.
  ls_content-line = '<body>'. APPEND ls_content TO ct_content.

  ls_content-line = '<h1>📋 Hak Talep Raporu</h1>'. APPEND ls_content TO ct_content.

  ls_content-line = '<div class="info">'. APPEND ls_content TO ct_content.
  CONCATENATE '<p><strong>Rapor Tarihi:</strong>' lv_date lv_time '</p>' INTO ls_content-line. APPEND ls_content TO ct_content.
  CONCATENATE '<p><strong>Toplam Satır Sayısı:</strong>' lv_row_count 'kayıt</p>' INTO ls_content-line. APPEND ls_content TO ct_content.
*  CONCATENATE '<p><strong>Toplam Ön Fiyat Tutarı:</strong>' lv_total 'TL</p>' INTO ls_content-line. APPEND ls_content TO ct_content.
  ls_content-line = '</div>'. APPEND ls_content TO ct_content.

  ls_content-line = '<p>Detaylı bilgiler aşağıdaki eklerde bulunmaktadır:</p>'. APPEND ls_content TO ct_content.

  ls_content-line = '<div class="attachment">'. APPEND ls_content TO ct_content.
  ls_content-line = '📄 <strong>Hak Talep Raporu (PDF)</strong> - Ana belge'. APPEND ls_content TO ct_content.
  ls_content-line = '</div>'. APPEND ls_content TO ct_content.

  ls_content-line = '<div class="attachment">'. APPEND ls_content TO ct_content.
  ls_content-line = '📊 <strong>Hak Talep Detay Tablosu (Excel)</strong> - Detaylı veriler'. APPEND ls_content TO ct_content.
  ls_content-line = '</div>'. APPEND ls_content TO ct_content.

  ls_content-line = '<p class="summary">İyi çalışmalar dileriz.<br></p>'. APPEND ls_content TO ct_content.

  ls_content-line = '</body>'. APPEND ls_content TO ct_content.
  ls_content-line = '</html>'. APPEND ls_content TO ct_content.
ENDFORM.

FORM get_fieldcat CHANGING ct_fcat TYPE lvc_t_fcat.
  DATA: lo_columns      TYPE REF TO cl_salv_columns_table,
        lo_aggregations TYPE REF TO cl_salv_aggregations,
        lo_salv_table   TYPE REF TO cl_salv_table,
        lr_table        TYPE REF TO data.

  FIELD-SYMBOLS: <table> TYPE table.
  CREATE DATA lr_table LIKE gv_it_hktlb.
  ASSIGN lr_table->* TO <table>.

  TRY.
      cl_salv_table=>factory(
        EXPORTING
          list_display = abap_false
        IMPORTING
          r_salv_table = lo_salv_table
        CHANGING
          t_table      = <table> ).

      lo_columns = lo_salv_table->get_columns( ).
      lo_aggregations = lo_salv_table->get_aggregations( ).
      ct_fcat = cl_salv_controller_metadata=>get_lvc_fieldcatalog(
        r_columns      = lo_columns
        r_aggregations = lo_aggregations ).

    CATCH cx_salv_msg.
      MESSAGE 'Field catalog alınamadı' TYPE 'E'.
  ENDTRY.
ENDFORM.
