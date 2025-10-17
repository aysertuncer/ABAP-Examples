*&---------------------------------------------------------------------*
*&  Include           ZODV_AYSER_FORM
*&---------------------------------------------------------------------*

FORM  veri_getir.
  SELECT
         vbap~vbeln AS vbeln_va,
         vbap~posnr AS posnr_va,
         vbap~erdat ,
         vbrp~vbeln AS vbeln_vf,
         vbrp~posnr AS posnr_vf,
         vbrk~fkdat ,
         mara~matnr ,
         coalesce( makt~maktx, makt_en~maktx ) AS maktx,
         vbap~kwmeng,
         mara~ntgew ,
         mara~brgew ,
         vbrp~netwr ,
         vbrp~mwsbp

      FROM vbrp
      INNER JOIN vbrk ON vbrp~vbeln = vbrk~vbeln
      INNER JOIN vbap ON vbrp~aubel = vbap~vbeln
                     AND vbrp~aupos = vbap~posnr
      LEFT JOIN makt ON vbap~matnr = makt~matnr         "ilk yazdığım tablonun tamamını al
                    AND makt~spras = @sy-langu
      LEFT JOIN makt AS makt_en ON vbap~matnr = makt_en~matnr
                               AND makt_en~spras = 'E'
      LEFT JOIN mara ON mara~matnr = vbrp~matnr


        WHERE vbrp~vbeln IN @s_vbeln
          AND mara~matnr IN @s_matnr
      INTO CORRESPONDING FIELDS OF TABLE @gt_rapor_ciktisi.
ENDFORM.


FORM renk_kontrol.

  LOOP AT gt_rapor_ciktisi INTO gs_rapor_ciktisi.

    IF gs_rapor_ciktisi-mwsbp = 0 .
      gs_rapor_ciktisi-line_color = 'C310'.
      MODIFY gt_rapor_ciktisi FROM gs_rapor_ciktisi.

    ELSEIF gs_rapor_ciktisi-mwsbp > 0 AND gs_rapor_ciktisi-mwsbp < 200.
      gs_rapor_ciktisi-line_color = 'C610'.
      MODIFY gt_rapor_ciktisi FROM gs_rapor_ciktisi.

    ELSEIF gs_rapor_ciktisi-mwsbp > 200 AND gs_rapor_ciktisi-mwsbp < 500.
      gs_rapor_ciktisi-line_color = 'C110'.
      MODIFY gt_rapor_ciktisi FROM gs_rapor_ciktisi.

    ELSEIF gs_rapor_ciktisi-mwsbp > 500 AND gs_rapor_ciktisi-mwsbp < 1000.
      gs_rapor_ciktisi-line_color = 'C210'.
      MODIFY gt_rapor_ciktisi FROM gs_rapor_ciktisi.

    ELSEIF gs_rapor_ciktisi-mwsbp > 1000.
      gs_rapor_ciktisi-line_color = 'C510'.
      MODIFY gt_rapor_ciktisi FROM gs_rapor_ciktisi.
    ENDIF.

  ENDLOOP.

ENDFORM.





FORM field.
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_program_name   = sy-repid
*     I_INTERNAL_TABNAME           =
      i_structure_name = 'ZODV_AYT_STRUCTURE'
*     I_CLIENT_NEVER_DISPLAY       = 'X'
      i_inclname       = sy-repid
*     I_BYPASSING_BUFFER           =
*     I_BUFFER_ACTIVE  =
    CHANGING
      ct_fieldcat      = gt_fieldcat.
*   EXCEPTIONS
*     INCONSISTENT_INTERFACE       = 1
*     PROGRAM_ERROR                = 2
*     OTHERS                       = 3
  .
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

*PERFORM field_cat using 'vbeln_va' 'Sipariş no'.
*PERFORM field_cat using 'posnr_va'  'Sipariş kalem no'.
*PERFORM field_cat using 'erdat' 'Yaratma tarihi'.
*PERFORM field_cat using 'vbeln_vf'  'Fatura no'.
*PERFORM field_cat using 'posnr_vf' 'Fatura kalem no'.
*PERFORM field_cat using 'fkdat' 'Fatura tarihi'.
*PERFORM field_cat using 'matnr' 'Malzeme'.
*PERFORM field_cat using 'maktx' 'Malzeme tanımı'.
*PERFORM field_cat using 'kwmeng' 'Sipariş Miktarı'.
*PERFORM field_cat using 'ntgew' 'Net Ağırlık'.
*PERFORM field_cat using 'brgew' 'Brüt Ağırlık'.
*PERFORM field_cat using 'netwr' 'Net Tutar'.
*PERFORM field_cat using 'mwsbp' 'Vergi Tutarı'.
ENDFORM.

*FORM field_cat using p_fieldname
*                     p_seltext_m.
*
*  CLEAR : gs_fieldcat.
*  gs_fieldcat-fieldname = p_fieldname.
*  gs_fieldcat-seltext_m = p_seltext_m.
*  APPEND gs_fieldcat TO gt_fieldcat.
*ENDFORM.

FORM layout.

  gs_layout-window_titlebar = 'Fatura kontrol'.
  gs_layout-info_fieldname = 'LINE_COLOR'.

ENDFORM.

FORM rapor_goster.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      is_layout          = gs_layout
      it_fieldcat        = gt_fieldcat
    TABLES
      t_outtab           = gt_rapor_ciktisi.

ENDFORM.
