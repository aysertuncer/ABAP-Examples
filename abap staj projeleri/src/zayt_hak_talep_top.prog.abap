*&---------------------------------------------------------------------*
*&  Include           ZAYT_HAK_TALEP_TOP
*&---------------------------------------------------------------------*

TYPE-POOLS icon.

TABLES: zsd_t_haktlb_a, vbak, vbap, sscrfields, t001w.

TYPES: BEGIN OF gty_hktlb,
         zsdt_haktlb_werks  TYPE werks_d,
         zsdt_haktlb_sozn   TYPE vbeln,
         zsdt_haktlb_prjn   TYPE ps_psp_pnr,
         zsdt_haktlb_numb   TYPE zaa_talep_no_de,
         zsdt_haktlb_erdat  TYPE erdat,
         zsdt_haktlb_text   TYPE zaa_hak_talep_aciklama_de,
         zsdt_haktlb_tlptp  TYPE zaa_hak_talep_tipi_de,
         zsdt_haktlb_idrbd  TYPE zaa_idare_bildirimi_de,
         zsdt_haktlb_bzfyt  TYPE zaa_baz_fiyat_de,
         zsdt_haktlb_onyde  TYPE zaa_onay_durumu_de,
         zsdt_haktlb_waers  TYPE waers,
         zsdt_haktlb_eksr   TYPE zaa_ilave_sure_de,
         zsdt_haktlb_tkfyt  TYPE zaa_teklif_fiyat_de,
         zsdt_haktlb_onfyt  TYPE netwr_ak,
         zsdt_haktlb_thmlyt TYPE netwr_ak,
         zsdt_haktlb_brkar  TYPE netwr_ak,
         zsdt_haktlb_text2  TYPE zaa_durum_aciklamasi_de,
         zsdt_haktlb_yzdil  TYPE zaa_yuzde_ilerleme_de,
         zsdt_haktlb_hkdrm  TYPE netwr_ak,
         durum              TYPE icon_d,
*         cost TYPE int4,
       END OF gty_hktlb.



DATA: gt_hktlb TYPE TABLE OF gty_hktlb,
      gs_hktlb TYPE gty_hktlb,
      gt_hktlp TYPE TABLE OF zsd_t_haktlb_a,
      gs_hktlp TYPE zsd_t_haktlb_a.




DATA: go_alv    TYPE REF TO cl_gui_alv_grid,
      go_cont   TYPE REF TO CL_GUI_CUSTOM_CONTAINER,
      gt_fcat   TYPE lvc_t_fcat,
      gs_fcat   TYPE lvc_s_fcat,
      gs_layout TYPE lvc_s_layo.

FIELD-SYMBOLS: <gfs_fc>    TYPE lvc_s_fcat,
               <gfs_hktlb> TYPE gty_hktlb,
               <fs_hktlb> TYPE ZAYT_HAK_TALEP_S.

DATA: gv_werks  TYPE werks_d,
      gv_vbeln  TYPE vbeln,
      gv_screen TYPE char10.

DATA: gt_sort TYPE lvc_t_sort,
      gs_sort TYPE lvc_s_sort.


TYPES: BEGIN OF gty_value,
         vbeln TYPE zsdt_haktlb_sozn,
       END OF gty_value.
DATA: gt_value TYPE TABLE OF gty_value.

DATA: lt_vbeln  TYPE TABLE OF vbak-vbeln,
      lt_return   TYPE TABLE OF ddshretval,
      ls_return   TYPE ddshretval.
DATA: gt_prod    TYPE TABLE OF t001w,
      gs_prod    TYPE t001w.

DATA: lv_ttl_sum TYPE int4,
      lv_avr     TYPE int4,
      lv_line    TYPE int4.


DATA: lt_rows           TYPE lvc_t_row,
      ls_row            TYPE lvc_s_row,
      lt_row_no TYPE lvc_t_roid,
      ls_row_no TYPE lvc_s_roid,
      ls_sel  TYPE ZAYT_HAK_TALEP_S,
      lt_sel  TYPE TABLE OF ZAYT_HAK_TALEP_S,
      lv_email TYPE ad_smtpadr,
      lv_pdf  TYPE xstring,
      lv_selected_index TYPE sy-tabix.

DATA: lv_number   TYPE vbeln,
      lv_sozlesme TYPE char24,
      lv_proje    TYPE ps_psp_pnr.

TYPES: BEGIN OF ty_werks,
           werks TYPE werks_d,
         END OF ty_werks.

  DATA: gt_werks_struct TYPE STANDARD TABLE OF ty_werks,
        gs_werks_struct TYPE ty_werks.

  DATA: gt_sel_werks TYPE STANDARD TABLE OF werks_d,
      lv_sel       TYPE werks_d.

  DATA: gs_outputparams TYPE SFPOUTPUTPARAMS,
      gv_name TYPE FPNAME,
      gv_funcname TYPE FUNCNAME,
      gs_DOCPARAMS TYPE  SFPDOCPARAMS,
      gv_IT_TOPLAM TYPE  NETWR_AK,
      gv_IT_HKTLB TYPE  ZAYT_HAK_TALEP_S,
      gv_IT_URETIM_YERI TYPE  ZSDT_HAKTLB_WERKS,
      gs_FORMOUTPUT TYPE  FPFORMOUTPUT.


  CLASS cl_event_receiver DEFINITION DEFERRED.
  DATA go_event_receiver TYPE REF TO cl_event_receiver.

  DATA: go_gbt TYPE REF TO CL_GBT_MULTIRELATED_SERVICE,
      go_bcs TYPE REF TO cl_bcs,
      go_doc_bcs TYPE REF TO CL_DOCUMENT_BCS,
      go_recipient TYPE REF TO IF_RECIPIENT_BCS,
      gt_soli TYPE TABLE OF soli,
      gs_soli TYPE soli,
      gv_status TYPE BCS_RQST,
      gv_content TYPE STRING.



     DATA: lo_send_request   TYPE REF TO cl_bcs,
        lo_document       TYPE REF TO cl_document_bcs,
        lo_recipient      TYPE REF TO if_recipient_bcs,
        lo_sender         TYPE REF TO cl_cam_address_bcs,
        bcs_exception     TYPE REF TO cx_bcs,
        lv_sent_to_all    TYPE os_boolean,
        lv_subject        TYPE so_obj_des,
        lt_contents       TYPE TABLE OF soli,
        ls_content        TYPE soli.

  DATA: lo_data           TYPE REF TO data,
        lo_result_data    TYPE REF TO cl_salv_ex_result_data_table,
        lv_version        TYPE string,
        lv_flavour        TYPE fpm_file_name,
        lv_file_type      TYPE salv_bs_constant,
        lv_contents_line  TYPE xstring,
        lt_binary_content TYPE solix_tab,
        lv_length         TYPE sood-objlen,
        lv_count1         TYPE i,
        lt_att_head       TYPE soli_tab,
        lv_text_line      TYPE soli,
        lv_filename       TYPE string,
         lt_fcat           TYPE lvc_t_fcat.

  DATA: lt_pdf_binary     TYPE solix_tab,
        lv_pdf_length     TYPE sood-objlen.

  DATA: lv_row_count TYPE c,
        lv_total     TYPE c,
        lv_date      TYPE char10,
        lv_time      TYPE char8.



SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_rad1 RADIOBUTTON GROUP grp1 DEFAULT 'X' USER-COMMAND uc1,
            p_rad2 RADIOBUTTON GROUP grp1,
            p_rad3 RADIOBUTTON GROUP grp1.



SELECT-OPTIONS: s_werks FOR gv_werks MODIF ID s1,
                s_vbeln FOR gv_vbeln MODIF ID s1.
SELECTION-SCREEN END OF BLOCK bl1.
